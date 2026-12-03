-- RLS per table and role: member, non-member (authenticated), anonymous.
begin;
select plan(31);

-- u1,u2 = household H1 (A,B); u3 = household H2; u4 = signed in, no household.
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
  ('c1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Groceries', 'Groc', 'shopping-cart', 'essential', now()),
  ('c2000000-0000-0000-0000-000000000002', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Rent', 'Rent', 'home', 'essential', now());
insert into recurring_rules (id, household_id, template, day_of_month, starts_on, client_modified_at) values
  ('d1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '{}', 5, '2026-12-01', now()),
  ('d2000000-0000-0000-0000-000000000002', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '{}', 5, '2026-12-01', now());
insert into entries (id, household_id, kind, amount_paise, occurred_on, category_id, payer, client_modified_at) values
  ('e1000000-0000-0000-0000-000000000001', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'expense', 145000, '2026-12-01', 'c1000000-0000-0000-0000-000000000001', 'A', now()),
  ('e2000000-0000-0000-0000-000000000002', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'expense', 99000, '2026-12-01', 'c2000000-0000-0000-0000-000000000002', 'A', now());
insert into sheet_links (household_id, owner_user_id, spreadsheet_id, column_map) values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', 'sheet-h1', '{}'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '33333333-3333-3333-3333-333333333333', 'sheet-h2', '{}');
insert into household_invites (code, household_id, created_by) values
  ('KH-TEST', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111');
insert into failed_join_attempts (user_id) values ('44444444-4444-4444-4444-444444444444');

-- ===== member (u1): sees only H1 =====
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
set local role authenticated;

select is((select count(*) from households), 1::bigint, 'member sees own household only');
select is((select count(*) from household_members), 2::bigint, 'member sees both members of own household only');
select is((select count(*) from categories), 1::bigint, 'member sees own categories only');
select is((select count(*) from recurring_rules), 1::bigint, 'member sees own recurring rules only');
select is((select count(*) from entries), 1::bigint, 'member sees own entries only');
select is((select count(*) from sheet_links), 1::bigint, 'member sees own sheet link only');

select throws_ok('select * from household_invites', '42501', null, 'member cannot read invites');
select throws_ok('select * from failed_join_attempts', '42501', null, 'member cannot read join attempts');

select throws_ok($$insert into entries (id, household_id, kind, amount_paise, occurred_on, payer, client_modified_at)
  values (gen_random_uuid(), 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'income', 1, '2026-12-01', 'A', now())$$,
  '42501', null, 'member cannot insert entries directly');
select throws_ok($$update entries set amount_paise = 1$$, '42501', null, 'member cannot update entries directly');
select throws_ok($$delete from entries$$, '42501', null, 'member cannot delete entries directly');
select throws_ok($$insert into categories (id, household_id, name, short_name, icon, grp, client_modified_at)
  values (gen_random_uuid(), 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'x', 'x', 'x', 'essential', now())$$,
  '42501', null, 'member cannot insert categories directly');
select throws_ok($$insert into recurring_rules (id, household_id, template, day_of_month, starts_on, client_modified_at)
  values (gen_random_uuid(), 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '{}', 1, '2026-12-01', now())$$,
  '42501', null, 'member cannot insert recurring rules directly');
select throws_ok($$update households set name = 'x'$$, '42501', null, 'member cannot update households');
select throws_ok($$update household_members set display_name = 'x'$$, '42501', null, 'member cannot update members (use set_display_name)');

with u as (update sheet_links set spreadsheet_id = 'sheet-h1b'
            where household_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa' returning 1)
select is(count(*), 1::bigint, 'member can update own sheet link') from u;
with u as (update sheet_links set spreadsheet_id = 'hacked'
            where household_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb' returning 1)
select is(count(*), 0::bigint, 'member cannot update another household sheet link') from u;
select throws_ok($$update sheet_links set owner_user_id = '33333333-3333-3333-3333-333333333333'
  where household_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'$$,
  '42501', null, 'sheet link owner must be a member of that household');
select throws_ok($$insert into sheet_links (household_id, owner_user_id, spreadsheet_id, column_map)
  values ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '11111111-1111-1111-1111-111111111111', 'x', '{}')$$,
  '42501', null, 'member cannot insert a sheet link for another household');

-- ===== non-member (u4): authenticated, no household =====
select set_config('request.jwt.claims', '{"sub":"44444444-4444-4444-4444-444444444444","role":"authenticated"}', true);

select is((select count(*) from households), 0::bigint, 'non-member sees no households');
select is((select count(*) from household_members), 0::bigint, 'non-member sees no members');
select is((select count(*) from categories), 0::bigint, 'non-member sees no categories');
select is((select count(*) from recurring_rules), 0::bigint, 'non-member sees no recurring rules');
select is((select count(*) from entries), 0::bigint, 'non-member sees no entries');
select is((select count(*) from sheet_links), 0::bigint, 'non-member sees no sheet links');

-- ===== anonymous =====
reset role;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
set local role anon;

select throws_ok('select * from households', '42501', null, 'anon cannot read households');
select throws_ok('select * from household_members', '42501', null, 'anon cannot read members');
select throws_ok('select * from categories', '42501', null, 'anon cannot read categories');
select throws_ok('select * from recurring_rules', '42501', null, 'anon cannot read recurring rules');
select throws_ok('select * from entries', '42501', null, 'anon cannot read entries');
select throws_ok('select * from sheet_links', '42501', null, 'anon cannot read sheet links');

reset role;
select * from finish();
rollback;
