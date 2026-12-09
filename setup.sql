-- Run this once in Supabase: SQL Editor > New query > paste > Run

create table if not exists public.progress_posts (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  week_number int not null,
  title text not null,
  author text,
  status text not null default 'On track',
  did text,
  found text,
  wrong text,
  next text,
  photo_url text
);

alter table public.progress_posts enable row level security;

-- Everyone can read the progress page
create policy "Anyone can read posts" on public.progress_posts
  for select using (true);

-- Only logged-in admins can add, change or delete
create policy "Admins can insert posts" on public.progress_posts
  for insert to authenticated with check (true);
create policy "Admins can update posts" on public.progress_posts
  for update to authenticated using (true) with check (true);
create policy "Admins can delete posts" on public.progress_posts
  for delete to authenticated using (true);

-- Photo storage (public bucket, admin-only uploads)
insert into storage.buckets (id, name, public)
values ('progress-photos', 'progress-photos', true)
on conflict (id) do nothing;

create policy "Anyone can view photos" on storage.objects
  for select using (bucket_id = 'progress-photos');
create policy "Admins can upload photos" on storage.objects
  for insert to authenticated with check (bucket_id = 'progress-photos');
create policy "Admins can delete photos" on storage.objects
  for delete to authenticated using (bucket_id = 'progress-photos');