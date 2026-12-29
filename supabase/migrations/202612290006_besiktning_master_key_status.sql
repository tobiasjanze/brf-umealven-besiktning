-- Lagrar status för huvudnyckel på besiktningskortet.
-- Ändrar endast Besiktningssystemets egen tabell.
alter table public.besiktning_app_inspektioner
  add column if not exists key_access_status text;

alter table public.besiktning_app_inspektioner
  drop constraint if exists besiktning_app_inspektioner_key_access_status_check;

alter table public.besiktning_app_inspektioner
  add constraint besiktning_app_inspektioner_key_access_status_check
  check (
    key_access_status is null
    or key_access_status in ('Huvudnyckel OK', 'Huvudnyckel ej OK')
  );
