-- Gestionale di Tirocinio · Profilo "amministratore": può modificare tutto come il coordinatore.
-- Il coordinatore resta il coordinatore; l'amministratore ha gli stessi permessi (account, tirocini svolti, ore).
-- Da incollare in Supabase › SQL Editor › New query › Run, DOPO gli script da 01 a 04. Si può rieseguire senza danni.
-- Entra con la sua mail (anche non @unifg.it) e il codice, come il coordinatore. Non compare tra gli studenti.

-- 1) Nuovo ruolo ammesso; mail non @unifg.it permessa a coordinatore, amministratore e visualizzatore
alter table public.iscritti drop constraint if exists iscritti_ruolo_check;
alter table public.iscritti add constraint iscritti_ruolo_check
  check (ruolo in ('studente','coordinatore','amministratore','visualizzatore'));
alter table public.iscritti drop constraint if exists iscritti_email_check;
alter table public.iscritti add constraint iscritti_email_check
  check (email = lower(email) and (email like '%@unifg.it' or ruolo in ('coordinatore','amministratore','visualizzatore')));

-- 2) Le regole del coordinatore valgono anche per l'amministratore: tutte usano questa funzione
create or replace function public.e_coordinatore() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.iscritti
                 where email = lower(auth.jwt() ->> 'email') and ruolo in ('coordinatore','amministratore'));
$$;

-- 3) Il blocco degli account ammette anche l'amministratore
create or replace function public.solo_iscritti() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.email is null or not exists (
       select 1 from public.iscritti
       where email = lower(new.email)
         and (ruolo in ('coordinatore','amministratore','visualizzatore') or email like '%@unifg.it')) then
    raise exception 'Mail non autorizzata';
  end if;
  return new;
end $$;

-- 4) Nessuno può cancellare il coordinatore o sé stesso dall'elenco
drop policy if exists "coordinatore elimina" on public.iscritti;
create policy "coordinatore elimina" on public.iscritti for delete to authenticated
  using (public.e_coordinatore() and email <> lower(auth.jwt() ->> 'email') and ruolo <> 'coordinatore');

-- 5) GLI AMMINISTRATORI E I VISUALIZZATORI: togli i "--" all'inizio delle righe, metti le mail vere
--    (tutte in minuscolo) ed esegui. Le mail vere non vanno salvate in questo file: il repository è pubblico.
-- insert into public.iscritti (email, ruolo, cognome, nome)
-- values ('mail.amministratore@esempio.it', 'amministratore', 'Cognome', 'Nome')
-- on conflict (email) do update set ruolo = 'amministratore';
-- insert into public.iscritti (email, ruolo, cognome, nome)
-- values ('mail.visualizzatore@esempio.it', 'visualizzatore', 'Cognome', 'Nome')
-- on conflict (email) do update set ruolo = 'visualizzatore';
