-- Lägenhetstyp och automatiskt genererad rumslista för Besiktningssystemet.
-- Ändrar endast besiktning_app_inspektioner.
alter table public.besiktning_app_inspektioner
  add column if not exists apartment_type smallint
    check (apartment_type is null or apartment_type between 1 and 5),
  add column if not exists room_names jsonb not null default '[]'::jsonb;

-- Säkerställ att rumslistan alltid är en JSON-array.
alter table public.besiktning_app_inspektioner
  drop constraint if exists besiktning_app_inspektioner_room_names_array_check;

alter table public.besiktning_app_inspektioner
  add constraint besiktning_app_inspektioner_room_names_array_check
  check (jsonb_typeof(room_names) = 'array');
