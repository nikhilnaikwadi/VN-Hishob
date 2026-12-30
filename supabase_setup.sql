-- VN Hishob: run once in Supabase > SQL Editor. Safe to run again.
-- One row per login. Each login can read and change only its own row.

create table if not exists public.hishob (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  rev     bigint not null default 1,
  data    jsonb  not null,
  updated_at timestamptz not null default now()
);

alter table public.hishob enable row level security;

revoke all on public.hishob from anon, authenticated;
grant select, insert, update on public.hishob to authenticated;

drop policy if exists "read own"   on public.hishob;
drop policy if exists "add own"    on public.hishob;
drop policy if exists "change own" on public.hishob;

create policy "read own" on public.hishob
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "add own" on public.hishob
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "change own" on public.hishob
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
