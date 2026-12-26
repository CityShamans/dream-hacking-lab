-- Dream Hacking Lab: private single-owner data model.
-- Run this once in Supabase Dashboard -> SQL Editor -> New query.
-- After creating/inviting your user in Authentication -> Users,
-- replace the email in the final INSERT and run that final INSERT.

create table if not exists public.dream_app_access (
  user_id uuid primary key references auth.users(id) on delete cascade,
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.dream_app_access enable row level security;
revoke all on table public.dream_app_access from anon, authenticated;
grant select on table public.dream_app_access to authenticated;

drop policy if exists "Approved user can read own access flag" on public.dream_app_access;
create policy "Approved user can read own access flag"
on public.dream_app_access
for select
to authenticated
using ((select auth.uid()) = user_id);

create table if not exists public.dream_journal (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{"dreams":[],"checks":{},"experiment":null,"notes":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.dream_journal enable row level security;
revoke all on table public.dream_journal from anon, authenticated;
grant select, insert, update on table public.dream_journal to authenticated;

drop policy if exists "Approved owner can read own dream journal" on public.dream_journal;
create policy "Approved owner can read own dream journal"
on public.dream_journal
for select
to authenticated
using (
  (select auth.uid()) = user_id
  and exists (
    select 1
    from public.dream_app_access a
    where a.user_id = (select auth.uid())
      and a.enabled = true
  )
);

drop policy if exists "Approved owner can create own dream journal" on public.dream_journal;
create policy "Approved owner can create own dream journal"
on public.dream_journal
for insert
to authenticated
with check (
  (select auth.uid()) = user_id
  and exists (
    select 1
    from public.dream_app_access a
    where a.user_id = (select auth.uid())
      and a.enabled = true
  )
);

drop policy if exists "Approved owner can update own dream journal" on public.dream_journal;
create policy "Approved owner can update own dream journal"
on public.dream_journal
for update
to authenticated
using (
  (select auth.uid()) = user_id
  and exists (
    select 1
    from public.dream_app_access a
    where a.user_id = (select auth.uid())
      and a.enabled = true
  )
)
with check (
  (select auth.uid()) = user_id
  and exists (
    select 1
    from public.dream_app_access a
    where a.user_id = (select auth.uid())
      and a.enabled = true
  )
);

-- Add only your own confirmed Supabase Auth user to the allowlist.
-- Replace the placeholder email before running this statement.
insert into public.dream_app_access (user_id, enabled)
select id, true
from auth.users
where lower(email) = lower('REPLACE_WITH_YOUR_EMAIL')
on conflict (user_id) do update set enabled = excluded.enabled;

-- Security check: both tables should report rowsecurity = true.
select tablename, rowsecurity
from pg_tables
where schemaname = 'public'
  and tablename in ('dream_app_access', 'dream_journal')
order by tablename;
