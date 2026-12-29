-- Tillträde, hyresgästens medverkan och manuell avisering.
-- Endast Besiktningssystemets egen tabell ändras.
alter table public.besiktning_app_inspektioner
  add column if not exists key_access_status text,
  add column if not exists tenant_attendance text,
  add column if not exists notice_status text not null default 'Ej skickad',
  add column if not exists notice_date date;

-- Huvudnyckel: tre relevanta val.
alter table public.besiktning_app_inspektioner
  drop constraint if exists besiktning_app_inspektioner_key_access_status_check;

alter table public.besiktning_app_inspektioner
  add constraint besiktning_app_inspektioner_key_access_status_check
  check (
    key_access_status is null
    or key_access_status in ('Huvudnyckel OK', 'Huvudnyckel ej OK', 'Ej aktuellt')
  );

-- Hyresgästens medverkan under pågående hyresavtal.
alter table public.besiktning_app_inspektioner
  drop constraint if exists besiktning_app_inspektioner_tenant_attendance_check;

alter table public.besiktning_app_inspektioner
  add constraint besiktning_app_inspektioner_tenant_attendance_check
  check (
    tenant_attendance is null
    or tenant_attendance in (
      'Hyresgäst deltar',
      'Hyresgäst deltar inte',
      'Hyresgäst önskar delta – ej bekräftat',
      'Hyresgäst ej tillgänglig'
    )
  );

-- Manuell avisering i nuläget. Strukturen kan senare kompletteras med e-postsändning.
alter table public.besiktning_app_inspektioner
  drop constraint if exists besiktning_app_inspektioner_notice_status_check;

alter table public.besiktning_app_inspektioner
  add constraint besiktning_app_inspektioner_notice_status_check
  check (notice_status in ('Ej skickad', 'Skickad'));
