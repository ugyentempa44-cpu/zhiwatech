-- ZhiwaTech complete database. Run this entire file in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles(id uuid primary key references auth.users(id) on delete cascade,full_name text,role text not null default 'user' check(role in('user','admin')),is_active boolean not null default true,created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table if not exists public.dzongkhags(id uuid primary key default gen_random_uuid(),external_id text unique,name text unique not null,name_dz text,slug text unique,code text,headquarters text,description text,source_url text,latitude numeric(10,7),longitude numeric(10,7),active boolean not null default true,sort_order integer not null default 0,created_at timestamptz default now(),updated_at timestamptz default now());
create table if not exists public.gewogs(id uuid primary key default gen_random_uuid(),external_id text unique,dzongkhag_id uuid not null references public.dzongkhags(id) on delete cascade,name text not null,name_dz text,slug text,postal_codes text[] not null default '{}',description text,source_url text,latitude numeric(10,7),longitude numeric(10,7),active boolean not null default true,sort_order integer not null default 0,created_at timestamptz default now(),updated_at timestamptz default now(),unique(dzongkhag_id,name));
create table if not exists public.listings(id uuid primary key default gen_random_uuid(),title text not null,description text,listing_type text not null check(listing_type in('land','building','vehicle')),price numeric(16,2) not null default 0,dzongkhag text,gewog text,village text,phone text,latitude numeric(10,7),longitude numeric(10,7),map_url text,status text not null default 'active' check(status in('active','draft','sold')),details jsonb not null default '{}',created_by uuid references public.profiles(id) on delete set null,created_at timestamptz default now(),updated_at timestamptz default now());
create table if not exists public.listing_media(id uuid primary key default gen_random_uuid(),listing_id uuid not null references public.listings(id) on delete cascade,media_type text not null check(media_type in('image','video')),storage_path text not null,public_url text not null,original_name text,sort_order int default 0,created_at timestamptz default now());
create table if not exists public.content_items(id uuid primary key default gen_random_uuid(),kind text not null check(kind in('announcement','career','about')),topic text not null,summary text,content text not null,location text,deadline date,published boolean not null default false,created_by uuid references public.profiles(id) on delete set null,created_at timestamptz default now(),updated_at timestamptz default now());
create table if not exists public.content_media(id uuid primary key default gen_random_uuid(),content_id uuid not null references public.content_items(id) on delete cascade,media_type text not null check(media_type in('image','video')),storage_path text not null,public_url text not null,original_name text,sort_order int default 0,created_at timestamptz default now());
create table if not exists public.team_members(id uuid primary key default gen_random_uuid(),name text not null,position text,details text,photo_url text,storage_path text,sort_order int default 0,active boolean default true,created_by uuid references public.profiles(id) on delete set null,created_at timestamptz default now(),updated_at timestamptz default now());
create table if not exists public.hero_slides(id uuid primary key default gen_random_uuid(),title text,caption text,media_type text not null check(media_type in('image','video')),storage_path text not null,public_url text not null,sort_order int default 0,active boolean default true,created_at timestamptz default now(),updated_at timestamptz default now());
create table if not exists public.inquiries(id uuid primary key default gen_random_uuid(),listing_id uuid references public.listings(id) on delete set null,name text not null,email text,phone text,message text not null,status text default 'new',created_at timestamptz default now());
create table if not exists public.site_settings(id uuid primary key default gen_random_uuid(),setting_key text unique not null,setting_value jsonb not null default '{}',updated_at timestamptz default now());

create index if not exists listings_filter_idx on public.listings(status,listing_type,dzongkhag,gewog);
create index if not exists listing_media_listing_idx on public.listing_media(listing_id,sort_order);
create index if not exists content_kind_idx on public.content_items(kind,published,created_at desc);
create index if not exists content_media_content_idx on public.content_media(content_id,sort_order);
create index if not exists gewogs_dzongkhag_idx on public.gewogs(dzongkhag_id,active,name);
create index if not exists hero_slides_order_idx on public.hero_slides(active,sort_order);

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$begin insert into public.profiles(id,full_name) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',new.email)) on conflict(id) do nothing;return new;end$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();
insert into public.profiles(id,full_name) select id,coalesce(raw_user_meta_data->>'full_name',email) from auth.users on conflict(id) do nothing;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('site-media','site-media',true,52428800,array['image/jpeg','image/png','image/webp','video/mp4','video/webm','video/quicktime']) on conflict(id) do update set public=true,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;

alter table public.profiles enable row level security;alter table public.dzongkhags enable row level security;alter table public.gewogs enable row level security;alter table public.listings enable row level security;alter table public.listing_media enable row level security;alter table public.content_items enable row level security;alter table public.content_media enable row level security;alter table public.team_members enable row level security;alter table public.hero_slides enable row level security;alter table public.inquiries enable row level security;alter table public.site_settings enable row level security;

drop policy if exists "public dzongkhags read" on public.dzongkhags;create policy "public dzongkhags read" on public.dzongkhags for select to anon,authenticated using(active=true);
drop policy if exists "public gewogs read" on public.gewogs;create policy "public gewogs read" on public.gewogs for select to anon,authenticated using(active=true);
drop policy if exists "public listings read" on public.listings;create policy "public listings read" on public.listings for select to anon,authenticated using(status in('active','sold'));
drop policy if exists "public listing media read" on public.listing_media;create policy "public listing media read" on public.listing_media for select to anon,authenticated using(true);
drop policy if exists "public content read" on public.content_items;create policy "public content read" on public.content_items for select to anon,authenticated using(published=true);
drop policy if exists "public content media read" on public.content_media;create policy "public content media read" on public.content_media for select to anon,authenticated using(true);
drop policy if exists "public team read" on public.team_members;create policy "public team read" on public.team_members for select to anon,authenticated using(active=true);
drop policy if exists "public hero read" on public.hero_slides;create policy "public hero read" on public.hero_slides for select to anon,authenticated using(active=true);
drop policy if exists "public settings read" on public.site_settings;create policy "public settings read" on public.site_settings for select to anon,authenticated using(true);
drop policy if exists "public inquiry insert" on public.inquiries;create policy "public inquiry insert" on public.inquiries for insert to anon,authenticated with check(true);
drop policy if exists "public site media read" on storage.objects;create policy "public site media read" on storage.objects for select to public using(bucket_id='site-media');

grant usage on schema public to anon,authenticated,service_role;
grant select on public.dzongkhags,public.gewogs,public.listings,public.listing_media,public.content_items,public.content_media,public.team_members,public.hero_slides,public.site_settings to anon,authenticated;
grant insert on public.inquiries to anon,authenticated;
revoke all on public.profiles from anon,authenticated;
grant select,insert,update,delete on public.profiles,public.dzongkhags,public.gewogs,public.listings,public.listing_media,public.content_items,public.content_media,public.team_members,public.hero_slides,public.inquiries,public.site_settings to service_role;
grant usage,select on all sequences in schema public to service_role;
grant select,insert,update,delete on storage.objects to service_role;

insert into public.site_settings(setting_key,setting_value) values('database_version','{"version":7,"complete":true}'::jsonb) on conflict(setting_key) do update set setting_value=excluded.setting_value,updated_at=now();
