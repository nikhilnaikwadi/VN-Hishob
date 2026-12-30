-- VN Hishob: run in Supabase > SQL Editor. Safe to run again; it never deletes entries.
-- One shared notebook. Only logins listed in hishob_members can read or change it.

create table if not exists public.hishob_members (
  user_id  uuid primary key references auth.users (id) on delete cascade,
  added_at timestamptz not null default now()
);

-- One row per day, plus one for settings and one for opening balances.
create table if not exists public.hishob_book (
  key        text primary key check (key in ('settings', 'opening') or key ~ '^day:\d{4}-\d{2}-\d{2}$'),
  data       jsonb  not null,
  rev        bigint not null,
  updated_by uuid,
  updated_at timestamptz not null default now()
);
create index if not exists hishob_book_rev on public.hishob_book (rev);
create sequence if not exists public.hishob_rev;

-- Every save gets the next number, one save at a time, so no phone can miss a change.
create or replace function public.hishob_stamp() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform pg_catalog.pg_advisory_xact_lock(737001);
  new.rev := pg_catalog.nextval('public.hishob_rev');
  new.updated_by := auth.uid();
  new.updated_at := pg_catalog.now();
  return new;
end $$;
revoke all on function public.hishob_stamp() from public, anon, authenticated;

create or replace trigger hishob_stamp before insert or update on public.hishob_book
  for each row execute function public.hishob_stamp();

alter table public.hishob_members enable row level security;
alter table public.hishob_book    enable row level security;

revoke all on public.hishob_members, public.hishob_book from anon, authenticated;
revoke all on sequence public.hishob_rev from anon, authenticated;
grant select on public.hishob_members, public.hishob_book to authenticated;
grant insert (key, data), update (data) on public.hishob_book to authenticated;

drop policy if exists "own membership" on public.hishob_members;
drop policy if exists "members read"   on public.hishob_book;
drop policy if exists "members add"    on public.hishob_book;
drop policy if exists "members change" on public.hishob_book;

create policy "own membership" on public.hishob_members
  for select to authenticated using (user_id = (select auth.uid()));
create policy "members read" on public.hishob_book
  for select to authenticated using (exists (select 1 from public.hishob_members m where m.user_id = (select auth.uid())));
create policy "members add" on public.hishob_book
  for insert to authenticated with check (exists (select 1 from public.hishob_members m where m.user_id = (select auth.uid())));
create policy "members change" on public.hishob_book
  for update to authenticated
  using (exists (select 1 from public.hishob_members m where m.user_id = (select auth.uid())))
  with check (exists (select 1 from public.hishob_members m where m.user_id = (select auth.uid())));

-- To let a login use the notebook, create the user first, then run this with their email:
-- insert into public.hishob_members (user_id)
--   select id from auth.users where email = 'name@example.com' on conflict do nothing;
