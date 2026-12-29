-- Komplettering för Besiktningssystemet.
-- Ändrar endast resurser vars namn börjar med besiktning.
-- Inga tabeller, policies eller buckets för Styrelseportalen berörs.

-- RLS-policyer ersätter inte SQL GRANT. Ge inloggade användare
-- tabellbehörighet till enbart Besiktningssystemets fyra tabeller.
grant select, insert, update, delete on table
  public.besiktning_app_inspektioner,
  public.besiktning_app_rum,
  public.besiktning_app_punkter,
  public.besiktning_app_bilder
to authenticated;

-- Koppla varje bild även till den dokumenterade ytan.
alter table public.besiktning_app_bilder
  add column if not exists surface_name text;

-- Storage-behörighet begränsas till den separata privata bucket som
-- redan skapats för Besiktningssystemet.
grant select, insert, update, delete on table storage.objects to authenticated;

drop policy if exists "besiktning_app_storage_authenticated_read" on storage.objects;
create policy "besiktning_app_storage_authenticated_read"
on storage.objects for select to authenticated
using (bucket_id = 'besiktning-app-bilder' and auth.uid() is not null);

drop policy if exists "besiktning_app_storage_authenticated_insert" on storage.objects;
create policy "besiktning_app_storage_authenticated_insert"
on storage.objects for insert to authenticated
with check (bucket_id = 'besiktning-app-bilder' and auth.uid() is not null);

drop policy if exists "besiktning_app_storage_authenticated_update" on storage.objects;
create policy "besiktning_app_storage_authenticated_update"
on storage.objects for update to authenticated
using (bucket_id = 'besiktning-app-bilder' and auth.uid() is not null)
with check (bucket_id = 'besiktning-app-bilder' and auth.uid() is not null);

drop policy if exists "besiktning_app_storage_authenticated_delete" on storage.objects;
create policy "besiktning_app_storage_authenticated_delete"
on storage.objects for delete to authenticated
using (bucket_id = 'besiktning-app-bilder' and auth.uid() is not null);
