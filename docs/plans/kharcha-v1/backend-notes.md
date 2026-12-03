# Backend notes (M3-T1..T3)

Status: SQL written and reviewed, **not executed**. Docker was off and there is no local Postgres,
so `supabase db reset` and `supabase test db` have never run against this code. Run the
verification block below first.

## Hard condition: the cloud project is Google-only

Email, phone and anonymous sign-up must be disabled on the cloud project (Authentication settings;
M3-T14 checklist). The join caps (5 failures per user per hour, more than 50 across all users per
hour) assume accounts are costly to mint. `supabase/config.toml` keeps email sign-up on for the
local stack only, because the PostgREST checks below sign up with email.

v1 gap: there is no member removal. A joined partner stays until their account is deleted.
Account deletion nulls `households.created_by`, `household_invites.created_by/used_by` and
`sheet_links.owner_user_id` (`on delete set null`) and removes the membership (cascade).
After the owner of a sheet link is deleted, the partner cannot update that link (the policy needs
a member owner): delete it and create a new one.

## Layout

- `supabase/config.toml` - local stack only (project id `kharcha`, seed disabled, no secrets).
- `supabase/migrations/20261203000001_schema.sql` - tables, indexes, timestamp trigger.
- `supabase/migrations/20261203000002_rls.sql` - `is_member`, RLS policies, table grants.
- `supabase/migrations/20261203000003_rpcs.sql` - five RPCs and their grants.
- `supabase/migrations/20261203000004_realtime.sql` - Realtime publication.
- `supabase/tests/01..04_*.sql` - pgTAP (31 + 47 + 38 + 31 = 147 assertions).
- `.github/workflows/ci.yml` - `backend` job (`supabase start`, `supabase db reset`, `supabase test db`, 15 minute timeout).

## Verification (never run yet; run when Docker is up)

```bash
supabase start        # applies supabase/migrations on first start
supabase db reset     # re-applies from scratch; must finish with no error
supabase test db      # runs supabase/tests/*.sql
supabase db lint --level warning     # expect no warnings from our functions
```

Expected `supabase test db` output (file order, every file `ok`, no `not ok`):

```
supabase/tests/01_rls.sql ............... ok
supabase/tests/02_invites.sql ........... ok
supabase/tests/03_push_changes.sql ...... ok
supabase/tests/04_schema_and_grants.sql . ok
All tests successful.
Files=4, Tests=147
Result: PASS
```

If the count differs, a `plan(n)` is off: fix the number, not the assertion.

Manual checks (`supabase status` gives the API URL and keys; `$ANON` = anon key):

1. Realtime publication:
   `select tablename from pg_publication_tables where pubname='supabase_realtime' and schemaname='public';`
   returns `categories`, `recurring_rules`, `entries` and nothing else.
2. Failed attempt persists over PostgREST: sign up two users by email
   (`POST /auth/v1/signup`), user A `create_household` + `create_invite`, user B
   `POST /rest/v1/rpc/join_household` with `{"p_code":"KH-ZZZZ","p_display_name":"B"}`. Expect 200
   `{"status":"invalid_code"}`, then as the DB owner
   `select count(*) from failed_join_attempts` is 1 (the row survived the response).
3. Anon is refused: `POST /rest/v1/rpc/push_changes` and `GET /rest/v1/entries` with only the
   anon key (no user JWT) both return 401/403 (`42501`), same for `join_household`.
4. Concurrent join: with a household that has one member and one live code, two different users
   call `join_household` with that code at the same time from two sessions (second session
   starts while the first is held open in a transaction, or via two parallel curl calls).
   Exactly one gets `joined`; the other gets `household_full` or `code_used`; the household never
   has more than two members.

## Client contract (for M3-T5..T9)

- PostgrestException messages raised by RPCs: `already_in_household`, `no_household`,
  `household_full`, `too_many_attempts`, `bad_table`, `bad_rows`, `bad_clock`, `forbidden`,
  `invalid_category`, `invalid_name`, `code_generation_failed`.
- `join_household` returns a Map: `{status: 'joined', household_id}` or `{status}` with status
  `invalid_code` | `code_expired` | `code_used`. Those three count toward the attempt cap.
  `already_in_household`, `household_full`, `too_many_attempts` and `invalid_name` come as a
  PostgrestException message and are non-counted refusals (show their own message; do not tell the
  user to retype the code). `invalid_name` is checked before the code lookup.
- `create_household` and `join_household` trim the display name and require 1-40 characters
  (`invalid_name`).
- `push_changes` returns `{applied, skipped, server_time}`. Every row must be a JSON object with
  every column of the table except `server_updated_at` (explicit nulls; `skipped_months` is a
  JSON array of `'YYYY-MM-01'` strings, `template` a JSON object), else `bad_rows`. `forbidden`,
  `invalid_category`, `bad_rows` and `bad_clock` (client_modified_at more than 1 day ahead of the
  server clock) abort the whole batch (nothing written) and are non-retryable: retrying the same
  batch fails the same way.
- Push order is categories -> recurring_rules -> entries. The engine stops pushing later tables
  when an earlier table fails, so entries never reach the server before their category.
- Invite code: `KH-` plus 4 chars from `ABCDEFGHJKMNPQRSTUVWXYZ23456789`, single use, 24 h.
- Pull: `server_updated_at >= cursor - 10 s order by server_updated_at, id`
  (indexes `*_sync` on `(household_id, server_updated_at, id)`).

## Deviations from the spec and G9.5

1. `join_household` returns a status map on a bad code instead of raising. A raised exception rolls back
   the `failed_join_attempts` insert, so the spec's cap could never count a failure.
2. Invite suffix is 4 chars (G9.5 item 2 and `KH-XXXX` in the design), not 6; the spec comment
   saying 6 is the inconsistency. The alphabet drops L as well as 0, O, 1, I.
3. `household_members` gets `unique (user_id)` so one-household-per-user is enforced by the
   database, not only by the RPC checks (closes a concurrent-join race).
4. `create_invite` also deletes codes expired over 7 days ago, to keep the primary key space free.
5. Policy `sl_read` dropped: `sl_all` (for all) already covers select.
6. Table privileges are revoked from `anon` and `authenticated`, then re-granted as
   select-only (sheet_links: full). RLS alone would have left write grants in place.
7. `household_members.display_name` has a check: 1-40 characters after trim. The RPCs trim before
   storing and raise `invalid_name`; the check is the backstop.
8. `create_invite` raises `code_generation_failed` after 10 unique-violation retries. It purges
   only the caller's earlier unused codes and codes expired more than 7 days ago (so
   `code_expired` can be reported, and no other household's live code is touched).
9. `failed_join_attempts` rows older than 1 day are purged on every `join_household`, and a user's
   rows are cleared on a successful join. Cap: 5 per user per hour, plus a global cap of more
   than 50 in the last hour (`too_many_attempts`).
10. All policies are `to authenticated` (not `public`). `sheet_links` also checks that
    `owner_user_id` is a member of that household, and has the `touch_server_updated_at` trigger.
11. `join_household` and `create_invite` lock the household row (`for update`) before counting
    members, so two concurrent joins cannot both pass the count; the loser gets `household_full`,
    not a raw unique violation. Lock order is household, then invite, in both.
12. All SECURITY DEFINER functions use `search_path = public, pg_temp`.
13. `push_changes` rejects `client_modified_at` more than 1 day in the future (`bad_clock`) so a
    wrong phone clock cannot make a row win every later last-write-wins comparison.
14. JSON shape checks: `recurring_rules.template` and `sheet_links.column_map` must be JSON
    objects. `recurring_rules.skipped_months` is `date[]`; on the wire it is an array of
    `'YYYY-MM-01'` strings.
