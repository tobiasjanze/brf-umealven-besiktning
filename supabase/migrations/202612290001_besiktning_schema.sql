-- Besiktningssystemet: additiva, separat namngivna resurser i befintligt BRF Umeälven-projekt.
-- Inga befintliga Styrelseportal-tabeller, policies, auth-konton eller buckets ändras.

create table if not exists public.besiktning_app_inspektioner (
 id uuid primary key default gen_random_uuid(),
 address text not null,
 apartment_number text,
 inspector text,
 inspection_date date not null,
 inspection_time time,
 status text not null default 'Planerad' check(status in ('Planerad','Pågår','Avslutad')),
 current_room text,
 current_surface text,
 created_by uuid not null default auth.uid() references auth.users(id),
 updated_by uuid default auth.uid() references auth.users(id),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.besiktning_app_rum (
 id uuid primary key default gen_random_uuid(),
 inspection_id uuid not null references public.besiktning_app_inspektioner(id) on delete cascade,
 room_name text not null,
 created_at timestamptz not null default now(),
 unique(inspection_id,room_name)
);
create table if not exists public.besiktning_app_punkter (
 id uuid primary key default gen_random_uuid(),
 inspection_id uuid not null references public.besiktning_app_inspektioner(id) on delete cascade,
 room_id uuid not null references public.besiktning_app_rum(id) on delete cascade,
 surface_name text not null,
 finding text not null default '',
 assessment text not null default 'utan_anmarkning',
 priority text not null default 'Normal',
 created_by uuid not null default auth.uid() references auth.users(id),
 updated_at timestamptz not null default now(),
 unique(room_id,surface_name)
);
create table if not exists public.besiktning_app_bilder (
 id uuid primary key default gen_random_uuid(),
 inspection_id uuid not null references public.besiktning_app_inspektioner(id) on delete cascade,
 point_id uuid references public.besiktning_app_punkter(id) on delete cascade,
 storage_path text not null unique,
 file_name text not null,
 mime_type text,
 created_by uuid not null default auth.uid() references auth.users(id),
 created_at timestamptz not null default now()
);
create index if not exists besiktning_app_inspektioner_date_idx on public.besiktning_app_inspektioner(inspection_date);
create index if not exists besiktning_app_punkter_inspection_idx on public.besiktning_app_punkter(inspection_id);
create index if not exists besiktning_app_bilder_inspection_idx on public.besiktning_app_bilder(inspection_id);
alter table public.besiktning_app_inspektioner enable row level security;
alter table public.besiktning_app_rum enable row level security;
alter table public.besiktning_app_punkter enable row level security;
alter table public.besiktning_app_bilder enable row level security;
drop policy if exists "besiktning_app_inspektioner_authenticated_all" on public.besiktning_app_inspektioner;
create policy "besiktning_app_inspektioner_authenticated_all" on public.besiktning_app_inspektioner for all to authenticated using(auth.uid() is not null) with check(auth.uid() is not null);
drop policy if exists "besiktning_app_rum_authenticated_all" on public.besiktning_app_rum;
create policy "besiktning_app_rum_authenticated_all" on public.besiktning_app_rum for all to authenticated using(auth.uid() is not null) with check(auth.uid() is not null);
drop policy if exists "besiktning_app_punkter_authenticated_all" on public.besiktning_app_punkter;
create policy "besiktning_app_punkter_authenticated_all" on public.besiktning_app_punkter for all to authenticated using(auth.uid() is not null) with check(auth.uid() is not null);
drop policy if exists "besiktning_app_bilder_authenticated_all" on public.besiktning_app_bilder;
create policy "besiktning_app_bilder_authenticated_all" on public.besiktning_app_bilder for all to authenticated using(auth.uid() is not null) with check(auth.uid() is not null);

-- Endast en ny privat bucket. Befintliga buckets lämnas orörda.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('besiktning-app-bilder','besiktning-app-bilder',false,10485760,array['image/jpeg','image/png','image/webp','image/heic'])
on conflict(id) do nothing;
drop policy if exists "besiktning_app_storage_authenticated_read" on storage.objects;
create policy "besiktning_app_storage_authenticated_read" on storage.objects for select to authenticated using(bucket_id='besiktning-app-bilder' and auth.uid() is not null);
drop policy if exists "besiktning_app_storage_authenticated_insert" on storage.objects;
create policy "besiktning_app_storage_authenticated_insert" on storage.objects for insert to authenticated with check(bucket_id='besiktning-app-bilder' and auth.uid() is not null);
drop policy if exists "besiktning_app_storage_authenticated_update" on storage.objects;
create policy "besiktning_app_storage_authenticated_update" on storage.objects for update to authenticated using(bucket_id='besiktning-app-bilder' and auth.uid() is not null) with check(bucket_id='besiktning-app-bilder' and auth.uid() is not null);
drop policy if exists "besiktning_app_storage_authenticated_delete" on storage.objects;
create policy "besiktning_app_storage_authenticated_delete" on storage.objects for delete to authenticated using(bucket_id='besiktning-app-bilder' and auth.uid() is not null);
