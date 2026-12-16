-- Gestionale di Tirocinio · Ore di tirocinio già svolte prima del periodo in corso (dal registro ore)
-- Da incollare in Supabase › SQL Editor › New query › Run, DOPO 01_accesso.sql. Si può rieseguire senza danni.
-- Le ore pregresse si sommano alle ore timbrate nel portale e formano il monte ore dello studente.
-- Chi le legge: lo studente le sue, il coordinatore e il visualizzatore tutte (regole già presenti su "iscritti").

-- 1) Ore pregresse di ogni studente (vuoto = non indicate)
alter table public.iscritti add column if not exists ore_pregresse numeric(6,1);
alter table public.iscritti drop constraint if exists iscritti_ore_pregresse_check;
alter table public.iscritti add constraint iscritti_ore_pregresse_check
  check (ore_pregresse is null or ore_pregresse between 0 and 3000);

-- 2) Salvataggio dal portale (Monte ore › Carica le ore già svolte). Tutto o niente: se una mail non esiste non cambia nulla.
--    dati = [{"email": "...@unifg.it", "ore": 528}, {"email": "...", "ore": null}, ...]
create or replace function public.salva_ore_pregresse(dati jsonb) returns integer
language plpgsql security invoker set search_path = public as $$
declare n integer; mancanti text;
begin
  if not public.e_coordinatore() then
    raise exception 'Solo il coordinatore può modificare le ore';
  end if;
  select string_agg(lower(x ->> 'email'), ', ') into mancanti
    from jsonb_array_elements(dati) x
   where not exists (select 1 from public.iscritti i where i.email = lower(x ->> 'email'));
  if mancanti is not null then
    raise exception 'Mail non presenti tra gli iscritti: %', mancanti;
  end if;
  update public.iscritti i set ore_pregresse = nullif(x ->> 'ore', '')::numeric
    from jsonb_array_elements(dati) x
   where i.email = lower(x ->> 'email');
  get diagnostics n = row_count;
  return n;
end $$;
revoke all on function public.salva_ore_pregresse(jsonb) from public, anon;
grant execute on function public.salva_ore_pregresse(jsonb) to authenticated;
