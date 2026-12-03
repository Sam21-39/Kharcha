-- Grants, RLS coverage, SECURITY DEFINER hygiene, indexes, Realtime publication.
begin;
select plan(31);

-- ===== RPC execute grants: authenticated only =====
select ok(not has_function_privilege('anon', 'public.create_household(uuid, text, text)', 'execute'), 'anon cannot execute create_household');
select ok(not has_function_privilege('anon', 'public.create_invite()', 'execute'), 'anon cannot execute create_invite');
select ok(not has_function_privilege('anon', 'public.join_household(text, text)', 'execute'), 'anon cannot execute join_household');
select ok(not has_function_privilege('anon', 'public.set_display_name(text)', 'execute'), 'anon cannot execute set_display_name');
select ok(not has_function_privilege('anon', 'public.push_changes(text, jsonb)', 'execute'), 'anon cannot execute push_changes');
select ok(not has_function_privilege('anon', 'public.is_member(uuid)', 'execute'), 'anon cannot execute is_member');
select ok(has_function_privilege('authenticated', 'public.create_household(uuid, text, text)', 'execute'), 'authenticated can execute create_household');
select ok(has_function_privilege('authenticated', 'public.create_invite()', 'execute'), 'authenticated can execute create_invite');
select ok(has_function_privilege('authenticated', 'public.join_household(text, text)', 'execute'), 'authenticated can execute join_household');
select ok(has_function_privilege('authenticated', 'public.set_display_name(text)', 'execute'), 'authenticated can execute set_display_name');
select ok(has_function_privilege('authenticated', 'public.push_changes(text, jsonb)', 'execute'), 'authenticated can execute push_changes');
select ok(has_function_privilege('authenticated', 'public.is_member(uuid)', 'execute'), 'authenticated can execute is_member');
select ok(not has_function_privilege('anon', 'public.touch_server_updated_at()', 'execute')
      and not has_function_privilege('authenticated', 'public.touch_server_updated_at()', 'execute'),
  'trigger function is not executable by API roles');

-- anon really is refused at call time
select set_config('request.jwt.claims', '{"role":"anon"}', true);
set local role anon;
select throws_ok($$select push_changes('entries', '[]'::jsonb)$$, '42501', null, 'anon call to push_changes is denied');
select throws_ok($$select join_household('KH-TEST', 'x')$$, '42501', null, 'anon call to join_household is denied');
reset role;

-- ===== SECURITY DEFINER hygiene =====
select is((select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and p.prosecdef
              and not exists (select 1 from unnest(coalesce(p.proconfig, '{}')) c where c like 'search_path=public%pg_temp')),
  0::bigint, 'every SECURITY DEFINER function in public sets search_path = public, pg_temp');

-- ===== RLS and table privileges =====
select is((select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity),
  0::bigint, 'RLS is enabled on every public table');
select is((select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relkind = 'r'
              and has_table_privilege('anon', c.oid, 'select,insert,update,delete,truncate,references,trigger')),
  0::bigint, 'anon has no table privileges');
select is((select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and c.relkind = 'r' and c.relname <> 'sheet_links'
              and has_table_privilege('authenticated', c.oid, 'insert,update,delete,truncate')),
  0::bigint, 'authenticated cannot write any table directly except sheet_links');
select ok(not has_table_privilege('authenticated', 'public.household_invites', 'select,insert,update,delete'), 'authenticated has no access to household_invites');
select ok(not has_table_privilege('authenticated', 'public.failed_join_attempts', 'select,insert,update,delete'), 'authenticated has no access to failed_join_attempts');
select policies_are('public', 'household_members', array['hm_read'], 'household_members has a read policy only (no update policy)');
select policies_are('public', 'entries', array['ent_read'], 'entries has a read policy only');
select policies_are('public', 'household_invites', array[]::name[], 'household_invites has no policies');
select policies_are('public', 'failed_join_attempts', array[]::name[], 'failed_join_attempts has no policies');

-- ===== pull cursor indexes =====
select has_index('public', 'entries', 'entries_sync', array['household_id', 'server_updated_at', 'id'], 'entries pull index');
select has_index('public', 'categories', 'categories_sync', array['household_id', 'server_updated_at', 'id'], 'categories pull index');
select has_index('public', 'recurring_rules', 'recurring_rules_sync', array['household_id', 'server_updated_at', 'id'], 'recurring_rules pull index');

-- ===== extension and Realtime =====
select has_extension('extensions', 'pgcrypto', 'pgcrypto lives in the extensions schema');
select is((select count(*) from pg_publication_tables
            where pubname = 'supabase_realtime' and schemaname = 'public'
              and tablename in ('categories', 'recurring_rules', 'entries')),
  3::bigint, 'the three synced tables are in the supabase_realtime publication');
select is((select count(*) from pg_publication_tables
            where pubname = 'supabase_realtime' and schemaname = 'public'
              and tablename in ('household_invites', 'failed_join_attempts', 'household_members')),
  0::bigint, 'private tables are not published');

select * from finish();
rollback;
