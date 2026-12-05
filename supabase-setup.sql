-- Christmas Tree v17.6 shared gallery setup
-- 1) Create one owner user in Supabase Auth > Users.
-- 2) Replace every YOUR_ADMIN_USER_UUID below with that user's UUID.
-- 3) Run this whole script in Supabase SQL Editor.
-- This creates a PUBLIC photo bucket: anyone can view/download photos.
-- Only the configured owner account can upload or delete photos.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'christmas-photos',
  'christmas-photos',
  true,
  5242880,
  array['image/jpeg','image/png','image/webp']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

create table if not exists public.christmas_photos (
  slot smallint primary key check (slot between 1 and 8),
  object_path text not null unique,
  caption text not null default 'A KEEPSAKE',
  updated_at timestamptz not null default now()
);

alter table public.christmas_photos enable row level security;

grant select on public.christmas_photos to anon, authenticated;
grant insert, update, delete on public.christmas_photos to authenticated;

drop policy if exists "Anyone can view Christmas gallery" on public.christmas_photos;
create policy "Anyone can view Christmas gallery"
on public.christmas_photos
for select
to anon, authenticated
using (true);

drop policy if exists "Owner can add Christmas gallery rows" on public.christmas_photos;
create policy "Owner can add Christmas gallery rows"
on public.christmas_photos
for insert
to authenticated
with check ((select auth.uid()) = 'YOUR_ADMIN_USER_UUID'::uuid);

drop policy if exists "Owner can update Christmas gallery rows" on public.christmas_photos;
create policy "Owner can update Christmas gallery rows"
on public.christmas_photos
for update
to authenticated
using ((select auth.uid()) = 'YOUR_ADMIN_USER_UUID'::uuid)
with check ((select auth.uid()) = 'YOUR_ADMIN_USER_UUID'::uuid);

drop policy if exists "Owner can delete Christmas gallery rows" on public.christmas_photos;
create policy "Owner can delete Christmas gallery rows"
on public.christmas_photos
for delete
to authenticated
using ((select auth.uid()) = 'YOUR_ADMIN_USER_UUID'::uuid);

-- Public bucket URLs can be downloaded without a SELECT policy.
-- Keep object listing restricted to the signed-in owner.
drop policy if exists "Owner can inspect Christmas photo objects" on storage.objects;
create policy "Owner can inspect Christmas photo objects"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'christmas-photos'
  and (select auth.uid()) = 'YOUR_ADMIN_USER_UUID'::uuid
);

drop policy if exists "Owner can upload Christmas photo objects" on storage.objects;
create policy "Owner can upload Christmas photo objects"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'christmas-photos'
  and (select auth.uid()) = 'YOUR_ADMIN_USER_UUID'::uuid
);

drop policy if exists "Owner can delete Christmas photo objects" on storage.objects;
create policy "Owner can delete Christmas photo objects"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'christmas-photos'
  and (select auth.uid()) = 'YOUR_ADMIN_USER_UUID'::uuid
);
