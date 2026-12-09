-- ASLI: optional shared database for GitHub Pages.
-- Paste this whole file into Supabase > SQL Editor > New query, then press Run.

create extension if not exists pgcrypto;

-- One row per scan, from every phone.
create table if not exists public.scans (
  id   uuid primary key default gen_random_uuid(),
  pack text not null check (char_length(pack) between 1 and 40),
  t    timestamptz not null default now(),
  city text check (char_length(city) <= 40),
  dev  text check (char_length(dev) <= 24),
  res  text check (res in ('ok', 'warn', 'bad'))
);
create index if not exists scans_pack_idx on public.scans (pack);

-- Reports about suspect packs.
create table if not exists public.reports (
  id      text primary key check (char_length(id) <= 20),
  pack    text check (char_length(pack) <= 40),
  why     text check (char_length(why) <= 80),
  store   text check (char_length(store) <= 120),
  city    text check (char_length(city) <= 60),
  date    text check (char_length(date) <= 10),
  price   text check (char_length(price) <= 12),
  notes   text check (char_length(notes) <= 1000),
  contact text check (char_length(contact) <= 120),
  photo   text check (char_length(photo) <= 200000),
  t       timestamptz not null default now(),
  status  text not null default 'New' check (status in ('New', 'Reviewing', 'Closed'))
);

-- Row-level security: the public site may add scans and reports and read scans.
-- It can never read reports (they contain contact details), edit or delete anything.
alter table public.scans   enable row level security;
alter table public.reports enable row level security;

drop policy if exists "public reads scans"   on public.scans;
drop policy if exists "public adds scans"    on public.scans;
drop policy if exists "public files reports" on public.reports;

create policy "public reads scans"   on public.scans   for select to anon using (true);
create policy "public adds scans"    on public.scans   for insert to anon with check (true);
create policy "public files reports" on public.reports for insert to anon with check (status = 'New');

grant select, insert on public.scans   to anon;
grant insert         on public.reports to anon;
