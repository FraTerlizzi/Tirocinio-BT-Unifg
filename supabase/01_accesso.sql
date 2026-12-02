-- Gestionale di Tirocinio · Fase 1: accesso con mail @unifg.it e codice OTP
-- Da incollare in Supabase › SQL Editor › New query › Run. Si può rieseguire senza danni.

-- 1) Elenco delle persone autorizzate ad accedere (lo carica il coordinatore)
--    Studenti: solo mail @unifg.it. Coordinatore: la sua mail di lavoro (es. ASL BAT), inserita a mano qui sotto.
create table if not exists public.iscritti (
  email      text primary key,
  ruolo      text not null default 'studente' check (ruolo in ('studente','coordinatore')),
  cognome    text not null,
  nome       text not null,
  matricola  text,
  anno       smallint check (anno between 1 and 3),
  user_id    uuid unique references auth.users(id) on delete set null,
  creato_il  timestamptz not null default now(),
  constraint studente_con_anno check (ruolo = 'coordinatore' or anno is not null)
);
alter table public.iscritti enable row level security;
-- Regola sulla mail (riscritta ogni volta, così vale anche se lo script era già stato eseguito)
alter table public.iscritti drop constraint if exists iscritti_email_check;
alter table public.iscritti add constraint iscritti_email_check
  check (email = lower(email) and (email like '%@unifg.it' or ruolo = 'coordinatore'));

-- 2) Chi è coordinatore (usata dalle regole qui sotto)
create or replace function public.e_coordinatore() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.iscritti
                 where email = lower(auth.jwt() ->> 'email') and ruolo = 'coordinatore');
$$;

-- 3) Regole: ognuno vede solo il proprio profilo; il coordinatore vede e gestisce tutti
drop policy if exists "vede il proprio profilo"  on public.iscritti;
drop policy if exists "coordinatore vede tutti"  on public.iscritti;
drop policy if exists "coordinatore inserisce"   on public.iscritti;
drop policy if exists "coordinatore modifica"    on public.iscritti;
drop policy if exists "coordinatore elimina"     on public.iscritti;
create policy "vede il proprio profilo" on public.iscritti for select to authenticated
  using (email = lower(auth.jwt() ->> 'email'));
create policy "coordinatore vede tutti" on public.iscritti for select to authenticated
  using (public.e_coordinatore());
create policy "coordinatore inserisce" on public.iscritti for insert to authenticated
  with check (public.e_coordinatore());
create policy "coordinatore modifica" on public.iscritti for update to authenticated
  using (public.e_coordinatore()) with check (public.e_coordinatore());
create policy "coordinatore elimina" on public.iscritti for delete to authenticated
  using (public.e_coordinatore() and email <> lower(auth.jwt() ->> 'email'));  -- non può cancellare sé stesso

-- 4) L'account si crea solo per chi è nell'elenco: studenti con mail @unifg.it, oppure il coordinatore.
--    Finché il coordinatore non carica l'Excel, nessuno studente può fare il primo accesso.
create or replace function public.solo_iscritti() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.email is null or not exists (
       select 1 from public.iscritti
       where email = lower(new.email)
         and (ruolo = 'coordinatore' or email like '%@unifg.it')) then
    raise exception 'Mail non autorizzata';
  end if;
  return new;
end $$;
drop trigger if exists solo_iscritti on auth.users;
create trigger solo_iscritti before insert on auth.users
  for each row execute function public.solo_iscritti();

-- 5) Al primo accesso collega l'account alla riga dell'elenco
create or replace function public.collega_iscritto() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  update public.iscritti set user_id = new.id where email = lower(new.email);
  return new;
end $$;
drop trigger if exists collega_iscritto on auth.users;
create trigger collega_iscritto after insert on auth.users
  for each row execute function public.collega_iscritto();

-- 6) IL COORDINATORE: sostituisci la mail qui sotto con quella vera di Michele Massaro (ASL BAT), tutta in minuscolo, poi esegui.
insert into public.iscritti (email, ruolo, cognome, nome)
values ('mail.del.coordinatore@esempio.it', 'coordinatore', 'Massaro', 'Michele')
on conflict (email) do update set ruolo = 'coordinatore';
