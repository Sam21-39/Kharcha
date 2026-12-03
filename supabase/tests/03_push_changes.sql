-- push_changes: cross-household rejection, last-write-wins, applied vs skipped counts.
begin;
select plan(38);

create function t_peek(q text) returns text
language plpgsql security definer set search_path = public as $$
declare r text; begin execute q into r; return r; end $$;
create function t_counts(j jsonb) returns text language sql immutable as $$
  select (j->>'applied') || '/' || (j->>'skipped') $$;
create function t_cat(p_id uuid, p_hh uuid, p_name text, p_ts timestamptz) returns jsonb
language sql immutable as $$
  select jsonb_build_object('id', p_id, 'household_id', p_hh, 'name', p_name, 'short_name', p_name,
    'icon', 'tag', 'grp', 'essential', 'monthly_budget_paise', 0, 'sort_order', 0, 'archived', false,
    'client_modified_at', p_ts, 'modified_by', null, 'deleted_at', null) $$;
create function t_entry(p_id uuid, p_hh uuid, p_cat uuid, p_amount bigint, p_ts timestamptz) returns jsonb
language sql immutable as $$
  select jsonb_build_object('id', p_id, 'household_id', p_hh, 'kind', 'expense', 'amount_paise', p_amount,
    'occurred_on', '2026-12-01', 'category_id', p_cat, 'income_source', null, 'payer', 'A', 'payee', null,
    'split', 'both', 'payment_mode', 'UPI', 'note', null, 'recurring_rule_id', null, 'source', 'app',
    'sheet_row_key', null, 'client_modified_at', p_ts, 'modified_by', null, 'deleted_at', null) $$;
create function t_rule(p_id uuid, p_hh uuid, p_day int, p_ts timestamptz) returns jsonb
language sql immutable as $$
  select jsonb_build_object('id', p_id, 'household_id', p_hh, 'template', '{}'::jsonb, 'day_of_month', p_day,
    'starts_on', '2026-12-01', 'ends_on', null, 'skipped_months', '[]'::jsonb, 'paused', false,
    'client_modified_at', p_ts, 'modified_by', null, 'deleted_at', null) $$;
grant execute on function t_peek(text), t_counts(jsonb), t_cat(uuid, uuid, text, timestamptz),
  t_entry(uuid, uuid, uuid, bigint, timestamptz), t_rule(uuid, uuid, int, timestamptz) to authenticated;

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'u1@test.local'),
  ('22222222-2222-2222-2222-222222222222', 'u2@test.local'),
  ('33333333-3333-3333-3333-333333333333', 'u3@test.local'),
  ('44444444-4444-4444-4444-444444444444', 'u4@test.local');
insert into households (id, created_by) values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '33333333-3333-3333-3333-333333333333');
insert into household_members (household_id, user_id, display_name, payer_slot, role) values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', 'One', 'A', 'owner'),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '22222222-2222-2222-2222-222222222222', 'Two', 'B', 'member'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '33333333-3333-3333-3333-333333333333', 'Three', 'A', 'owner');
insert into categories (id, household_id, name, short_name, icon, grp, client_modified_at) values
  ('c2000000-0000-0000-0000-000000000002', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Rent', 'Rent', 'home', 'essential', '2026-12-01 10:00+00');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

-- ===== categories: counts and LWW =====
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'v1', '2026-12-01 10:00+00')))),
  '1/0', 'new row is applied');
select is(t_peek($$select modified_by::text from categories where id = 'c1000000-0000-0000-0000-000000000001'$$),
  '11111111-1111-1111-1111-111111111111', 'modified_by is the caller, not the payload');
select set_config('t.ts', t_peek($$select server_updated_at::text from categories where id = 'c1000000-0000-0000-0000-000000000001'$$), true);
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'new', '2026-12-01 10:05+00')))),
  '1/0', 'newer edit is applied');
select is(t_peek($$select name from categories where id = 'c1000000-0000-0000-0000-000000000001'$$), 'new', 'newer edit won');
select ok(t_peek($$select server_updated_at::text from categories where id = 'c1000000-0000-0000-0000-000000000001'$$)::timestamptz
          > current_setting('t.ts')::timestamptz, 'server_updated_at moves forward on update');
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'old', '2026-12-01 10:01+00')))),
  '0/1', 'stale edit is skipped, not applied');
select is(t_peek($$select name from categories where id = 'c1000000-0000-0000-0000-000000000001'$$), 'new', 'stale edit lost');
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'same', '2026-12-01 10:05+00')))),
  '0/1', 'equal timestamp is skipped (replay is a no-op)');
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'stale', '2026-12-01 09:00+00'),
  t_cat('c1000000-0000-0000-0000-0000000000a2', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'fresh', '2026-12-01 10:00+00')))),
  '1/1', 'mixed batch: one applied, one skipped');

-- ===== cross-household =====
select throws_ok($$select push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-0000000000b1', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'x', '2026-12-01 10:00+00')))$$,
  'P0001', 'forbidden', 'cannot push a row into another household');
select is(t_peek($$select count(*) from categories where id = 'c1000000-0000-0000-0000-0000000000b1'$$), '0', 'foreign row was not written');
select throws_ok($$select push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-0000000000a3', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'ok', '2026-12-01 10:00+00'),
  t_cat('c1000000-0000-0000-0000-0000000000b2', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'x', '2026-12-01 10:00+00')))$$,
  'P0001', 'forbidden', 'one foreign row rejects the whole batch');
select is(t_peek($$select count(*) from categories where id = 'c1000000-0000-0000-0000-0000000000a3'$$), '0', 'valid row in a rejected batch was rolled back');
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c2000000-0000-0000-0000-000000000002', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'hijack', '2026-12-02 00:00+00')))),
  '0/1', 'reusing another household row id does nothing');
select is(t_peek($$select name || '/' || household_id::text from categories where id = 'c2000000-0000-0000-0000-000000000002'$$),
  'Rent/bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'other household row untouched');

-- ===== partner, soft delete, server clock =====
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'by two', '2026-12-01 10:10+00')))),
  '1/0', 'partner can edit the shared row');
select is(t_peek($$select modified_by::text from categories where id = 'c1000000-0000-0000-0000-000000000001'$$),
  '22222222-2222-2222-2222-222222222222', 'modified_by follows the last writer');
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'by two', '2026-12-01 10:20+00')
    || '{"deleted_at":"2026-12-01T10:20:00Z"}'))),
  '1/0', 'soft delete is an ordinary newer edit');
select is(t_peek($$select (deleted_at is not null)::text from categories where id = 'c1000000-0000-0000-0000-000000000001'$$), 'true', 'deleted_at stored');
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-0000000000a4', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'clock', '2026-12-01 10:00+00')
    || '{"server_updated_at":"2000-01-01T00:00:00Z"}'))),
  '1/0', 'row carrying a server_updated_at is accepted');
select is(t_peek($$select (server_updated_at > '2020-01-01')::text from categories where id = 'c1000000-0000-0000-0000-0000000000a4'$$), 'true', 'server_updated_at is set by the server, not the client');

-- ===== entries =====
select is(t_counts(push_changes('entries', jsonb_build_array(
  t_entry('e1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'c1000000-0000-0000-0000-0000000000a2', 145000, '2026-12-01 10:00+00')))),
  '1/0', 'entry with own-household category is applied');
select throws_ok($$select push_changes('entries', jsonb_build_array(
  t_entry('e1000000-0000-0000-0000-000000000002', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'c2000000-0000-0000-0000-000000000002', 100, '2026-12-01 10:00+00')))$$,
  'P0001', 'invalid_category', 'entry cannot point at another household category');
select is(t_counts(push_changes('entries', jsonb_build_array(
  t_entry('e1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'c1000000-0000-0000-0000-0000000000a2', 1, '2026-12-01 09:00+00')))),
  '0/1', 'stale entry edit is skipped');
select is(t_counts(push_changes('entries', jsonb_build_array(
  t_entry('e1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'c1000000-0000-0000-0000-0000000000a2', 5000, '2026-12-01 11:00+00')))),
  '1/0', 'newer entry edit is applied');
select is(t_peek($$select amount_paise::text from entries where id = 'e1000000-0000-0000-0000-000000000001'$$), '5000', 'entry amount updated');

-- ===== recurring_rules =====
select is(t_counts(push_changes('recurring_rules', jsonb_build_array(
  t_rule('d1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 5, '2026-12-01 10:00+00')))),
  '1/0', 'rule is applied');
select is(t_counts(push_changes('recurring_rules', jsonb_build_array(
  t_rule('d1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 9, '2026-12-01 09:00+00')))),
  '0/1', 'stale rule edit is skipped');

-- ===== input checks =====
select throws_ok($$select push_changes('households', '[]'::jsonb)$$, 'P0001', 'bad_table', 'only the three synced tables are accepted');
select throws_ok($$select push_changes('entries', '{}'::jsonb)$$, 'P0001', 'bad_rows', 'rows must be a JSON array');
select throws_ok($$select push_changes('entries', '[1]'::jsonb)$$, 'P0001', 'bad_rows', 'each row must be a JSON object');
select throws_ok($$select push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-0000000000d1', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'x', now() + interval '2 days')))$$,
  'P0001', 'bad_clock', 'client_modified_at more than a day ahead is refused');
select is(t_counts(push_changes('entries', '[]'::jsonb)), '0/0', 'empty batch is a no-op');
select ok(push_changes('entries', '[]'::jsonb) ? 'server_time', 'result carries server_time');

select set_config('request.jwt.claims', '{"sub":"44444444-4444-4444-4444-444444444444","role":"authenticated"}', true);
select throws_ok($$select push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-0000000000c1', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'x', '2026-12-01 10:00+00')))$$,
  'P0001', 'forbidden', 'non-member cannot push');
select throws_ok($$select push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-0000000000c2', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'x', '2026-12-01 10:00+00') - 'household_id'))$$,
  'P0001', 'bad_rows', 'row without household_id is refused');

-- ===== household_id is immutable on an existing row =====
-- u1 is made a member of H2 too (unique(user_id) dropped inside this rolled-back transaction),
-- so the household_id guard in the upsert is the only thing left to stop the move.
reset role;
alter table household_members drop constraint household_members_user_id_key;
insert into household_members (household_id, user_id, display_name, payer_slot, role)
values ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '11111111-1111-1111-1111-111111111111', 'One', 'B', 'member');
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select is(t_counts(push_changes('categories', jsonb_build_array(
  t_cat('c1000000-0000-0000-0000-000000000001', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'moved', '2026-12-02 12:00+00')))),
  '0/1', 'a member of both households cannot move a row between them');
select is(t_peek($$select household_id::text from categories where id = 'c1000000-0000-0000-0000-000000000001'$$),
  'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'household_id unchanged');

reset role;
select * from finish();
rollback;
