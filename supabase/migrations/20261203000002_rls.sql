-- Kharcha M3: RLS on every table; writes only through RPCs (except sheet_links, per spec 5.3).

create function is_member(h uuid) returns boolean
language sql stable security definer set search_path = public, pg_temp as $$
  select exists (select 1 from household_members where household_id = h and user_id = auth.uid())
$$;
revoke execute on function is_member(uuid) from public, anon;
grant execute on function is_member(uuid) to authenticated;

alter table households enable row level security;
alter table household_members enable row level security;
alter table household_invites enable row level security;
alter table failed_join_attempts enable row level security;
alter table categories enable row level security;
alter table recurring_rules enable row level security;
alter table entries enable row level security;
alter table sheet_links enable row level security;

create policy hh_read on households for select to authenticated using (is_member(id));
create policy hm_read on household_members for select to authenticated using (is_member(household_id));
create policy cat_read on categories for select to authenticated using (is_member(household_id));
create policy rec_read on recurring_rules for select to authenticated using (is_member(household_id));
create policy ent_read on entries for select to authenticated using (is_member(household_id));
create policy sl_all on sheet_links for all to authenticated
  using (is_member(household_id))
  with check (is_member(household_id) and exists (
    select 1 from household_members m
     where m.household_id = sheet_links.household_id and m.user_id = sheet_links.owner_user_id));
-- household_invites, failed_join_attempts: no policies, no grants. RPCs only.
-- household_members: no update policy (G9.5 item 7); display name changes via set_display_name().

-- Belt and braces: Supabase default privileges grant everything to anon and authenticated.
revoke all on all tables in schema public from anon, authenticated;
grant select on households, household_members, categories, recurring_rules, entries to authenticated;
grant select, insert, update, delete on sheet_links to authenticated;
