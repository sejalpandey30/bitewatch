-- Run this once in Supabase: SQL Editor -> New query -> Run
create extension if not exists pgcrypto;

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  client_id uuid unique not null,              -- makes offline retries safe (no duplicates)
  created_at timestamptz not null default now(),
  occurred_at timestamptz not null,
  animal text not null check (animal in ('snake','scorpion','bee','spider','centipede','marine','unknown')),
  species text,
  verified_species text,
  lat double precision, lng double precision,
  district text, state text,
  age_group text, sex text, body_part text,
  severity text not null check (severity in ('mild','severe','fatal')),
  photo_path text,
  status text not null default 'pending' check (status in ('pending','verified','invalid'))
);
create index if not exists reports_time_idx on public.reports (occurred_at desc);

alter table public.reports enable row level security;
create policy "anyone can report" on public.reports for insert to anon, authenticated
  with check (status = 'pending' and verified_species is null);
create policy "public map read" on public.reports for select to anon, authenticated
  using (status <> 'invalid');
create policy "admin read all" on public.reports for select to authenticated using (true);
create policy "admin update" on public.reports for update to authenticated using (true) with check (true);

-- Private bucket for photos: anyone can upload, only logged-in admins can view
insert into storage.buckets (id, name, public) values ('bite-photos', 'bite-photos', false)
  on conflict (id) do nothing;
create policy "anyone can upload photos" on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'bite-photos');
create policy "admins view photos" on storage.objects for select to authenticated
  using (bucket_id = 'bite-photos');
