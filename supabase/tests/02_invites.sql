-- Invites and household RPCs: expiry, single use, full household, already a member,
-- attempt cap, distinct error messages, display name, code format.
begin;
select plan(47);

-- Reads protected tables as the table owner while the session role is `authenticated`.
create function t_peek(q text) returns text
language plpgsql security definer set search_path = public as $$
declare r text; begin execute q into r; return r; end $$;
grant execute on function t_peek(text) to authenticated;

-- users 01..0b
insert into auth.users (id, email)
select format('00000000-0000-0000-0000-%s', lpad(to_hex(g), 12, '0'))::uuid, 'u' || g || '@test.local'
  from generate_series(1, 11) g;

-- H1: u1 alone.  Hf: u3 (A) + u4 (B), full.  H5: u7 alone.  H9: u9 alone.
insert into households (id, created_by) values
  ('a1000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001'),
  ('af000000-0000-0000-0000-00000000000f', '00000000-0000-0000-0000-000000000003'),
  ('a5000000-0000-0000-0000-000000000005', '00000000-0000-0000-0000-000000000007'),
  ('a9000000-0000-0000-0000-000000000009', '00000000-0000-0000-0000-000000000009');
insert into household_members (household_id, user_id, display_name, payer_slot, role) values
  ('a1000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', 'One', 'A', 'owner'),
  ('af000000-0000-0000-0000-00000000000f', '00000000-0000-0000-0000-000000000003', 'Three', 'A', 'owner'),
  ('af000000-0000-0000-0000-00000000000f', '00000000-0000-0000-0000-000000000004', 'Four', 'B', 'member'),
  ('a5000000-0000-0000-0000-000000000005', '00000000-0000-0000-0000-000000000007', 'Seven', 'A', 'owner'),
  ('a9000000-0000-0000-0000-000000000009', '00000000-0000-0000-0000-000000000009', 'Nine', 'A', 'owner');
insert into household_invites (code, household_id, created_by, expires_at) values
  ('KH-TEST', 'a1000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', now() + interval '1 hour'),
  ('KH-EXPD', 'a1000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', now() - interval '1 minute'),
  ('KH-FAST', 'af000000-0000-0000-0000-00000000000f', '00000000-0000-0000-0000-000000000003', now() + interval '1 hour'),
  ('KH-CASE', 'a5000000-0000-0000-0000-000000000005', '00000000-0000-0000-0000-000000000007', now() + interval '1 hour'),
  ('KH-GRND', 'a9000000-0000-0000-0000-000000000009', '00000000-0000-0000-0000-000000000009', now() + interval '1 hour');

set local role authenticated;

-- ===== join: happy path and single use =====
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000002","role":"authenticated"}', true);
select is(join_household('KH-TEST', 'Two'), jsonb_build_object('status', 'joined', 'household_id', 'a1000000-0000-0000-0000-000000000001'::uuid), 'valid code joins and returns status and household id');
select is(t_peek($$select payer_slot from household_members where user_id = '00000000-0000-0000-0000-000000000002'$$), 'B', 'joiner gets slot B');
select is(t_peek($$select (used_by = '00000000-0000-0000-0000-000000000002' and used_at is not null)::text from household_invites where code = 'KH-TEST'$$), 'true', 'invite is marked used');

select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000006","role":"authenticated"}', true);
select is(join_household('KH-TEST', 'Six')->>'status', 'code_used', 'a used code reports code_used');
select is(t_peek($$select count(*) from failed_join_attempts where user_id = '00000000-0000-0000-0000-000000000006'$$), '1', 'used code counts as a failed attempt');
select is(join_household('KH-EXPD', 'Six')->>'status', 'code_expired', 'an expired code reports code_expired');
select is(t_peek($$select count(*) from failed_join_attempts where user_id = '00000000-0000-0000-0000-000000000006'$$), '2', 'expired code counts as a failed attempt');
select is(join_household('KH-ZZZZ', 'Six')->>'status', 'invalid_code', 'an unknown code reports invalid_code');
select is(t_peek($$select count(*) from failed_join_attempts where user_id = '00000000-0000-0000-0000-000000000006'$$), '3', 'unknown code counts as a failed attempt');

select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000008","role":"authenticated"}', true);
select is(join_household('  kh-case ', 'Eight'), jsonb_build_object('status', 'joined', 'household_id', 'a5000000-0000-0000-0000-000000000005'::uuid), 'code is trimmed and case-insensitive');

-- ===== distinct error messages =====
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000002","role":"authenticated"}', true);
select throws_ok($$select join_household('KH-GRND', 'Two')$$, 'P0001', 'already_in_household', 'member cannot join another household');

select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000006","role":"authenticated"}', true);
select throws_ok($$select join_household('KH-FAST', 'Six')$$, 'P0001', 'household_full', 'full household cannot be joined');
select is(t_peek($$select count(*) from failed_join_attempts where user_id = '00000000-0000-0000-0000-000000000006'$$), '3', 'household_full is not counted as a bad guess');
select throws_ok($$select join_household('KH-ZZZZ', '   ')$$, 'P0001', 'invalid_name', 'blank display name is refused before the code lookup');
select is(t_peek($$select count(*) from failed_join_attempts where user_id = '00000000-0000-0000-0000-000000000006'$$), '3', 'invalid_name is not counted as a bad guess');

-- ===== attempt cap: 5 failures per hour =====
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000005","role":"authenticated"}', true);
select lives_ok($$select join_household('KH-NOPE', 'Five')$$, 'bad guess 1');
select lives_ok($$select join_household('KH-NOPE', 'Five')$$, 'bad guess 2');
select lives_ok($$select join_household('KH-NOPE', 'Five')$$, 'bad guess 3');
select lives_ok($$select join_household('KH-NOPE', 'Five')$$, 'bad guess 4');
select lives_ok($$select join_household('KH-NOPE', 'Five')$$, 'bad guess 5');
select is(t_peek($$select count(*) from failed_join_attempts where user_id = '00000000-0000-0000-0000-000000000005'$$), '5', 'five failures recorded');
select throws_ok($$select join_household('KH-NOPE', 'Five')$$, 'P0001', 'too_many_attempts', 'sixth attempt is refused');
select throws_ok($$select join_household('KH-GRND', 'Five')$$, 'P0001', 'too_many_attempts', 'a valid code is refused while capped');

reset role;
update failed_join_attempts set attempted_at = now() - interval '2 hours'
 where user_id = '00000000-0000-0000-0000-000000000005';
set local role authenticated;
select is(join_household('KH-GRND', 'Five')->>'status', 'joined', 'cap lifts after an hour');
select is(t_peek($$select count(*) from failed_join_attempts where user_id = '00000000-0000-0000-0000-000000000005'$$), '0', 'success clears the failure history');

-- ===== create_household and create_invite =====
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}', true);
select lives_ok($$select create_household('ac000000-0000-0000-0000-00000000000c', 'Home', 'Ten')$$, 'create_household');
select throws_ok($$select create_household('ad000000-0000-0000-0000-00000000000d', 'Home', 'Ten')$$, 'P0001', 'already_in_household', 'second create_household is refused');

reset role;
insert into household_invites (code, household_id, created_by) values
  ('KH-ABCD', 'ac000000-0000-0000-0000-00000000000c', '00000000-0000-0000-0000-00000000000a');
insert into household_invites (code, household_id, created_by, expires_at) values
  ('KH-DXPR', 'ac000000-0000-0000-0000-00000000000c', '00000000-0000-0000-0000-000000000001', now() - interval '8 days');
set local role authenticated;

select matches(create_invite(), '^KH-[ABCDEFGHJKMNPQRSTUVWXYZ2-9]{4}$', 'code is KH- plus 4 chars from the 31-char alphabet');
select lives_ok($$select create_invite()$$, 'a second code can be requested');
select is(t_peek($$select count(*) from household_invites where code = 'KH-ABCD'$$), '0', 'earlier unused codes are deleted');
select is(t_peek($$select count(*) from household_invites where household_id = 'ac000000-0000-0000-0000-00000000000c' and used_at is null$$), '1', 'exactly one unused code remains');
select is(t_peek($$select count(*) from household_invites where code = 'KH-FAST'$$), '1', 'another household live unused code survives create_invite');
select is(t_peek($$select count(*) from household_invites where code = 'KH-DXPR'$$), '0', 'code expired over 7 days ago is purged');
select is(t_peek($$select count(*) from household_invites where code = 'KH-EXPD'$$), '1', 'recently expired code is kept');
select is(t_peek($$select (expires_at between now() + interval '23 hours' and now() + interval '25 hours')::text from household_invites where household_id = 'ac000000-0000-0000-0000-00000000000c'$$), 'true', 'code expires in 24 hours');

select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b","role":"authenticated"}', true);
select is(join_household(t_peek($$select code from household_invites where household_id = 'ac000000-0000-0000-0000-00000000000c' and used_at is null$$), 'Eleven'),
  jsonb_build_object('status', 'joined', 'household_id', 'ac000000-0000-0000-0000-00000000000c'::uuid), 'the issued code joins');

select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}', true);
select throws_ok($$select create_invite()$$, 'P0001', 'household_full', 'no invite once the household has two members');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000006","role":"authenticated"}', true);
select throws_ok($$select create_invite()$$, 'P0001', 'no_household', 'no invite without a household');
select throws_ok($$select create_household('ae000000-0000-0000-0000-00000000000e', 'Home', '  ')$$, 'P0001', 'invalid_name', 'create_household refuses a blank display name');

-- ===== set_display_name =====
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}', true);
select lives_ok($$select set_display_name('  Sumit ')$$, 'set_display_name');
select is(t_peek($$select display_name from household_members where user_id = '00000000-0000-0000-0000-00000000000a'$$), 'Sumit', 'name is trimmed and stored');
select throws_ok($$select set_display_name('   ')$$, 'P0001', 'invalid_name', 'blank name refused');
select throws_ok($$select set_display_name(repeat('x', 41))$$, 'P0001', 'invalid_name', '41 character name refused');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000006","role":"authenticated"}', true);
select throws_ok($$select set_display_name('Six')$$, 'P0001', 'no_household', 'no household, no name change');

-- ===== global failed-attempt cap: more than 50 failures in an hour across all users =====
reset role;
insert into failed_join_attempts (user_id)
select '00000000-0000-0000-0000-000000000001' from generate_series(1, 51);
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-000000000006","role":"authenticated"}', true);
select throws_ok($$select join_household('KH-ZZZZ', 'Six')$$, 'P0001', 'too_many_attempts', 'global cap refuses a user with no failures of their own');

-- ===== code format constraint =====
reset role;
select throws_ok($$insert into household_invites (code, household_id, created_by) values ('KH-0O1I', 'a1000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001')$$,
  '23514', null, 'ambiguous characters are rejected');
select throws_ok($$insert into household_invites (code, household_id, created_by) values ('KH-ABC', 'a1000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001')$$,
  '23514', null, 'wrong length is rejected');

select * from finish();
rollback;
