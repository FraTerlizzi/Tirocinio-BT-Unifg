-- 06 · Nuove sedi di tirocinio: Trani (H4), Canosa (H5) e altre strutture di Bisceglie (H6)
-- Da eseguire una volta nel SQL Editor di Supabase, dopo 02_tirocini_svolti.sql.
-- Lo storico dei tirocini accetta ora anche questi codici ospedale.

alter table public.tirocini_svolti drop constraint if exists tirocini_svolti_ospedale_check;
alter table public.tirocini_svolti add constraint tirocini_svolti_ospedale_check
  check (ospedale in ('H1','H2','H3','H4','H5','H6'));
-- H1 Barletta, H2 Andria, H3 Bisceglie, H4 Trani, H5 Canosa, H6 altre strutture di Bisceglie; vuoto = non indicato
