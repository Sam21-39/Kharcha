# Kharcha — System Design & Technical Specification

**Version 1.0 · 3 Dec 2026 · Owner: Sumit**
Monthly household expense tracker for two people. iOS-first Flutter app (Liquid Glass look), offline-first, optional cloud sync between two phones, two-way Google Sheets sync, CSV import/export.

Companion artifacts: Kharcha Design System (tokens, components) and Kharcha App Screens (39 screens).

---

## 0. TL;DR

| Decision | Choice | Why in one line |
|---|---|---|
| Source of truth on device | **Drift (SQLite), encrypted with SQLCipher** | Works with no account and no network; SQL for budget maths |
| Cloud backend | **Supabase** (Postgres + Auth + RLS + Realtime) | Relational ledger, row-level security per household, SQL mirrors Drift |
| Sync model | Outbox push + cursor pull, last-write-wins per row, soft deletes | Two writers, tiny data, conflicts rare; simplest correct model |
| Google Sheets | **Client-side** via Google Sheets API with the user's own token; one "sheet owner" phone syncs | No server holds Google tokens; no double writes |
| Flutter | **3.50.1 / Dart 3.14**, pinned with FVM | Current stable (Nov 2026) |
| UI kit | `cupertino_ui` package + own Kharcha widgets on design tokens | Built-in Cupertino is deprecated in 3.50 |
| State | `flutter_bloc` — Cubit by default, Bloc where events need transformers | Matches existing team practice |
| Navigation | `go_router` with `StatefulShellRoute` for the 4 tabs | Deep links (`kharcha://add`) for the widget |
| DI | `get_it` + `injectable` | Codegen, environment-specific registrations |
| Effort | ~10–12 weeks part-time, solo | See §17 |
| Running cost | ₹0/month on free tiers + Apple Developer fee | See §18 |

---

## 1. Problem statement

**Business/user problem.** Sumit and Sweta track household money in a Google Sheet (Dec 2026 – Dec 2027). It works on a laptop but is slow and error-prone on a phone, so day-to-day spends go unlogged and the monthly picture is wrong.

**Technical problem.** Build a phone-first app where logging a spend takes ~3 taps, both phones see the same data, it works offline, and the existing Sheet stays usable (import once, then keep in sync), without running a server that needs babysitting.

**Constraints**
- Solo developer, evenings/weekends. Low maintenance beats feature breadth.
- Two users, one household. Volume: ~10 entries/day → ~4,000 rows/year. Data size is trivial.
- Must work fully without sign-in (local-only mode).
- iOS first; Android later from the same codebase.
- Indian context: ₹, lakh grouping, UPI as the main payment mode.

**Assumptions**
- One household per user in v1 (no multi-household switching).
- One currency (INR). Amounts stored in paise.
- The Google Sheet remains a *mirror*, not the database.

**Risks (top 5)** — expanded in §18
1. Sync bugs causing duplicate or lost entries.
2. Google OAuth "sensitive scope" verification for Sheets access.
3. Supabase free project pausing when idle.
4. Liquid Glass fidelity in Flutter (BackdropFilter is an approximation).
5. Sheet layout edited by hand breaking the mapping.

---

## 2. Requirements

### 2.1 Functional (v1)
| # | Requirement |
|---|---|
| F1 | Add/edit/delete expense and income; keypad-first add in ≤3 taps |
| F2 | Categories (13 seeded from the Sheet), grouped Needs / Wants / Savings |
| F3 | Monthly budget per category; Home shows left to spend, OK per day, status |
| F4 | Who paid (A / B / Joint) and who it's for (Both / Just me) on each expense |
| F5 | Settle up: balance from "For both" spends paid personally; mark settled |
| F6 | Recurring entries (rent, EMI, SIP, salary) auto-added monthly |
| F7 | Insights: category breakdown, income vs spent by month, who paid |
| F8 | Optional Google sign-in; household with partner via invite code |
| F9 | Two-way sync between both phones |
| F10 | Two-way Google Sheets sync with the existing "Our Home Budget" Sheet |
| F11 | CSV import (with column mapping + duplicate check) and CSV export |
| F12 | Face ID lock, daily reminder, home screen widget |

### 2.2 Non-functional
| Area | Target |
|---|---|
| Cold start → Home | < 1.0 s on iPhone 13 |
| Save expense (tap → toast) | < 100 ms (local write only) |
| Sync latency between phones | < 5 s when both online and foreground (Realtime nudge) |
| Offline | 100% of features except sign-in, invite, Sheets sync |
| Data loss | Zero: every local write is durable before UI confirms |
| Security | Data encrypted at rest on device; RLS on every cloud table |
| Accessibility | Dynamic Type, VoiceOver labels, 4.5:1 contrast, Reduce Transparency |
| Crash-free sessions | ≥ 99.5% |

### 2.3 Non-goals (v1)
Bank SMS/UPI auto-import, receipts/photos, multiple currencies, more than 2 members, web app, AI categorisation. Each is listed in §19 as a later option.

---

## 3. Backend options

### 3.1 Options compared

| | A. Local only + Sheets | B. Firebase (Firestore) | **C. Supabase (Postgres)** |
|---|---|---|---|
| Two-phone sync | Only via the Sheet (slow, fragile) | Built-in offline cache + listeners | Own sync engine over Drift (~400 LOC) |
| Works without account | Yes | Needs anonymous auth hacks, or a second local store anyway | Yes (Drift is the store) |
| Data model fit | — | Documents; budget maths needs client aggregation or denormalised counters | Relational; SQL `SUM … GROUP BY` both locally and on server |
| Access control | — | Security Rules (good) | Row-level security in SQL (good, testable with pgTAP) |
| Local DB parity | — | Firestore cache ≠ queryable SQL | Same tables in Drift and Postgres |
| Vendor lock-in | None | High (Firestore API) | Low (plain Postgres, exportable) |
| Free tier fit | n/a | Fits easily | Fits easily (pauses when idle, §18) |
| Effort | Low, but sync quality poor | Low–medium | Medium |

### 3.2 Recommendation: **C — Drift offline-first + Supabase sync**

**Engineering:** one relational schema on both sides, SQL for every calculation, RLS policies are plain SQL you can unit-test, and the app never depends on the network for correctness.
**Business:** ₹0 running cost, no lock-in, and the same backend can later power a web dashboard or more households if this becomes a product.
**Why not Firebase:** Firestore's offline cache is excellent, but the app must also work with *no* account. That means a local database anyway, and then Firestore becomes a second, differently-shaped store to keep in sync. If local-only mode were dropped, Firebase would be the lower-effort choice.

---

## 4. High-level architecture

```mermaid
flowchart LR
  subgraph PhoneA[iPhone: Sumit]
    UIa[Flutter UI<br/>Cubits/Blocs] --> Repo_a[Repositories]
    Repo_a --> Drift_a[(Drift SQLite<br/>SQLCipher)]
    Repo_a --> Outbox_a[(Outbox)]
    Sync_a[SyncEngine] --> Outbox_a
    Sheets_a[SheetsSync<br/>sheet owner only]
    Widget_a[WidgetKit ext] -. App Group .- Drift_a
  end
  subgraph PhoneB[iPhone: Sweta]
    UIb[Flutter UI] --> Repo_b[Repositories] --> Drift_b[(Drift)]
    Sync_b[SyncEngine]
  end
  subgraph Supabase
    Auth[Auth<br/>Google ID token]
    PG[(Postgres + RLS)]
    RT[Realtime<br/>change nudges]
    RPC[RPCs: create_household,<br/>join_household, push_changes]
  end
  GS[(Google Sheet<br/>Our Home Budget)]
  Sync_a <-->|HTTPS| RPC
  Sync_b <-->|HTTPS| RPC
  RT -->|websocket| Sync_a
  RT -->|websocket| Sync_b
  RPC --> PG
  Sheets_a <-->|Sheets API v4<br/>user's OAuth token| GS
```

**Principles**
1. **Local first.** UI reads only from Drift (reactive streams). Network never blocks the UI.
2. **Every write = local transaction + outbox row**, in the same SQLite transaction.
3. **Server is a relay + backup**, not the brain. All money calculations run locally.
4. **Idempotent everything.** Client-generated UUIDs; recurring occurrences use deterministic UUIDv5 so both phones generate the *same* id.

---

## 5. Data model

### 5.1 Conventions
- `id uuid` generated on the client (UUIDv7 for time-ordering; UUIDv5 for recurring occurrences).
- Money: `amount_paise bigint` (₹1,450 → `145000`). Never floats.
- Dates: `occurred_on date` (the user's local calendar day) + `created_at timestamptz`.
- Sync columns on every synced table: `household_id`, `client_modified_at timestamptz`, `server_updated_at timestamptz` (server-set), `modified_by uuid`, `deleted_at timestamptz` (soft delete).

### 5.2 Postgres schema (Supabase)

```sql
-- ===== Households & membership =====
create table households (
  id uuid primary key,
  name text not null default 'Our home',
  currency text not null default 'INR',
  month_start_day smallint not null default 1 check (month_start_day between 1 and 28),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create table household_members (
  household_id uuid references households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  display_name text not null,
  payer_slot text not null check (payer_slot in ('A','B')),   -- A = solid badge, B = outlined
  role text not null default 'member' check (role in ('owner','member')),
  joined_at timestamptz not null default now(),
  primary key (household_id, user_id),
  unique (household_id, payer_slot)
);

create table household_invites (
  code text primary key,                       -- 'KH-4829' style, 6 chars, no 0/O/1/I
  household_id uuid not null references households(id) on delete cascade,
  created_by uuid not null references auth.users(id),
  expires_at timestamptz not null default now() + interval '24 hours',
  used_by uuid references auth.users(id),
  used_at timestamptz
);

-- ===== Synced tables =====
create table categories (
  id uuid primary key,
  household_id uuid not null references households(id) on delete cascade,
  name text not null,
  short_name text not null,
  icon text not null,                          -- heroicon name, e.g. 'shopping-cart'
  grp text not null check (grp in ('essential','lifestyle','savings')),
  monthly_budget_paise bigint not null default 0 check (monthly_budget_paise >= 0),
  sort_order int not null default 0,
  archived boolean not null default false,
  client_modified_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  modified_by uuid,
  deleted_at timestamptz
);

create table entries (
  id uuid primary key,
  household_id uuid not null references households(id) on delete cascade,
  kind text not null check (kind in ('expense','income','transfer')),  -- transfer = settle-up payment
  amount_paise bigint not null check (amount_paise > 0),
  occurred_on date not null,
  category_id uuid references categories(id),        -- null for income/transfer
  income_source text,                                -- 'Salary','Freelance','Gift','Refund','Other'
  payer text not null check (payer in ('A','B','J')),
  payee text check (payee in ('A','B')),             -- transfer only: who received
  split text not null default 'both' check (split in ('both','self')),
  payment_mode text,                                 -- 'UPI','Cash','Card','Net banking','Auto-debit'
  note text check (char_length(note) <= 200),
  recurring_rule_id uuid,
  source text not null default 'app' check (source in ('app','recurring','csv','sheet')),
  sheet_row_key text,                                -- Sheets mapping, see §8
  client_modified_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  modified_by uuid,
  deleted_at timestamptz
);
create index entries_household_month on entries (household_id, occurred_on) where deleted_at is null;
create index entries_sync on entries (household_id, server_updated_at);

create table recurring_rules (
  id uuid primary key,
  household_id uuid not null references households(id) on delete cascade,
  template jsonb not null,                    -- kind, amount_paise, category_id, payer, split, payment_mode, note
  day_of_month smallint not null check (day_of_month between 1 and 28),
  starts_on date not null,
  ends_on date,
  skipped_months date[] not null default '{}',
  paused boolean not null default false,
  client_modified_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  modified_by uuid,
  deleted_at timestamptz
);

create table sheet_links (                    -- one per household
  household_id uuid primary key references households(id) on delete cascade,
  owner_user_id uuid not null references auth.users(id),  -- only this user's phone talks to Sheets
  spreadsheet_id text not null,
  expenses_tab text not null default 'Expenses',
  income_tab text not null default 'Income',
  column_map jsonb not null,
  last_synced_at timestamptz,
  server_updated_at timestamptz not null default now()
);

-- ===== Server-maintained timestamps =====
create or replace function touch_server_updated_at() returns trigger language plpgsql as $$
begin new.server_updated_at := clock_timestamp(); return new; end $$;

create trigger t_categories before insert or update on categories for each row execute function touch_server_updated_at();
create trigger t_entries before insert or update on entries for each row execute function touch_server_updated_at();
create trigger t_recurring before insert or update on recurring_rules for each row execute function touch_server_updated_at();
```

### 5.3 Row-level security

```sql
create or replace function is_member(h uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from household_members where household_id = h and user_id = auth.uid())
$$;

alter table households enable row level security;
alter table household_members enable row level security;
alter table household_invites enable row level security;
alter table categories enable row level security;
alter table entries enable row level security;
alter table recurring_rules enable row level security;
alter table sheet_links enable row level security;

create policy hh_read on households for select using (is_member(id));
create policy hm_read on household_members for select using (is_member(household_id));

-- Synced tables: members read; all writes go through push_changes() (security definer)
create policy cat_read on categories for select using (is_member(household_id));
create policy ent_read on entries for select using (is_member(household_id));
create policy rec_read on recurring_rules for select using (is_member(household_id));
create policy sl_read on sheet_links for select using (is_member(household_id));
create policy sl_write on sheet_links for all using (is_member(household_id)) with check (is_member(household_id));
-- invites: no direct access; only via RPCs
```

### 5.4 RPCs

```sql
-- Create household + caller as member A + seed categories (seed done client-side then pushed)
create or replace function create_household(p_id uuid, p_name text, p_display_name text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if exists (select 1 from household_members where user_id = auth.uid()) then
    raise exception 'already_in_household';
  end if;
  insert into households(id, name, created_by) values (p_id, p_name, auth.uid());
  insert into household_members(household_id, user_id, display_name, payer_slot, role)
  values (p_id, auth.uid(), p_display_name, 'A', 'owner');
end $$;

create or replace function create_invite() returns text
language plpgsql security definer set search_path = public as $$
declare h uuid; c text;
begin
  select household_id into h from household_members where user_id = auth.uid();
  if h is null then raise exception 'no_household'; end if;
  if (select count(*) from household_members where household_id = h) >= 2 then raise exception 'household_full'; end if;
  c := 'KH-' || upper(substr(translate(encode(gen_random_bytes(6),'base64'),'+/0O1Il=','XYZWVUTS'),1,4));
  insert into household_invites(code, household_id, created_by) values (c, h, auth.uid());
  return c;
end $$;

create or replace function join_household(p_code text, p_display_name text) returns uuid
language plpgsql security definer set search_path = public as $$
declare inv household_invites;
begin
  select * into inv from household_invites
   where code = upper(p_code) and used_at is null and expires_at > now() for update;
  if not found then raise exception 'invalid_or_expired_code'; end if;
  insert into household_members(household_id, user_id, display_name, payer_slot)
  values (inv.household_id, auth.uid(), p_display_name, 'B');
  update household_invites set used_by = auth.uid(), used_at = now() where code = inv.code;
  return inv.household_id;
end $$;

-- Batched upsert with last-write-wins on client_modified_at
create or replace function push_changes(p_table text, p_rows jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare r jsonb; applied int := 0; rejected jsonb := '[]';
begin
  if p_table not in ('categories','entries','recurring_rules') then raise exception 'bad_table'; end if;
  for r in select * from jsonb_array_elements(p_rows) loop
    if not is_member((r->>'household_id')::uuid) then raise exception 'forbidden'; end if;
    execute format($f$
      insert into %1$I select * from jsonb_populate_record(null::%1$I, $1)
      on conflict (id) do update set (%2$s) = (select %2$s from jsonb_populate_record(null::%1$I, $1))
      where %1$I.client_modified_at < excluded.client_modified_at
        and %1$I.household_id = excluded.household_id
    $f$, p_table, (select string_agg(quote_ident(column_name), ',')
                   from information_schema.columns
                   where table_name = p_table and column_name not in ('id','household_id','server_updated_at')))
    using r || jsonb_build_object('modified_by', auth.uid());
    applied := applied + 1;
  end loop;
  return jsonb_build_object('applied', applied, 'server_time', clock_timestamp());
end $$;
```

> Rate limiting for `join_household`: add a `failed_join_attempts` table keyed by `auth.uid()` and refuse after 5 failures/hour. Codes are 4 chars from a 28-char alphabet (~600k combinations) and expire in 24 h; with the attempt cap, brute force is impractical.

### 5.5 Local Drift schema (mirror + sync tables)

Same columns as §5.2 for `categories`, `entries`, `recurring_rules`, plus:

```dart
// lib/core/database/tables/sync_tables.dart
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get tableName_ => text().named('table_name')();
  TextColumn get rowId => text()();
  DateTimeColumn get queuedAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
}

class SyncState extends Table {           // one row per synced table
  TextColumn get tableName_ => text().named('table_name')();
  DateTimeColumn get lastPulledServerTime => dateTime().nullable()();
  @override Set<Column> get primaryKey => {tableName_};
}

class LocalProfile extends Table {        // single row; works with no account
  TextColumn get householdId => text()();          // generated locally on first launch
  TextColumn get selfSlot => text()();             // 'A' or 'B'
  TextColumn get nameA => text()();
  TextColumn get nameB => text().nullable()();
  TextColumn get supabaseUserId => text().nullable()();
  BoolColumn get faceIdLock => boolean().withDefault(const Constant(true))();
  TextColumn get reminderTime => text().nullable()();  // '21:00'
  @override Set<Column> get primaryKey => {householdId};
}
```

Local-only users get a locally generated `household_id`. On first sign-in, that id is used in `create_household`, so nothing needs re-keying.

---

## 6. Sync engine

### 6.1 Push (local → server)
1. Any repository write runs in one Drift transaction: upsert row (with `client_modified_at = now()`), insert `Outbox(table, rowId)`.
2. `SyncEngine.push()` reads outbox in `seq` order, groups by table, loads current row state (deduped: last state wins), sends batches of ≤200 to `push_changes`.
3. On success: delete those outbox rows. On network error: exponential backoff (2s → 5 min cap), `attempts++`. On `forbidden`: stop and surface "Sign in again".

### 6.2 Pull (server → local)
```
select * from <table>
 where household_id = :hh and server_updated_at > :lastPulledServerTime
 order by server_updated_at limit 500
```
- Apply each row locally **only if** `remote.client_modified_at >= local.client_modified_at` **and** the row has no pending outbox entry (a pending local edit wins until pushed).
- Set `lastPulledServerTime` = max `server_updated_at` seen. Loop until < 500 rows.
- Uses `server_updated_at` (server clock) as the cursor so phone clock drift can't skip rows.

### 6.3 Triggers
| Trigger | Action |
|---|---|
| App foreground / resume | push then pull |
| Local write | debounce 2 s → push |
| Supabase Realtime `postgres_changes` on `entries`, `categories`, `recurring_rules` filtered by `household_id` | pull (the payload is only a nudge; pull is the truth) |
| Background | `workmanager` / BGAppRefreshTask, best-effort (iOS decides frequency) |
| Pull-to-refresh on Activity | push then pull |

### 6.4 Conflicts
Row-level last-write-wins by `client_modified_at`. Two people editing the *same* entry within seconds is the only conflict case and is rare in a 2-person household. Deletes are soft (`deleted_at`), so a delete is just an edit and follows the same rule. Hard purge of soft-deleted rows after 90 days by a `pg_cron` job.

### 6.5 Recurring entries without duplicates
Each occurrence id = `UUIDv5(namespace, ruleId + 'YYYY-MM')`. Both phones run `RecurringGenerator` on launch and at midnight, inserting any due occurrence with that id. If both generate it, the second write is the same row — no duplicate. Editing an occurrence edits that row; skipping a month adds it to `skipped_months`.

### 6.6 Local-only → cloud migration
On first sign-in: `create_household(localHouseholdId)` → enqueue every local row in outbox → push. Partner joining: `join_household(code)` → wipe partner's local demo data (with confirm alert) → set `household_id` → full pull.

---

## 7. Auth

- **Provider:** Google only (matches Sheets). Native `google_sign_in` gives an ID token → `supabase.auth.signInWithIdToken(provider: OAuthProvider.google, idToken, accessToken)`.
- **Sign in with Apple:** App Store guideline 4.8 requires an equivalent privacy-focused login option when a third-party login is offered as the primary account. Ship Apple Sign-In alongside Google (Supabase supports it) unless the app stays personal/TestFlight-only.
- **Scopes:** `email`, `profile` at sign-in. Sheets scope requested **only** when the user taps "Link Google Sheet" (incremental auth).
- **Session:** Supabase session in `flutter_secure_storage` (Keychain). Refresh handled by `supabase_flutter`.

---

## 8. Google Sheets two-way sync

### 8.1 Approach
Client-side, on the **sheet owner's phone only** (`sheet_links.owner_user_id`). The partner's entries reach the Sheet via Supabase → owner's phone → Sheet. One writer means no duplicate rows and no lock coordination.

- API: Google Sheets API v4 via `googleapis` + `extension_google_sign_in_as_googleapis_auth`.
- Scope: `https://www.googleapis.com/auth/spreadsheets` (sensitive). Keep the Google Cloud OAuth app in **Testing** mode with both Gmail accounts as test users → no Google verification needed for personal use. If published, verification is required (§18).

### 8.2 Mapping to the existing Sheet
Expenses tab today: `A Date · B What · C Amount · D Category · E Who paid · F Payment mode · G Notes · H Month (auto) · I Group (auto)`, header on row 4, data from row 5.

Add **column J "Kharcha ID"** (can be hidden/grouped). H and I are ARRAYFORMULA columns and keep working.

| Sheet | App |
|---|---|
| A Date | `occurred_on` |
| B What was it? | `note` |
| C Amount (₹) | `amount_paise / 100` |
| D Category | `categories.name` (exact match; unknown → ask on first sync) |
| E Who paid | `A` → name A, `B` → name B, `J` → "Joint" |
| F Payment mode | `payment_mode` |
| G Notes | — (kept as-is; app does not write) |
| J Kharcha ID | `entries.id` |

Income tab: `A Date · B Source · C Received by · D Amount · E Notes · (F auto) · G Kharcha ID`.

### 8.3 Algorithm (every sync, owner phone)
1. `values.get` A5:J on both tabs (≤ 4,000 rows, one call each).
2. Rows **without** an ID → new entries from the Sheet: create locally with `source='sheet'`, then write the new ID back to column J (`values.batchUpdate`).
3. Rows **with** an ID → compare a row hash with `sheet_row_key` stored on the entry. Sheet changed and app unchanged since last sync → apply Sheet values. Both changed → app wins (newest), Sheet row is overwritten.
4. App entries changed since `last_synced_at` → `batchUpdate` their row (found by ID) or `append` new rows.
5. Deleted in app → delete the Sheet row (`batchUpdate` `deleteDimension`, bottom-up). ID missing from Sheet but present in app → treat as deleted in Sheet → soft-delete in app (shows a "Removed in Sheet" toast with Undo).
6. Store `last_synced_at`, new row hashes.

Frequency: on app open (if > 15 min since last), after 20 local changes, and from Settings → "Sync now". Quota is 60 read + 60 write requests/minute per user; one sync uses ~4–6 requests.

### 8.4 Failure modes
| Case | Handling |
|---|---|
| Header row changed / columns moved | Validate headers before writing; abort with "Sheet columns changed" banner (screen: Sync error) |
| Category typed in Sheet not in app | Prompt once to map or create |
| Amount with "₹" / commas / lakh grouping | Parser strips symbols, accepts `1,49,000` and `149000.50` |
| Token expired / revoked | Re-auth prompt; Sheets sync paused, app keeps working |

---

## 9. CSV import / export

- **Import:** `file_picker` → `csv` parse (auto-detect delimiter, UTF-8 BOM) → header auto-mapping by synonyms (`Date`, `What was it?`, `Amount (₹)`, `Category`, `Paid By`/`Who paid`, `Payment Mode`) → preview screen with mapping, new vs duplicate counts → insert in one transaction.
- **Duplicate key:** `sha1(occurred_on | amount_paise | category | payer | note.lower.trim)`. Duplicates skipped by default.
- **Dates:** accepts `dd-MMM-yyyy`, `dd/MM/yyyy`, ISO. Ambiguous `03/04/2027` is read day-first (Indian convention) and shown in preview.
- **Export:** month range → two CSVs (expenses, income) in the Sheet's column order → `share_plus`. "Send to Google Sheet" = §8 sync.

---

## 10. Flutter application architecture

### 10.1 Toolchain

```bash
# FVM
dart pub global activate fvm
fvm install 3.50.1
fvm use 3.50.1 --pin           # writes .fvmrc; commit it
fvm flutter --version          # Flutter 3.50.1 · Dart 3.14.x
```

```json
// .vscode/settings.json
{ "dart.flutterSdkPath": ".fvm/versions/3.50.1", "search.exclude": { "**/.fvm": true } }
```

`.gitignore`: `.fvm/versions/` (keep `.fvmrc`).

**Flutter 3.50 specifics that affect this app**
- Built-in `material.dart` / `cupertino.dart` are deprecated in 3.50; use the standalone **`cupertino_ui`** package (and `material_ui` only if needed). Existing code: `dart fix --apply --code=migrate_design_widgets`.
- **Swift Package Manager** for iOS plugins: CocoaPods stops accepting updates (Dec 2026 deadline) and 3.50 warns when SPM is off. Enable from day one: `fvm flutter config --enable-swift-package-manager`.
- FFIgen is stable → optional native Liquid Glass later (§10.10).
- `dart migrate` for future SDK bumps.

### 10.2 Project structure (feature-first, Clean Architecture)

```
kharcha/
├─ .fvmrc
├─ analysis_options.yaml           # very_good_analysis + custom
├─ env/dev.json, env/prod.json     # --dart-define-from-file (Supabase URL, anon key, Google client IDs)
├─ supabase/                       # Supabase CLI project
│  ├─ migrations/*.sql
│  └─ tests/*.sql                  # pgTAP RLS tests
├─ ios/
│  ├─ Runner/
│  └─ KharchaWidget/               # WidgetKit extension (Swift)
└─ lib/
   ├─ main_dev.dart / main_prod.dart
   ├─ app/
   │  ├─ app.dart                  # CupertinoApp.router, theme, localizations
   │  ├─ router/app_router.dart    # go_router config, redirects
   │  └─ di/injection.dart         # @InjectableInit
   ├─ core/
   │  ├─ design/                   # KColors, KText, KSpace, KRadius, KGlass, widgets (KButton, KChip, KToast…)
   │  ├─ database/                 # Drift AppDatabase, tables, DAOs, migrations
   │  ├─ money/                    # Paise type, INR formatter (lakh grouping), parser
   │  ├─ time/                     # Clock abstraction, month math (MonthKey)
   │  ├─ result/                   # sealed Result<T> / Failure
   │  ├─ ids/                      # uuid v7/v5
   │  └─ logging/
   └─ features/
      ├─ onboarding/
      ├─ auth/
      ├─ household/                # create/join, invite code
      ├─ entries/                  # add/edit/delete, activity list, search
      ├─ categories/
      ├─ budgets/                  # month summary, per-category status
      ├─ recurring/
      ├─ insights/
      ├─ settle_up/
      ├─ sync/                     # SyncEngine, Realtime listener
      ├─ sheets/                   # Google Sheets sync
      ├─ import_export/            # CSV
      ├─ settings/
      ├─ security/                 # Face ID lock, privacy blur
      ├─ reminders/
      └─ widget_bridge/            # home_widget writes
```

Each feature:
```
features/entries/
├─ data/      entries_repository_impl.dart, entries_dao.dart (Drift), mappers
├─ domain/    entry.dart (freezed), entries_repository.dart (abstract), use_cases/ (only non-trivial ones)
└─ presentation/  cubit/, bloc/, pages/, widgets/
```

> **Pragmatic rule:** use cases exist only where there's real logic (`ComputeMonthSummary`, `ComputeSettleUp`, `GenerateRecurring`, `ImportCsv`). Simple CRUD goes Cubit → Repository directly. No pass-through use cases.

### 10.3 Dependency injection (get_it + injectable)

```dart
// lib/app/di/injection.dart
final getIt = GetIt.instance;

@InjectableInit(preferRelativeImports: true)
Future<void> configureDependencies(String env) async => getIt.init(environment: env);

// lib/app/di/register_module.dart
@module
abstract class RegisterModule {
  @preResolve @lazySingleton
  Future<AppDatabase> db(KeyStore keys) => AppDatabase.open(keys);   // SQLCipher key from Keychain

  @lazySingleton
  SupabaseClient supabase() => Supabase.instance.client;

  @lazySingleton
  Clock clock() => const Clock();
}

@LazySingleton(as: EntriesRepository)
class EntriesRepositoryImpl implements EntriesRepository {
  EntriesRepositoryImpl(this._db, this._clock, this._ids);
  // ...
}
```

Environments: `dev` (Supabase local via CLI), `prod`. Tests register fakes with `getIt.registerSingleton<…>(Fake…)` or construct cubits directly.

### 10.4 Navigation (go_router)

```dart
final router = GoRouter(
  initialLocation: '/home',
  refreshListenable: appState,                     // lock + onboarding status
  redirect: (context, state) {
    if (!appState.onboarded) return state.matchedLocation.startsWith('/onboarding') ? null : '/onboarding';
    if (appState.locked) return '/lock';
    return null;
  },
  routes: [
    GoRoute(path: '/lock', builder: (_, __) => const LockPage()),
    GoRoute(path: '/onboarding', builder: (_, __) => const WelcomePage(), routes: [
      GoRoute(path: 'sign-in', builder: (_, __) => const SignInPage()),
      GoRoute(path: 'import', builder: (_, __) => const ImportStartPage()),
      GoRoute(path: 'household', builder: (_, __) => const HouseholdPage()),
      GoRoute(path: 'join', builder: (_, __) => const JoinHouseholdPage()),
      GoRoute(path: 'budgets', builder: (_, __) => const BudgetsSetupPage()),
      GoRoute(path: 'permissions', builder: (_, __) => const PermissionsPage()),
    ]),
    StatefulShellRoute.indexedStack(
      builder: (_, __, shell) => GlassTabScaffold(shell: shell),   // floating glass tab bar + add button
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, __) => const HomePage(), routes: [
          GoRoute(path: 'budgets', builder: (_, __) => const BudgetsPage()),
          GoRoute(path: 'settle-up', builder: (_, __) => const SettleUpPage()),
        ])]),
        StatefulShellBranch(routes: [GoRoute(path: '/activity', builder: (_, __) => const ActivityPage(), routes: [
          GoRoute(path: 'entry/:id', builder: (_, s) => EditEntryPage(id: s.pathParameters['id']!)),
        ])]),
        StatefulShellBranch(routes: [GoRoute(path: '/insights', builder: (_, __) => const InsightsPage())]),
        StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (_, __) => const SettingsPage(), routes: [
          GoRoute(path: 'sync', builder: (_, __) => const DataSyncPage()),
          GoRoute(path: 'recurring', builder: (_, __) => const RecurringPage()),
          GoRoute(path: 'reminder', builder: (_, __) => const ReminderPage()),
          GoRoute(path: 'import', builder: (_, __) => const ImportPreviewPage()),
        ])]),
      ],
    ),
    // Modal sheet over everything; deep link kharcha://add from the widget
    GoRoute(path: '/add', pageBuilder: (_, s) => CupertinoSheetPage(
      child: AddEntrySheet(mode: s.uri.queryParameters['mode'] ?? 'expense'))),
  ],
);
```

### 10.5 State management map

| Feature | Type | Why | Main states |
|---|---|---|---|
| HomeCubit | Cubit | Combines 3 Drift streams | `loading`, `ready(MonthSummary, budgets, today)` |
| AddEntryBloc | **Bloc** | Rapid key events; `droppable` on Save to stop double-taps | `amountText`, `category`, `payer`, `split`, `date`, `canSave`, `status` |
| ActivityBloc | **Bloc** | Search debounced with `restartable` + 300 ms | `filters`, `days[]`, `query` |
| EditEntryCubit | Cubit | Form + delete | `entry`, `dirty`, `status` |
| BudgetsCubit | Cubit | | `rows[]`, `editing` |
| InsightsCubit | Cubit | Period switch | `period`, `breakdown`, `trend`, `whoPaid` |
| SettleUpCubit | Cubit | | `balance`, `direction`, `lines[]` |
| RecurringCubit | Cubit | | `rules[]`, `next` |
| SyncCubit | Cubit (app-wide) | Status chip + errors | `idle`, `syncing`, `error(kind)`, `lastSyncedAt` |
| SheetsSyncCubit | Cubit | | `notLinked`, `linked`, `syncing`, `error(columnsChanged…)` |
| AuthCubit | Cubit (app-wide) | | `signedOut`, `signedIn(user)` |
| LockCubit | Cubit (app-wide) | App lifecycle | `locked`, `unlocked` |
| ToastCubit | Cubit (app-wide) | One toast at a time | `message`, `action`, `kind` |

States are `freezed` sealed classes. Repositories expose `Stream`s (Drift `watch()`), so screens update instantly when sync applies remote changes.

### 10.6 Core domain logic (pure Dart, fully unit-tested)

```dart
// Month summary — the numbers on Home
MonthSummary computeMonthSummary({
  required List<Entry> monthEntries, required List<Category> cats, required DateTime today, required MonthKey month,
}) {
  final spendBudget = cats.where((c) => c.group != Group.savings).sumBy((c) => c.monthlyBudget);
  final expenses = monthEntries.where((e) => e.kind == Kind.expense);
  final saved = expenses.where((e) => cats.byId(e.categoryId).group == Group.savings).sumBy((e) => e.amount);
  final spent = expenses.sumBy((e) => e.amount) - saved;
  final income = monthEntries.where((e) => e.kind == Kind.income).sumBy((e) => e.amount);
  final left = spendBudget - spent;
  final daysLeft = month.isCurrent(today) ? month.lastDay.difference(today).inDays + 1 : 0;
  final status = spendBudget == 0 ? Status.noBudget
      : spent > spendBudget ? Status.over
      : spent >= spendBudget * 0.85 ? Status.almost : Status.onTrack;
  return MonthSummary(spent: spent, saved: saved, income: income, left: left,
      okPerDay: daysLeft > 0 && left > Paise.zero ? left ~/ daysLeft : Paise.zero, status: status);
}

// Settle up — "For both" spends paid personally, split 50/50, plus transfers sent by A (minus those sent by B)
SettleUp computeSettleUp(List<Entry> monthEntries) {
  var aPaid = Paise.zero, bPaid = Paise.zero, transfersAtoB = Paise.zero;
  for (final e in monthEntries) {
    if (e.kind == Kind.expense && e.split == Split.both && e.payer != Payer.joint) {
      e.payer == Payer.a ? aPaid += e.amount : bPaid += e.amount;
    }
    if (e.kind == Kind.transfer) transfersAtoB += e.payer == Payer.a ? e.amount : -e.amount;
  }
  // positive = B owes A. Plus, not minus: a transfer is money sent by its payer,
  // so the debtor paying the balance must net it to 0.
  final balance = (aPaid - bPaid) ~/ 2 + transfersAtoB;
  return SettleUp(balance: balance, sharedTotal: aPaid + bPaid);
}
```

Sample from the designs: Sweta paid ₹3,200 for both, Sumit ₹1,500 → (1,500 − 3,200)/2 = −₹850 → **Sumit owes Sweta ₹850**.

### 10.7 Design system in code

- `core/design/tokens.dart` generated from the design system `tokens.json` (small script in `tool/gen_tokens.dart`) → `KColors` as `CupertinoDynamicColor.withBrightness(color:, darkColor:)`.
- `KText`: Dynamic Type via `MediaQuery.textScalerOf`; amounts use `FontFeature.tabularFigures()`.
- Icons: `heroicons` package (outline, 1.5 stroke) or the SVGs via `flutter_svg`; same names as the design system table.
- `KGlass` widget:

```dart
class KGlass extends StatelessWidget {
  const KGlass({super.key, required this.child, this.tint = false, this.radius = KRadius.pill});
  final Widget child; final bool tint; final double radius;
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.highContrastOf(context) || context.watch<A11yCubit>().state.reduceTransparency;
    final c = KColors.of(context);
    final deco = BoxDecoration(
      color: reduce ? c.surface : (tint ? c.glassTint : c.glassFill),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: c.glassEdge, width: 0.5),
      boxShadow: [BoxShadow(color: c.shadow, blurRadius: 32, offset: const Offset(0, 8))],
    );
    final body = DecoratedBox(decoration: deco, child: child);
    if (reduce) return body;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24), child: body),
    );
  }
}
```
Reduce Transparency is read via a tiny platform channel (`UIAccessibility.isReduceTransparencyEnabled`) generated with FFIgen/Pigeon.

### 10.8 Error handling
```dart
sealed class Result<T> { const Result(); }
final class Ok<T> extends Result<T> { const Ok(this.value); final T value; }
final class Err<T> extends Result<T> { const Err(this.failure); final Failure failure; }

sealed class Failure { const Failure(); }
final class NetworkFailure extends Failure { const NetworkFailure(); }
final class AuthExpired extends Failure { const AuthExpired(); }
final class SheetColumnsChanged extends Failure { const SheetColumnsChanged(this.expected, this.found); final List<String> expected, found; }
final class ValidationFailure extends Failure { const ValidationFailure(this.field); final String field; }
```
Local writes never fail silently: Drift exceptions are caught in the repository, logged, and surfaced as a toast with Retry.

### 10.9 Platform features
| Feature | Implementation |
|---|---|
| Face ID lock | `local_auth`; `LockCubit` locks on cold start and after 60 s in background (`AppLifecycleListener`); app-switcher snapshot blurred via a native `applicationWillResignActive` overlay |
| Daily reminder | `flutter_local_notifications` zoned schedule at user time; on each save, if a reminder is due today, cancel today's instance ("skip if logged") |
| Home widget | `home_widget`: Flutter writes `{left, okPerDay, status, today[3]}` JSON to the App Group after each change; WidgetKit (SwiftUI) renders small/medium; tap → `kharcha://add` deep link → `/add` |
| Haptics | `HapticFeedback.selectionClick` per key, `lightImpact` on +, success on save |
| Deep links | `kharcha://add`, `kharcha://add?mode=income` (Universal Links not needed) |

### 10.10 Liquid Glass fidelity
Flutter's `BackdropFilter` gives blur + tint, not refraction. Two upgrade paths if the approximation isn't good enough:
1. **Native tab bar via platform view:** a SwiftUI `TabView` glass bar embedded with `UiKitView`, talking to Dart over FFIgen-generated bindings. Real iOS 27 glass, more integration work.
2. Wait for `cupertino_ui` to ship Liquid Glass components; now that it's decoupled from the SDK it can update independently.
v1 ships with `KGlass`; the design already defines the Reduce Transparency fallback.

---

## 11. Key flows

### 11.1 Add expense (online or offline)
```mermaid
sequenceDiagram
  participant U as User
  participant B as AddEntryBloc
  participant R as EntriesRepository
  participant D as Drift
  participant S as SyncEngine
  participant SB as Supabase
  U->>B: digits, category chip, Save
  B->>R: create(entry)
  R->>D: txn { insert entry; insert outbox }
  D-->>R: ok
  R-->>B: Ok(id)
  B-->>U: close sheet + toast "Saved ₹450 · Undo"
  Note over D: Home stream re-emits, numbers update
  S->>D: read outbox (debounced 2s)
  S->>SB: rpc push_changes(entries, [...])
  SB-->>S: applied
  S->>D: delete outbox rows
  SB-->>Partner: Realtime nudge → pull → partner Home updates
```

### 11.2 Partner joins
Owner: Settings → Household → Invite → `create_invite()` → shows `KH-4829` + share sheet. Partner: Welcome → "I already have a household" → Google sign-in → `join_household(code, name)` → full pull → Home.

### 11.3 Recurring generation
On launch, resume and local midnight: for each active rule, for each month from `max(starts_on, last generated)` to the current month where `day_of_month <= today` and month not in `skipped_months`, upsert the occurrence with its UUIDv5 id.

---

## 12. Security & privacy

| Layer | Measure |
|---|---|
| Device data | Drift + **SQLCipher** (`sqlcipher_flutter_libs`); 256-bit key generated on first launch, stored in Keychain (`flutter_secure_storage`, `first_unlock_this_device`) |
| Secrets | Only the Supabase anon key and Google client IDs ship in the app (public by design). No service-role key in the app. |
| Cloud access | RLS on every table; writes only through `security definer` RPCs that check membership |
| Transport | HTTPS/WSS only; ATS default |
| Google token | Kept by `google_sign_in` (Keychain); never sent to Supabase |
| Privacy | App-switcher blur, Face ID lock, no analytics SDK in v1, crash reports scrubbed of amounts/notes |
| Account deletion | Settings → Delete account → Edge Function `delete_account` (service role) removes membership + user; household deleted if last member. Required by App Store 5.1.1(v) |
| Backups | Supabase daily backups (paid tier) or a weekly `pg_dump` GitHub Action on free tier; plus CSV export in-app |

Privacy manifest (`PrivacyInfo.xcprivacy`): declare UserDefaults/file-timestamp API reasons; data types: email (account), financial info (linked to user, not used for tracking).

---

## 13. Testing strategy

| Level | Tools | What |
|---|---|---|
| Unit | `test`, `clock` | `computeMonthSummary`, `computeSettleUp`, INR formatter/parser, CSV parser, Sheets row diffing, UUIDv5 recurring ids. Target 95%+ on `domain/` |
| Bloc/Cubit | `bloc_test`, `mocktail` | Every state transition, `droppable` Save, debounced search |
| Database | Drift `NativeDatabase.memory()` | DAOs, migrations (`drift_dev schema` + `SchemaVerifier`), outbox atomicity |
| Sync | Fake Supabase gateway | Push batching, LWW rules, pending-outbox-wins, cursor paging, two simulated devices converging |
| Backend | Supabase CLI local + **pgTAP** | RLS: non-member can't read; join with expired/used code fails; `push_changes` rejects other households |
| Widget/golden | `flutter_test`, `alchemist` | Key screens in light/dark, large text sizes |
| Integration | `patrol` | Onboarding → add → edit → delete; Face ID mocked; offline then online |
| Manual | TestFlight on both phones | Real two-phone sync, Sheet sync against a copy of the real Sheet |

---

## 14. CI/CD

```yaml
# .github/workflows/ci.yml (excerpt)
jobs:
  test:
    runs-on: macos-15
    steps:
      - uses: actions/checkout@v4
      - uses: kuhnroyal/flutter-fvm-config-action/setup@v3   # reads .fvmrc
      - run: flutter pub get
      - run: dart run build_runner build --delete-conflicting-outputs
      - run: dart format --set-exit-if-changed .
      - run: flutter analyze
      - run: flutter test --coverage
  db:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: supabase/setup-cli@v1
      - run: supabase start && supabase test db
```

- **Flavors:** `dev` / `prod` via `--dart-define-from-file=env/<flavor>.json` and Xcode schemes.
- **Release:** Fastlane `match` + `pilot` → TestFlight on tag `v*`, or Xcode Cloud. Version from `pubspec.yaml`.
- **DB migrations:** `supabase db push` from CI on merge to `main`, with `supabase db diff` reviewed in the PR.

---

## 15. Observability

- **Crashes:** Sentry (`sentry_flutter`) or Firebase Crashlytics. Use a `beforeSend` scrubber that drops notes and amounts.
- **Sync health:** local ring-buffer log (last 200 sync events) viewable in Settings → About → Diagnostics, exportable as text. Enough for a 2-user app; no server-side logging stack.
- **Supabase:** dashboard logs + `pg_stat_statements`; alert if the project is paused (§18).

---

## 16. Packages

Versions: create the project with Flutter 3.50.1, add packages with `flutter pub add`, and commit `pubspec.lock`. Upgrade monthly with `flutter pub outdated`.

| Purpose | Package |
|---|---|
| UI kit | `cupertino_ui` |
| State | `flutter_bloc`, `bloc_concurrency`, `equatable` (or freezed equality) |
| Routing | `go_router` |
| DI | `get_it`, `injectable`, `injectable_generator` (dev) |
| Models | `freezed`, `freezed_annotation`, `json_serializable`, `json_annotation`, `build_runner` (dev) |
| Local DB | `drift`, `drift_flutter`, `sqlcipher_flutter_libs`, `drift_dev` (dev) |
| Backend | `supabase_flutter` |
| Auth | `google_sign_in`, `sign_in_with_apple` |
| Sheets | `googleapis`, `extension_google_sign_in_as_googleapis_auth` |
| Files | `csv`, `file_picker`, `share_plus`, `path_provider` |
| Security | `local_auth`, `flutter_secure_storage` |
| Notifications | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| Widget | `home_widget` |
| Background | `workmanager` |
| Charts | `fl_chart` |
| Icons | `heroicons` or `flutter_svg` + Heroicons SVGs |
| Utils | `intl`, `uuid`, `clock`, `collection`, `connectivity_plus` |
| Crash reporting | `sentry_flutter` |
| Lints | `very_good_analysis` (dev) |
| Tests | `bloc_test`, `mocktail`, `alchemist`, `patrol` (dev) |

---

## 17. Delivery plan (solo, ~12–15 h/week)

| Milestone | Scope | Est. | Exit criteria |
|---|---|---|---|
| **M0 Setup** | FVM, flavors, CI, lints, DI, router shell, tokens → `KColors`, `KGlass`, glass tab bar | 1 wk | App launches on device with 4 empty tabs |
| **M1 Local core** | Drift schema, categories seed, add sheet, Home, Activity, edit/delete, toasts/alerts | 3 wk | You both use it locally on one phone for real spends (TestFlight) |
| **M2 Money features** | Budgets, Insights, Recurring, Settle up | 2 wk | Numbers match the Google Sheet for Dec 2026 |
| **M3 Cloud** | Supabase schema + RLS + pgTAP, Google/Apple sign-in, household + invite, sync engine, Realtime | 3 wk | Two phones converge after offline edits on both |
| **M4 Sheets & CSV** | CSV import/export, Sheets two-way sync | 2 wk | Round-trip with a copy of the real Sheet, no duplicates |
| **M5 Platform** | Face ID lock, reminder, WidgetKit widget, deep link | 1 wk | Widget + reminder working on both phones |
| **M6 Polish** | Accessibility pass, dark mode, goldens, empty/error states, privacy manifest | 1 wk | TestFlight build both of you use daily |
| **Total** | | **~13 wk** | Target: early March 2027 |

Ship M1 early: even local-only, it replaces day-to-day Sheet entry while cloud work continues. CSV export from M1 keeps the Sheet updated by hand until M4.

---

## 18. Feasibility & risks

### 18.1 Cost
| Item | Cost |
|---|---|
| Supabase | Free tier (500 MB DB is ~1,000× what you need) |
| Google Cloud (Sheets API, OAuth) | Free |
| Apple Developer Program | US$99/year (required for TestFlight, widget App Groups, Sign in with Apple) |
| Sentry | Free developer tier |
| **Monthly** | **₹0** + Apple yearly fee |

### 18.2 Risks
| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Sync bug duplicates or loses entries | Medium | High | Client UUIDs, deterministic recurring ids, outbox in same txn, two-device simulation tests, soft deletes + 90-day undo window |
| Supabase free project paused after a period of inactivity | Medium | Medium | App works offline regardless; daily use keeps it active; a GitHub Action pinging a health RPC weekly; check current free-tier terms |
| Google "sensitive scope" verification if published | High (if public) | Medium | Personal use: OAuth app in Testing mode with 2 test users. Public: switch to `drive.file` scope + Google Picker (non-sensitive) or budget for verification |
| Sheet edited by hand breaks mapping | Medium | Low | Header validation before write; abort with clear banner; never write when unsure |
| Liquid Glass looks flat in Flutter | High | Low | `KGlass` approximation; native tab bar via platform view later (§10.10) |
| iOS background sync is unreliable | High | Low | Foreground sync on open + Realtime covers 99% of use; background is best-effort only |
| `cupertino_ui` APIs move fast after decoupling | Medium | Low | Own `K*` widgets wrap it; pin the version |

### 18.3 ROI
For the two of you: replaces a laptop-only habit with a 3-tap phone flow; the Sheet stays as the archive. As a portfolio/product: offline-first sync, RLS, Sheets integration and iOS 27 glass in Flutter 3.50 is a strong, current showcase. If it ever becomes a product, the schema already supports many households; the main additions would be subscriptions and Sheets scope verification.

---

## 19. Later (not v1)
- UPI/SMS parsing for auto-capture (Android only; iOS has no SMS access).
- Receipt photo per entry (Supabase Storage, RLS by household).
- Yearly view and "Year in money" summary (Dec 2027).
- Shared savings goals (wedding anniversary trip, emergency fund).
- Android release with Material You via `material_ui`.
- AI auto-categorisation from the "What was it?" text (on-device first).

## 20. Open decisions
1. App name ("Kharcha" is a working name).
2. Personal use only, or App Store release? This decides Apple Sign-In and Google scope verification.
3. Sentry vs Crashlytics vs your own Crash Context platform for crash reporting.
4. Should the partner's phone also be able to run Sheets sync if the owner's phone is lost? (v1: transfer ownership in Settings.)
