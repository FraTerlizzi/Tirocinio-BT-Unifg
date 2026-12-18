-- Gestionale di Tirocinio · 07 · Timbrature con QR monouso e profilo "Incarico di Funzione Amministrativa"
-- Da incollare in Supabase › SQL Editor › New query › Run, DOPO gli script da 01 a 06. Si può rieseguire senza danni.
-- Se in futuro riesegui 01, 03 o 05, riesegui anche questo: quegli script riscrivono i ruoli ammessi.
--
-- Come funziona:
--  · l'Incarico di Funzione entra con la sua mail e il codice e mostra il QR del SUO reparto;
--  · ogni QR vale per UNA sola timbratura: appena uno studente lo usa è bruciato e sullo schermo compare il nuovo;
--  · entrata o uscita la decide il database: se oggi non sei entrato è l'entrata, altrimenti l'uscita;
--  · l'orario è quello del server (now(), fuso di Roma), mai quello del telefono;
--  · un QR non usato scade comunque dopo 3 ore, così una foto non resta valida per sempre.
-- Studenti e Incarichi di Funzione non possono scrivere direttamente nelle tabelle: passano solo dalle funzioni qui sotto.

-- 1) Nuovo ruolo "incaricato" (Incarico di Funzione Amministrativa), legato a un reparto
alter table public.iscritti add column if not exists reparto text;   -- codice "ospedale:reparto", es. 'H2:Cardiologia'
alter table public.iscritti drop constraint if exists iscritti_ruolo_check;
alter table public.iscritti add constraint iscritti_ruolo_check
  check (ruolo in ('studente','coordinatore','amministratore','visualizzatore','incaricato'));
alter table public.iscritti drop constraint if exists iscritti_email_check;
alter table public.iscritti add constraint iscritti_email_check
  check (email = lower(email) and (email like '%@unifg.it' or ruolo in ('coordinatore','amministratore','visualizzatore','incaricato')));
alter table public.iscritti drop constraint if exists incaricato_con_reparto;
alter table public.iscritti add constraint incaricato_con_reparto
  check (ruolo <> 'incaricato' or reparto is not null);

-- Il blocco degli account ammette anche l'Incarico di Funzione
create or replace function public.solo_iscritti() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.email is null or not exists (
       select 1 from public.iscritti
       where email = lower(new.email)
         and (ruolo in ('coordinatore','amministratore','visualizzatore','incaricato') or email like '%@unifg.it')) then
    raise exception 'Mail non autorizzata';
  end if;
  return new;
end $$;

-- Reparto dell'Incarico di Funzione collegato (null per tutti gli altri)
create or replace function public.reparto_incaricato() returns text
language sql stable security definer set search_path = public as $$
  select reparto from public.iscritti
   where email = lower(auth.jwt() ->> 'email') and ruolo = 'incaricato';
$$;

-- Chi può leggere i dati di tutti (coordinatore, amministratore, visualizzatore)
create or replace function public.vede_tutto() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.iscritti
                 where email = lower(auth.jwt() ->> 'email') and ruolo in ('coordinatore','amministratore','visualizzatore'));
$$;

-- 2) Codici QR monouso: uno attivo per reparto, casuale (uuid), con scadenza di sicurezza
create table if not exists public.qr_codici (
  token      uuid primary key default gen_random_uuid(),
  reparto    text not null,
  creato_da  text not null,
  creato_il  timestamptz not null default now(),
  scade_il   timestamptz not null default now() + interval '3 hours',
  usato_il   timestamptz,
  usato_da   text,     -- mail dello studente che l'ha usato
  usato_nome text,     -- "N. Cognome", per lo schermo del reparto
  azione     text check (azione in ('entrata','uscita'))
);
create index if not exists qr_codici_attivo on public.qr_codici (reparto, creato_il desc) where usato_il is null;
alter table public.qr_codici enable row level security;
-- Legge i codici solo chi mostra lo schermo (il proprio reparto) e il coordinatore. Gli studenti NO:
-- altrimenti potrebbero leggere il codice attivo senza essere in reparto. Nessuna regola per scrivere.
drop policy if exists "incaricato legge i codici del reparto" on public.qr_codici;
drop policy if exists "coordinatore legge i codici"           on public.qr_codici;
create policy "incaricato legge i codici del reparto" on public.qr_codici for select to authenticated
  using (reparto = public.reparto_incaricato());
create policy "coordinatore legge i codici" on public.qr_codici for select to authenticated
  using (public.e_coordinatore());

-- 3) Registro presenze: una riga per studente e giorno (fuso di Roma)
create table if not exists public.presenze (
  id        bigint generated always as identity primary key,
  email     text not null references public.iscritti(email) on delete cascade on update cascade,
  nome      text,                 -- "N. Cognome" al momento della timbratura, per lo schermo del reparto
  giorno    date not null,
  reparto   text not null,
  entrata   timestamptz not null,
  uscita    timestamptz,
  via       text not null default 'QR' check (via in ('QR','manuale')),
  codice_entrata uuid,
  codice_uscita  uuid,
  aggiornato_il  timestamptz not null default now(),
  unique (email, giorno),
  constraint uscita_dopo_entrata check (uscita is null or uscita > entrata)
);
create index if not exists presenze_giorno on public.presenze (giorno, reparto);
alter table public.presenze enable row level security;
drop policy if exists "studente legge le proprie presenze"       on public.presenze;
drop policy if exists "coordinatore legge tutte le presenze"     on public.presenze;
drop policy if exists "incaricato legge le presenze di oggi"     on public.presenze;
create policy "studente legge le proprie presenze" on public.presenze for select to authenticated
  using (email = lower(auth.jwt() ->> 'email'));
create policy "coordinatore legge tutte le presenze" on public.presenze for select to authenticated
  using (public.vede_tutto());
create policy "incaricato legge le presenze di oggi" on public.presenze for select to authenticated
  using (reparto = public.reparto_incaricato() and giorno = (now() at time zone 'Europe/Rome')::date);

-- 4) Codice da mostrare sullo schermo del reparto.
--    Se c'è già un codice attivo lo restituisce (due schermi dello stesso reparto mostrano lo stesso codice),
--    altrimenti ne crea uno nuovo e annulla gli altri non usati: un solo codice valido per reparto.
--    L'Incarico di Funzione ottiene solo il proprio reparto; il coordinatore (o l'amministratore) quello che chiede.
create or replace function public.codice_qr(p_reparto text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  r text; tok uuid; sc timestamptz; u_nome text; u_az text; u_il timestamptz;
begin
  if public.e_coordinatore() then
    r := p_reparto;
  else
    r := public.reparto_incaricato();
    if r is not null and p_reparto is not null and p_reparto <> r then
      raise exception 'Puoi mostrare solo il QR del tuo reparto';
    end if;
  end if;
  if r is null or r = '' then
    raise exception 'Solo l''Incarico di Funzione del reparto o il coordinatore possono mostrare il QR';
  end if;
  perform pg_advisory_xact_lock(hashtext('qr:' || r));   -- due schermi insieme: uno crea, l'altro riceve lo stesso codice
  select token, scade_il into tok, sc from qr_codici
   where reparto = r and usato_il is null and scade_il > now() + interval '10 minutes'
   order by creato_il desc limit 1;
  if tok is null then
    update qr_codici set scade_il = now() where reparto = r and usato_il is null and scade_il > now();
    insert into qr_codici (reparto, creato_da) values (r, lower(auth.jwt() ->> 'email'))
    returning token, scade_il into tok, sc;
    -- pulizia: i codici mai usati non servono più dopo un giorno (quelli usati restano come traccia)
    delete from qr_codici where usato_il is null and scade_il < now() - interval '1 day';
  end if;
  -- ultima timbratura del reparto (ultime 12 ore), da mostrare sotto il QR
  select usato_nome, azione, usato_il into u_nome, u_az, u_il from qr_codici
   where reparto = r and usato_il > now() - interval '12 hours' order by usato_il desc limit 1;
  return jsonb_build_object('token', tok, 'scade_il', sc, 'reparto', r,
    'ultimo', case when u_il is null then null else jsonb_build_object('nome', u_nome, 'azione', u_az,
      'ora', to_char(u_il at time zone 'Europe/Rome', 'HH24:MI')) end);
end $$;
revoke all on function public.codice_qr(text) from public, anon;
grant execute on function public.codice_qr(text) to authenticated;

-- 5) Timbratura dello studente: in una sola transazione controlla il codice, lo brucia e registra entrata o uscita.
--    Se qualcosa non va non brucia il codice (resta valido per il prossimo studente) e risponde con un messaggio.
create or replace function public.timbra(p_token uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  me    text := lower(auth.jwt() ->> 'email');
  oggi  date := (now() at time zone 'Europe/Rome')::date;
  stud  public.iscritti;
  q     public.qr_codici;
  p     public.presenze;
  az    text;
  nome  text;
  hm    text := to_char(now() at time zone 'Europe/Rome', 'HH24:MI');
  f     text := 'HH24:MI';
begin
  select * into stud from iscritti where email = me and ruolo = 'studente';
  if not found then
    return jsonb_build_object('ok', false, 'errore', 'non_iscritto',
      'messaggio', 'Solo gli studenti iscritti ai tirocini possono timbrare.');
  end if;
  perform pg_advisory_xact_lock(hashtext('timbra:' || me));   -- lo stesso studente da due telefoni: una timbratura alla volta

  -- "for update": se due studenti scansionano insieme, il secondo aspetta il primo e poi trova il codice già usato
  select * into q from qr_codici where token = p_token for update;
  if not found then
    return jsonb_build_object('ok', false, 'errore', 'non_valido',
      'messaggio', 'Questo QR non è un codice di timbratura valido. Scansiona il codice mostrato all''ingresso del reparto.');
  end if;
  if q.usato_il is not null then
    if q.usato_da = me then   -- doppia scansione dello stesso codice: niente di nuovo, conferma quella già fatta
      return jsonb_build_object('ok', true, 'ripetuta', true, 'azione', q.azione, 'reparto', q.reparto,
        'ora', to_char(q.usato_il at time zone 'Europe/Rome', f),
        'messaggio', format('Timbratura già registrata alle %s.', to_char(q.usato_il at time zone 'Europe/Rome', f)));
    end if;
    return jsonb_build_object('ok', false, 'errore', 'gia_usato',
      'messaggio', 'Questo codice è appena stato usato da un altro studente. Scansiona il nuovo codice sullo schermo del reparto.');
  end if;
  if q.scade_il <= now() then
    return jsonb_build_object('ok', false, 'errore', 'scaduto',
      'messaggio', 'Questo codice è scaduto. Scansiona il codice mostrato ora sullo schermo del reparto.');
  end if;

  select * into p from presenze where email = me and giorno = oggi;
  if not found then
    nome := upper(left(trim(stud.nome), 1)) || '. ' || initcap(trim(stud.cognome));
    insert into presenze (email, nome, giorno, reparto, entrata, codice_entrata)
    values (me, nome, oggi, q.reparto, now(), q.token);
    az := 'entrata';
  elsif p.uscita is not null then
    return jsonb_build_object('ok', false, 'errore', 'turno_chiuso',
      'messaggio', format('Oggi hai già registrato entrata (%s) e uscita (%s). Per correggere scrivi al coordinatore.',
        to_char(p.entrata at time zone 'Europe/Rome', f), to_char(p.uscita at time zone 'Europe/Rome', f)));
  elsif p.reparto <> q.reparto then
    return jsonb_build_object('ok', false, 'errore', 'altro_reparto',
      'messaggio', 'Oggi sei entrato in un altro reparto: l''uscita va timbrata con il QR dello stesso reparto.');
  elsif now() - p.entrata < interval '10 minutes' then
    return jsonb_build_object('ok', false, 'errore', 'troppo_presto',
      'messaggio', format('Hai timbrato l''entrata alle %s. L''uscita si timbra quando lasci il reparto (almeno 10 minuti dopo).',
        to_char(p.entrata at time zone 'Europe/Rome', f)));
  else
    update presenze set uscita = now(), codice_uscita = q.token, aggiornato_il = now() where id = p.id;
    az := 'uscita';
    nome := p.nome;
  end if;

  update qr_codici set usato_il = now(), usato_da = me, azione = az,
         usato_nome = coalesce(nome, upper(left(trim(stud.nome), 1)) || '. ' || initcap(trim(stud.cognome)))
   where token = q.token;
  return jsonb_build_object('ok', true, 'azione', az, 'ora', hm, 'reparto', q.reparto,
    'messaggio', format('%s registrata alle %s.', initcap(az), hm));
end $$;
revoke all on function public.timbra(uuid) from public, anon;
grant execute on function public.timbra(uuid) to authenticated;

-- 6) Correzioni a mano del coordinatore (o dell'amministratore): "Segna presente" e "Inserisci uscita".
--    Orari scritti come ora di Roma; null = lascia com'è.
create or replace function public.correggi_presenza(p_email text, p_giorno date, p_reparto text, p_entrata time, p_uscita time) returns void
language plpgsql security definer set search_path = public as $$
declare stud public.iscritti;
begin
  if not public.e_coordinatore() then
    raise exception 'Solo il coordinatore può correggere le presenze';
  end if;
  select * into stud from iscritti where email = lower(p_email) and ruolo = 'studente';
  if not found then raise exception 'Studente non trovato: %', p_email; end if;
  insert into presenze (email, nome, giorno, reparto, entrata, uscita, via)
  values (stud.email, upper(left(trim(stud.nome), 1)) || '. ' || initcap(trim(stud.cognome)), p_giorno,
          coalesce(p_reparto, ''), (p_giorno + coalesce(p_entrata, time '07:00')) at time zone 'Europe/Rome',
          case when p_uscita is null then null else (p_giorno + p_uscita) at time zone 'Europe/Rome' end, 'manuale')
  on conflict (email, giorno) do update set
    entrata = case when p_entrata is null then presenze.entrata else excluded.entrata end,
    uscita  = coalesce(excluded.uscita, presenze.uscita),
    via = 'manuale', aggiornato_il = now();
end $$;
revoke all on function public.correggi_presenza(text, date, text, time, time) from public, anon;
grant execute on function public.correggi_presenza(text, date, text, time, time) to authenticated;

-- 7) Lo schermo del reparto si accorge subito che il codice è stato usato (Supabase Realtime).
--    Se Realtime non è attivo, il portale controlla da solo ogni 3 secondi.
do $$ begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (select 1 from pg_publication_tables
                      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'qr_codici') then
    alter publication supabase_realtime add table public.qr_codici;
  end if;
end $$;

-- 8) GLI INCARICHI DI FUNZIONE: togli i "--" all'inizio delle righe, metti le mail vere (tutte in minuscolo; anche non @unifg.it),
--    nome, cognome e il reparto, poi esegui. Una riga per ogni Incarico di Funzione.
--    Il reparto si scrive "ospedale:reparto" come nel portale: H1 Barletta, H2 Andria, H3 Bisceglie, H4 Trani, H5 Canosa,
--    H6 altre strutture di Bisceglie. Esempi: 'H1:Medicina Interna', 'H2:Cardiologia', 'H3:Pronto Soccorso e Medicina d''Urgenza'.
--    Le mail vere non vanno salvate in questo file: il repository è pubblico.
-- insert into public.iscritti (email, ruolo, cognome, nome, reparto)
-- values ('mail.incaricato@esempio.it', 'incaricato', 'Cognome', 'Nome', 'H2:Cardiologia')
-- on conflict (email) do update set ruolo = 'incaricato', reparto = excluded.reparto;
