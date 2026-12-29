-- Lägg till pausstatus för Besiktningssystemets egna inspektioner.
-- Berör inte Styrelseportalens tabeller eller statusfält.
alter table public.besiktning_app_inspektioner
  drop constraint if exists besiktning_app_inspektioner_status_check;

alter table public.besiktning_app_inspektioner
  add constraint besiktning_app_inspektioner_status_check
  check (status in ('Planerad','Pågår','Pausad','Avslutad'));
