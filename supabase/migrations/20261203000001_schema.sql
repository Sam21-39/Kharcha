-- Kharcha M3: tables, indexes, server timestamp trigger.
-- Source: spec 5.2 with the changes in GUIDELINES 9.5 (items 1, 3).
-- Table order is categories -> recurring_rules -> entries everywhere the client touches them.

create extension if not exists pgcrypto with schema extensions;

-- ===== Households and membership =====
create table households (
  id uuid primary key,
  name text not null default 'Our home',
  currency text not null default 'INR',
  month_start_day smallint not null default 1 check (month_start_day between 1 and 28),
  created_by uuid references auth.users(id) on delete set null,   -- audit only; account deletion keeps the household
  created_at timestamptz not null default now()
);

create table household_members (
  household_id uuid references households(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  display_name text not null check (char_length(btrim(display_name)) between 1 and 40),
  payer_slot text not null check (payer_slot in ('A','B')),   -- A = solid badge, B = outlined
  role text not null default 'member' check (role in ('owner','member')),
  joined_at timestamptz not null default now(),
  primary key (household_id, user_id),
  unique (household_id, payer_slot),
  unique (user_id)                                            -- one household per user in v1
);

-- code: 'KH-' + 4 chars from ABCDEFGHJKMNPQRSTUVWXYZ23456789 (no 0, O, 1, I, L)
create table household_invites (
  code text primary key check (code ~ '^KH-[ABCDEFGHJKMNPQRSTUVWXYZ2-9]{4}$'),
  household_id uuid not null references households(id) on delete cascade,
  created_by uuid references auth.users(id) on delete set null,
  expires_at timestamptz not null default now() + interval '24 hours',
  used_by uuid references auth.users(id) on delete set null,
  used_at timestamptz
);

-- Join failures. Rows are written by join_household, which returns (not raises)
-- on a bad code so the insert is not rolled back.
create table failed_join_attempts (
  user_id uuid not null references auth.users(id) on delete cascade,
  attempted_at timestamptz not null default now()
);
create index failed_join_attempts_user on failed_join_attempts (user_id, attempted_at);

-- ===== Synced tables =====
create table categories (
  id uuid primary key,
  household_id uuid not null references households(id) on delete cascade,
  name text not null,
  short_name text not null,
  icon text not null,
  grp text not null check (grp in ('essential','lifestyle','savings')),
  monthly_budget_paise bigint not null default 0 check (monthly_budget_paise >= 0),
  sort_order int not null default 0,
  archived boolean not null default false,
  client_modified_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  modified_by uuid,
  deleted_at timestamptz
);

create table recurring_rules (
  id uuid primary key,
  household_id uuid not null references households(id) on delete cascade,
  template jsonb not null check (jsonb_typeof(template) = 'object'),
  day_of_month smallint not null check (day_of_month between 1 and 28),
  starts_on date not null,
  ends_on date,
  skipped_months date[] not null default '{}',   -- JSON on the wire: array of 'YYYY-MM-01' strings
  paused boolean not null default false,
  client_modified_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  modified_by uuid,
  deleted_at timestamptz
);

create table entries (
  id uuid primary key,
  household_id uuid not null references households(id) on delete cascade,
  kind text not null check (kind in ('expense','income','transfer')),
  amount_paise bigint not null check (amount_paise > 0),
  occurred_on date not null,
  category_id uuid references categories(id),
  income_source text,
  payer text not null check (payer in ('A','B','J')),
  payee text check (payee in ('A','B')),
  split text not null default 'both' check (split in ('both','self')),
  payment_mode text,
  note text check (char_length(note) <= 200),
  recurring_rule_id uuid,
  source text not null default 'app' check (source in ('app','recurring','csv','sheet')),
  sheet_row_key text,
  client_modified_at timestamptz not null,
  server_updated_at timestamptz not null default now(),
  modified_by uuid,
  deleted_at timestamptz
);
create index entries_household_month on entries (household_id, occurred_on) where deleted_at is null;

-- Pull cursor: order by (server_updated_at, id) with a 10 s overlap (GUIDELINES 10, C17).
create index categories_sync on categories (household_id, server_updated_at, id);
create index recurring_rules_sync on recurring_rules (household_id, server_updated_at, id);
create index entries_sync on entries (household_id, server_updated_at, id);

create table sheet_links (
  household_id uuid primary key references households(id) on delete cascade,
  owner_user_id uuid references auth.users(id) on delete set null,
  spreadsheet_id text not null,
  expenses_tab text not null default 'Expenses',
  income_tab text not null default 'Income',
  column_map jsonb not null check (jsonb_typeof(column_map) = 'object'),
  last_synced_at timestamptz,
  server_updated_at timestamptz not null default now()
);

-- ===== Server-maintained timestamps =====
create function touch_server_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin new.server_updated_at := clock_timestamp(); return new; end $$;

create trigger t_categories before insert or update on categories
  for each row execute function touch_server_updated_at();
create trigger t_recurring before insert or update on recurring_rules
  for each row execute function touch_server_updated_at();
create trigger t_entries before insert or update on entries
  for each row execute function touch_server_updated_at();

create trigger t_sheet_links before insert or update on sheet_links
  for each row execute function touch_server_updated_at();

revoke execute on function touch_server_updated_at() from public, anon, authenticated;
