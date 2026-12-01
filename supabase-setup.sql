-- Study Cards database setup for Supabase.
-- Run this once in Supabase: SQL Editor -> New query -> paste -> Run.
-- It is safe to run again if you need to.

-- 1. Tables -----------------------------------------------------------

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Student',
  created_at timestamptz not null default now()
);

create table if not exists public.folders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.sets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  folder_id uuid references public.folders(id) on delete set null,
  title text not null,
  description text not null default '',
  reference text not null default '',
  is_public boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.cards (
  id uuid primary key default gen_random_uuid(),
  set_id uuid not null references public.sets(id) on delete cascade,
  front text not null,
  back text not null,
  position integer not null default 0,
  created_at timestamptz not null default now()
);

-- Each person's own progress on a card (so public sets stay clean for everyone)
create table if not exists public.progress (
  user_id uuid not null references public.profiles(id) on delete cascade,
  card_id uuid not null references public.cards(id) on delete cascade,
  known boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, card_id)
);

create index if not exists sets_user_idx on public.sets(user_id);
create index if not exists sets_public_idx on public.sets(is_public);
create index if not exists cards_set_idx on public.cards(set_id);
create index if not exists folders_user_idx on public.folders(user_id);

-- 2. Create a profile automatically when someone signs up --------------

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data->>'display_name'), ''), split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- The trigger still works; this just stops the function being called directly from the web API
revoke execute on function public.handle_new_user() from public, anon, authenticated;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 3. Row Level Security: who can see and change what -------------------

alter table public.profiles enable row level security;
alter table public.folders  enable row level security;
alter table public.sets     enable row level security;
alter table public.cards    enable row level security;
alter table public.progress enable row level security;

-- profiles: any logged-in user can read names (to show who made a public set); you edit only your own
drop policy if exists "profiles read" on public.profiles;
create policy "profiles read" on public.profiles
  for select to authenticated using (true);

drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles
  for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- folders: private to the owner
drop policy if exists "folders own" on public.folders;
create policy "folders own" on public.folders
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- sets: owner can do everything; everyone logged in can read PUBLIC sets
drop policy if exists "sets read" on public.sets;
create policy "sets read" on public.sets
  for select to authenticated
  using (is_public or user_id = (select auth.uid()));

drop policy if exists "sets insert own" on public.sets;
create policy "sets insert own" on public.sets
  for insert to authenticated with check (user_id = (select auth.uid()));

drop policy if exists "sets update own" on public.sets;
create policy "sets update own" on public.sets
  for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "sets delete own" on public.sets;
create policy "sets delete own" on public.sets
  for delete to authenticated using (user_id = (select auth.uid()));

-- cards: follow their set (readable if the set is public or yours; editable only by the set's owner)
drop policy if exists "cards read" on public.cards;
create policy "cards read" on public.cards
  for select to authenticated
  using (exists (
    select 1 from public.sets s
    where s.id = cards.set_id and (s.is_public or s.user_id = (select auth.uid()))
  ));

drop policy if exists "cards insert own" on public.cards;
create policy "cards insert own" on public.cards
  for insert to authenticated
  with check (exists (
    select 1 from public.sets s
    where s.id = cards.set_id and s.user_id = (select auth.uid())
  ));

drop policy if exists "cards update own" on public.cards;
create policy "cards update own" on public.cards
  for update to authenticated
  using (exists (
    select 1 from public.sets s
    where s.id = cards.set_id and s.user_id = (select auth.uid())
  ))
  with check (exists (
    select 1 from public.sets s
    where s.id = cards.set_id and s.user_id = (select auth.uid())
  ));

drop policy if exists "cards delete own" on public.cards;
create policy "cards delete own" on public.cards
  for delete to authenticated
  using (exists (
    select 1 from public.sets s
    where s.id = cards.set_id and s.user_id = (select auth.uid())
  ));

-- progress: private to each person
drop policy if exists "progress own" on public.progress;
create policy "progress own" on public.progress
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
