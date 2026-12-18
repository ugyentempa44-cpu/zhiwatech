create extension if not exists pgcrypto;
create table if not exists public.profiles(id uuid primary key references auth.users(id) on delete cascade,full_name text,role text not null default 'user' check(role in('user','admin')),is_active boolean not null default true,created_at timestamptz default now());
create table if not exists public.listings(id uuid primary key default gen_random_uuid(),title text not null,description text,listing_type text not null check(listing_type in('land','building','vehicle')),price numeric(16,2) default 0,dzongkhag text,gewog text,village text,phone text,latitude numeric,longitude numeric,map_url text,status text default 'active' check(status in('active','draft','sold')),details jsonb default '{}',created_by uuid references public.profiles(id),created_at timestamptz default now(),updated_at timestamptz default now());
create table if not exists public.listing_media(id uuid primary key default gen_random_uuid(),listing_id uuid references public.listings(id) on delete cascade,media_type text check(media_type in('image','video')),storage_path text not null,public_url text not null,original_name text,sort_order int default 0,created_at timestamptz default now());
create table if not exists public.content_items(id uuid primary key default gen_random_uuid(),kind text check(kind in('announcement','career','about')),topic text not null,summary text,content text not null,location text,deadline date,published boolean default false,created_at timestamptz default now());
create table if not exists public.content_media(id uuid primary key default gen_random_uuid(),content_id uuid references public.content_items(id) on delete cascade,media_type text check(media_type in('image','video')),storage_path text,public_url text,original_name text,sort_order int default 0);
create table if not exists public.team_members(id uuid primary key default gen_random_uuid(),name text not null,position text,details text,photo_url text,storage_path text,sort_order int default 0,active boolean default true);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('site-media','site-media',true,52428800,array['image/jpeg','image/png','image/webp','video/mp4','video/webm','video/quicktime']) on conflict(id) do update set public=true,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;
alter table public.listings enable row level security;alter table public.listing_media enable row level security;alter table public.content_items enable row level security;alter table public.content_media enable row level security;alter table public.team_members enable row level security;
drop policy if exists "public listings" on public.listings;create policy "public listings" on public.listings for select to anon,authenticated using(status in('active','sold'));drop policy if exists "public listing media" on public.listing_media;create policy "public listing media" on public.listing_media for select to anon,authenticated using(true);drop policy if exists "public content" on public.content_items;create policy "public content" on public.content_items for select to anon,authenticated using(published=true);drop policy if exists "public content media" on public.content_media;create policy "public content media" on public.content_media for select to anon,authenticated using(true);drop policy if exists "public team" on public.team_members;create policy "public team" on public.team_members for select to anon,authenticated using(active=true);drop policy if exists "public site media" on storage.objects;create policy "public site media" on storage.objects for select to public using(bucket_id='site-media');
grant usage on schema public to anon,authenticated,service_role;grant select on public.listings,public.listing_media,public.content_items,public.content_media,public.team_members to anon,authenticated;grant select,insert,update,delete on public.profiles,public.listings,public.listing_media,public.content_items,public.content_media,public.team_members to service_role;grant select,insert,update,delete on storage.objects to service_role;
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$begin insert into public.profiles(id,full_name) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',new.email)) on conflict do nothing;return new;end;$$;drop trigger if exists on_auth_user_created on auth.users;create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

-- HOMEPAGE VIDEO / IMAGE SLIDES
create table if not exists public.hero_slides (
  id uuid primary key default gen_random_uuid(),
  title text,
  caption text,
  media_type text not null check(media_type in('image','video')),
  storage_path text not null,
  public_url text not null,
  sort_order integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.hero_slides enable row level security;
drop policy if exists "public hero slides read" on public.hero_slides;
create policy "public hero slides read" on public.hero_slides for select to anon,authenticated using(active=true);
grant select on public.hero_slides to anon,authenticated;
grant select,insert,update,delete on public.hero_slides to service_role;
create index if not exists hero_slides_order_idx on public.hero_slides(active,sort_order,created_at);
