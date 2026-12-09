-- Gestionale di Tirocinio · Profilo "visualizzatore": vede tutto quello che vede il coordinatore, ma non può modificare niente.
-- Da incollare in Supabase › SQL Editor › New query › Run, DOPO 01_accesso.sql e 02_tirocini_svolti.sql. Si può rieseguire senza danni.
-- Il visualizzatore entra con la sua mail (anche non @unifg.it) e il codice, come il coordinatore.
-- Non compare tra gli studenti né negli "Account studenti".

-- 1) Nuovo ruolo ammesso, e mail non @unifg.it permessa anche al visualizzatore
alter table public.iscritti drop constraint if exists iscritti_ruolo_check;
alter table public.iscritti add constraint iscritti_ruolo_check
  check (ruolo in ('studente','coordinatore','visualizzatore'));
alter table public.iscritti drop constraint if exists iscritti_email_check;
alter table public.iscritti add constraint iscritti_email_check
  check (email = lower(email) and (email like '%@unifg.it' or ruolo in ('coordinatore','visualizzatore')));
alter table public.iscritti drop constraint if exists studente_con_anno;
alter table public.iscritti add constraint studente_con_anno
  check (ruolo <> 'studente' or anno is not null);

-- 2) Chi è visualizzatore
create or replace function public.e_visualizzatore() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.iscritti
                 where email = lower(auth.jwt() ->> 'email') and ruolo = 'visualizzatore');
$$;

-- 3) Solo lettura: può leggere iscritti e tirocini svolti, nessuna regola per scrivere
drop policy if exists "visualizzatore vede tutti"        on public.iscritti;
drop policy if exists "visualizzatore legge i tirocini"  on public.tirocini_svolti;
create policy "visualizzatore vede tutti" on public.iscritti for select to authenticated
  using (public.e_visualizzatore());
create policy "visualizzatore legge i tirocini" on public.tirocini_svolti for select to authenticated
  using (public.e_visualizzatore());

-- 4) Il blocco degli account ammette anche il visualizzatore
create or replace function public.solo_iscritti() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.email is null or not exists (
       select 1 from public.iscritti
       where email = lower(new.email)
         and (ruolo in ('coordinatore','visualizzatore') or email like '%@unifg.it')) then
    raise exception 'Mail non autorizzata';
  end if;
  return new;
end $$;

-- 5) IL VISUALIZZATORE: metti la tua mail qui sotto (tutta in minuscolo), poi esegui.
insert into public.iscritti (email, ruolo, cognome, nome)
values ('tua.mail@esempio.it', 'visualizzatore', 'Visualizzatore', 'Profilo')
on conflict (email) do update set ruolo = 'visualizzatore';
