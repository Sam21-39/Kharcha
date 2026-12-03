-- Kharcha M3: RPCs. Source: spec 5.4 with GUIDELINES 9.5 items 1-5, 7.
-- Error messages are the client contract:
--   already_in_household, no_household, household_full, too_many_attempts,
--   bad_table, bad_rows, bad_clock, forbidden, invalid_category, invalid_name,
--   code_generation_failed.
-- join_household returns a jsonb status instead of raising for bad codes (see below).

create function create_household(p_id uuid, p_name text, p_display_name text)
returns void language plpgsql security definer set search_path = public, pg_temp as $$
declare v_name text := btrim(coalesce(p_display_name, ''));
begin
  if exists (select 1 from household_members where user_id = auth.uid()) then
    raise exception 'already_in_household';
  end if;
  if char_length(v_name) not between 1 and 40 then raise exception 'invalid_name'; end if;
  insert into households(id, name, created_by) values (p_id, p_name, auth.uid());
  insert into household_members(household_id, user_id, display_name, payer_slot, role)
  values (p_id, auth.uid(), v_name, 'A', 'owner');
end $$;

-- Returns a fresh single-use code valid 24 h. Replaces the caller's earlier unused codes.
create function create_invite() returns text
language plpgsql security definer set search_path = public, pg_temp as $$
declare
  h uuid;
  alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';   -- 31 chars
  suffix text;
  b int;
  tries int := 0;
begin
  select household_id into h from household_members where user_id = auth.uid();
  if h is null then raise exception 'no_household'; end if;
  perform 1 from households where id = h for update;   -- serialises with join_household
  if (select count(*) from household_members where household_id = h) >= 2 then
    raise exception 'household_full';
  end if;

  -- Own unused codes, plus codes expired over 7 days ago (kept a week so join_household can say
  -- code_expired). Never another household's live code.
  delete from household_invites
   where (created_by = auth.uid() and used_at is null) or expires_at < now() - interval '7 days';

  loop
    suffix := '';
    while length(suffix) < 4 loop
      b := get_byte(extensions.gen_random_bytes(1), 0);
      if b < 248 then                                  -- 248 = 31 * 8, rejects modulo bias
        suffix := suffix || substr(alphabet, (b % 31) + 1, 1);
      end if;
    end loop;
    begin
      insert into household_invites(code, household_id, created_by)
      values ('KH-' || suffix, h, auth.uid());
      return 'KH-' || suffix;
    exception when unique_violation then
      tries := tries + 1;
      if tries >= 10 then raise exception 'code_generation_failed'; end if;
    end;
  end loop;
end $$;

-- Returns {status:'joined', household_id} or {status:'invalid_code'|'code_used'|'code_expired'}.
-- A bad code must not raise: the failed_join_attempts insert would roll back with the error.
-- Raises (not counted): already_in_household, invalid_name, too_many_attempts, household_full.
-- Lock order is households row, then invite row (same as create_invite): no deadlock.
create function join_household(p_code text, p_display_name text) returns jsonb
language plpgsql security definer set search_path = public, pg_temp as $$
declare
  inv household_invites;
  hid uuid;
  c text := upper(btrim(coalesce(p_code, '')));
  v_name text := btrim(coalesce(p_display_name, ''));
  st text;
begin
  if exists (select 1 from household_members where user_id = auth.uid()) then
    raise exception 'already_in_household';
  end if;
  if char_length(v_name) not between 1 and 40 then raise exception 'invalid_name'; end if;

  delete from failed_join_attempts where attempted_at < now() - interval '1 day';
  if (select count(*) from failed_join_attempts
       where user_id = auth.uid() and attempted_at > now() - interval '1 hour') >= 5
     or (select count(*) from failed_join_attempts
          where attempted_at > now() - interval '1 hour') > 50 then   -- global cap vs many accounts
    raise exception 'too_many_attempts';
  end if;

  select household_id into hid from household_invites where code = c;
  if hid is not null then
    perform 1 from households where id = hid for update;
  end if;
  select * into inv from household_invites where code = c for update;
  st := case when not found then 'invalid_code'
             when inv.used_at is not null then 'code_used'
             when inv.expires_at <= now() then 'code_expired' end;
  if st is not null then
    insert into failed_join_attempts(user_id) values (auth.uid());
    return jsonb_build_object('status', st);
  end if;

  if (select count(*) from household_members where household_id = inv.household_id) >= 2 then
    raise exception 'household_full';
  end if;

  insert into household_members(household_id, user_id, display_name, payer_slot)
  values (inv.household_id, auth.uid(), v_name, 'B');
  update household_invites set used_by = auth.uid(), used_at = now() where code = inv.code;
  delete from failed_join_attempts where user_id = auth.uid();
  return jsonb_build_object('status', 'joined', 'household_id', inv.household_id);
end $$;

create function set_display_name(p_name text) returns void
language plpgsql security definer set search_path = public, pg_temp as $$
begin
  if char_length(btrim(coalesce(p_name, ''))) not between 1 and 40 then
    raise exception 'invalid_name';
  end if;
  update household_members set display_name = btrim(p_name) where user_id = auth.uid();
  if not found then raise exception 'no_household'; end if;
end $$;

-- Batched upsert, last-write-wins on client_modified_at.
-- Each row must be a JSON object carrying every column except server_updated_at (nulls explicit),
-- else bad_rows. client_modified_at more than 1 day in the future raises bad_clock.
-- Any foreign row aborts the whole batch. Returns {applied, skipped, server_time};
-- skipped = stale or duplicate rows that lost LWW or tried to move another household's id.
create function push_changes(p_table text, p_rows jsonb) returns jsonb
language plpgsql security definer set search_path = public, pg_temp as $$
declare
  r jsonb;
  hh uuid;
  applied int := 0;
  skipped int := 0;
  n int;
  ins_cols text;
  set_cols text;
  req text[];
begin
  if p_table not in ('categories', 'recurring_rules', 'entries') then
    raise exception 'bad_table';
  end if;
  if jsonb_typeof(p_rows) is distinct from 'array' then
    raise exception 'bad_rows';
  end if;

  select string_agg(quote_ident(column_name), ', ' order by ordinal_position),
         string_agg(format('%1$I = excluded.%1$I', column_name), ', ' order by ordinal_position)
           filter (where column_name <> 'household_id')
    into ins_cols, set_cols
    from information_schema.columns
   where table_schema = 'public' and table_name = p_table
     and column_name not in ('id', 'server_updated_at');
  -- id and household_id are never updated; server_updated_at is set by the trigger.
  ins_cols := 'id, ' || ins_cols;
  select array_agg(column_name::text) into req
    from information_schema.columns
   where table_schema = 'public' and table_name = p_table and column_name <> 'server_updated_at';

  for r in select * from jsonb_array_elements(p_rows) loop
    if jsonb_typeof(r) is distinct from 'object' or not (r ?& req) then
      raise exception 'bad_rows';
    end if;
    hh := (r->>'household_id')::uuid;
    if hh is null or not is_member(hh) then raise exception 'forbidden'; end if;

    if (r->>'client_modified_at')::timestamptz > clock_timestamp() + interval '1 day' then
      raise exception 'bad_clock';
    end if;

    if p_table = 'entries' and r->>'category_id' is not null and not exists (
      select 1 from categories
       where id = (r->>'category_id')::uuid and household_id = hh
    ) then
      raise exception 'invalid_category';
    end if;

    execute format($f$
      insert into %1$I (%2$s)
      select %2$s from jsonb_populate_record(null::%1$I, $1)
      on conflict (id) do update set %3$s
      where %1$I.client_modified_at < excluded.client_modified_at
        and %1$I.household_id = excluded.household_id
    $f$, p_table, ins_cols, set_cols)
    using r || jsonb_build_object('modified_by', auth.uid());

    get diagnostics n = row_count;
    applied := applied + n;
    skipped := skipped + (1 - n);
  end loop;

  return jsonb_build_object('applied', applied, 'skipped', skipped, 'server_time', clock_timestamp());
end $$;

revoke execute on function create_household(uuid, text, text) from public, anon;
revoke execute on function create_invite() from public, anon;
revoke execute on function join_household(text, text) from public, anon;
revoke execute on function set_display_name(text) from public, anon;
revoke execute on function push_changes(text, jsonb) from public, anon;
grant execute on function create_household(uuid, text, text) to authenticated;
grant execute on function create_invite() to authenticated;
grant execute on function join_household(text, text) to authenticated;
grant execute on function set_display_name(text) to authenticated;
grant execute on function push_changes(text, jsonb) to authenticated;
