-- Kharcha M3: Realtime. Payloads are only a nudge; the client pulls. RLS applies to Realtime.
-- Supabase creates supabase_realtime empty; the guards keep plain Postgres usable and the
-- migration safe if the publication already covers all tables.
do $$
declare t text;
begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    create publication supabase_realtime;
  end if;
  if not (select puballtables from pg_publication where pubname = 'supabase_realtime') then
    foreach t in array array['categories', 'recurring_rules', 'entries'] loop
      if not exists (select 1 from pg_publication_tables
                      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t) then
        execute format('alter publication supabase_realtime add table public.%I', t);
      end if;
    end loop;
  end if;
end $$;

-- ponytail: no pg_cron purge of soft-deleted rows in v1 (~4,000 rows a year);
-- add the 90-day purge when the tables are large enough to matter.
