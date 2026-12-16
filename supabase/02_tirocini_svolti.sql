-- Gestionale di Tirocinio · Fase 2: tirocini già svolti (storico dei reparti di ogni studente)
-- Da incollare in Supabase › SQL Editor › New query › Run, DOPO 01_accesso.sql. Si può rieseguire senza danni.

-- 1) Una riga per ogni casella "Reparto N" dello studente (N da 1 a 15, in ordine di svolgimento)
create table if not exists public.tirocini_svolti (
  email     text not null references public.iscritti(email) on delete cascade on update cascade,
  n         smallint not null check (n between 1 and 15),
  reparto   text not null,
  ospedale  text check (ospedale in ('H1','H2','H3')),   -- H1 Barletta, H2 Andria, H3 Bisceglie (H4-H6: vedi 06); vuoto = non indicato
  periodo   text,   -- vuoto = tirocinio precedente; altrimenti inizio del periodo in cui è stato assegnato (es. 2026-11-24)
  aggiornato_il timestamptz not null default now(),
  primary key (email, n)
);
alter table public.tirocini_svolti enable row level security;

-- 2) Regole: lo studente legge solo i propri tirocini; il coordinatore legge e modifica tutti
drop policy if exists "studente legge i propri"   on public.tirocini_svolti;
drop policy if exists "coordinatore legge tutti"  on public.tirocini_svolti;
drop policy if exists "coordinatore inserisce"    on public.tirocini_svolti;
drop policy if exists "coordinatore modifica"     on public.tirocini_svolti;
drop policy if exists "coordinatore elimina"      on public.tirocini_svolti;
create policy "studente legge i propri" on public.tirocini_svolti for select to authenticated
  using (email = lower(auth.jwt() ->> 'email'));
create policy "coordinatore legge tutti" on public.tirocini_svolti for select to authenticated
  using (public.e_coordinatore());
create policy "coordinatore inserisce" on public.tirocini_svolti for insert to authenticated
  with check (public.e_coordinatore());
create policy "coordinatore modifica" on public.tirocini_svolti for update to authenticated
  using (public.e_coordinatore()) with check (public.e_coordinatore());
create policy "coordinatore elimina" on public.tirocini_svolti for delete to authenticated
  using (public.e_coordinatore());

-- 3) Salvataggio dal portale: sostituisce in un colpo solo lo storico degli studenti indicati.
--    Tutto o niente: se una riga è sbagliata non si cancella nulla.
--    dati = [{"email": "...@unifg.it", "hist": [["Cardiologia","H2"], ["Medicina Interna","H1","2026-11-24"], ...]}, ...]
create or replace function public.salva_storico(dati jsonb) returns void
language plpgsql security invoker set search_path = public as $$
begin
  if not public.e_coordinatore() then
    raise exception 'Solo il coordinatore può modificare i tirocini svolti';
  end if;
  delete from public.tirocini_svolti
   where email in (select lower(x ->> 'email') from jsonb_array_elements(dati) x);
  insert into public.tirocini_svolti (email, n, reparto, ospedale, periodo)
  select lower(x ->> 'email'), t.ord, t.v ->> 0, nullif(t.v ->> 1, ''), nullif(t.v ->> 2, '')
    from jsonb_array_elements(dati) x,
         jsonb_array_elements(x -> 'hist') with ordinality as t(v, ord);
end $$;
revoke all on function public.salva_storico(jsonb) from public, anon;
grant execute on function public.salva_storico(jsonb) to authenticated;
