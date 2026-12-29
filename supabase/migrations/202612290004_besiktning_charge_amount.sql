-- Belopp per kontrollpunkt för hyresgästfakturering.
-- Endast Besiktningssystemets tabell ändras.
alter table public.besiktning_app_punkter
  add column if not exists charge_amount numeric(12,2) not null default 0;

-- Befintliga kontrollpunkter får 0 kr; belopp anges vid redigering vid behov.
