# Configurazione di Supabase (accesso con mail @unifg.it e codice)

Da fare una volta sola nel pannello di Supabase del progetto `yrrgjtphtncjwdtnskbu`.
Nessun passaggio richiede di condividere la chiave *secret* o la password del database.

## 1. Crea le tabelle e le regole di sicurezza
1. Menu a sinistra › **SQL Editor** › **New query**.
2. Copia tutto il contenuto di [`supabase/01_accesso.sql`](../supabase/01_accesso.sql) e incollalo.
3. **Nell'ultima riga** sostituisci `mail.del.coordinatore@esempio.it` con la **mail ASL BAT di Michele Massaro**, tutta in minuscolo. È l'unica mail non @unifg.it ammessa.
4. Premi **Run**. Deve comparire *Success*. Se avevi già eseguito una versione precedente, rieseguirlo va bene: aggiorna le regole.

Lo script crea:
- la tabella **iscritti**, cioè chi può accedere;
- le regole per cui **ognuno vede solo il proprio profilo**, mentre il coordinatore vede e gestisce tutti;
- un blocco per cui un account si crea **solo** per chi è nell'elenco: studenti con mail @unifg.it, oppure il coordinatore. Finché il coordinatore non carica l'Excel, nessuno studente può entrare.

## 1b. Tabella dei tirocini svolti
Sempre in **SQL Editor › New query**: copia tutto [`supabase/02_tirocini_svolti.sql`](../supabase/02_tirocini_svolti.sql), incollalo e premi **Run** (dopo lo script 1). Non c'è niente da modificare.

Lo script crea:
- la tabella **tirocini_svolti**: per ogni studente le caselle Reparto 1…15 con l'ospedale;
- le regole per cui **lo studente legge solo i propri tirocini** e il coordinatore legge e modifica tutti;
- la funzione **salva_storico**, che il portale usa per salvare lo storico (dal file Excel, dalla scheda dello studente o alla pubblicazione dell'assegnazione) tutto in una volta: se qualcosa va storto non si perde niente.

Finché lo script non è eseguito il portale funziona lo stesso, ma lo storico resta solo nella pagina.

## 1c. Profilo visualizzatore (facoltativo)
Per controllare il portale con i dati reali **senza poter modificare niente**:
1. In **SQL Editor › New query** incolla [`supabase/03_visualizzatore.sql`](../supabase/03_visualizzatore.sql), dopo gli script 1 e 2.
2. Nell'ultima riga sostituisci `tua.mail@esempio.it` con la tua mail, tutta in minuscolo. Può essere anche una mail non @unifg.it.
3. Premi **Run**.

Poi entri dal sito con quella mail e il codice: vedi le pagine del coordinatore con l'avviso "sola lettura". Il database rifiuta qualsiasi modifica fatta da questo profilo. Non compari tra gli studenti né negli Account studenti.
Se in futuro riesegui lo script 1, riesegui anche questo.

## 1d. Profilo amministratore (facoltativo)
Per chi deve **modificare come il coordinatore** (account, tirocini svolti, ore) senza essere il coordinatore:
1. In **SQL Editor › New query** incolla [`supabase/05_amministratore.sql`](../supabase/05_amministratore.sql), dopo gli script da 1 a 4.
2. Nella sezione 5 togli i `--` davanti alle righe `insert`, metti le mail vere (tutte in minuscolo; anche non @unifg.it), nome e cognome. Le stesse righe servono per aggiungere un visualizzatore.
3. Premi **Run**.

L'amministratore entra con la sua mail e il codice e vede le pagine del coordinatore, con la scritta "Amministratore" in alto. Nessuno, nemmeno l'amministratore, può cancellare il coordinatore dall'elenco.
Se in futuro riesegui lo script 1 o il 3, riesegui anche questo.

## 1e. Sedi di Trani, Canosa e altre strutture di Bisceglie

In **SQL Editor › New query** incolla [`supabase/06_ospedali_trani_canosa.sql`](../supabase/06_ospedali_trani_canosa.sql) e premi **Run**. Serve una volta sola: lo storico dei tirocini accetta anche i codici H4 (Trani), H5 (Canosa) e H6 (altre strutture di Bisceglie). Senza, la pubblicazione di un'assegnazione in queste sedi non si salva.

## 2. Fai mandare un codice invece di un link
> **Prima collega Brevo (sezione 6).** Sui progetti gratuiti Supabase non lascia modificare oggetto e testo dei modelli finché usa il suo servizio mail incluso: i campi restano bloccati.

Menu **Authentication › Emails** › scheda **Templates**. Modifica **due** modelli: **Magic Link** e **Confirm signup**. Il primo accesso usa "Confirm signup", quelli successivi "Magic Link".

- **Oggetto**: `Il tuo codice per il Gestionale di Tirocinio`
- **Testo** (incollalo al posto di quello esistente):

```html
<h2>Gestionale di Tirocinio</h2>
<p>Il tuo codice di accesso è:</p>
<p style="font-size:28px;font-weight:bold;letter-spacing:6px">{{ .Token }}</p>
<p>Vale 10 minuti. Se non hai chiesto tu il codice, ignora questa mail.</p>
<p style="color:#666">Corso di Laurea in Infermieristica · Tirocini clinici</p>
```

Salva entrambi.

## 3. Durata del codice
**Authentication › Sign In / Providers › Email**:
- **Email OTP Expiration**: `600` secondi (10 minuti);
- **Email OTP Length**: `6`.

Poi salva.

## 4. Indirizzo del sito
**Authentication › URL Configuration** › **Site URL**: `https://fraterlizzi.github.io/Tirocinio-BT-Unifg/`

## 5. Prova (prima di collegare Brevo)
Il servizio mail incluso in Supabase manda **al massimo 2 mail all'ora** e **solo agli indirizzi del team**. Per provare:
1. **Organization settings › Team › Invite**: invita la mail ASL del coordinatore (ed eventualmente una mail @unifg.it di prova) e accetta l'invito.
2. Apri il sito, scrivi la mail del coordinatore e premi **Inviami il codice**.
3. Inserisci il codice: entri come **coordinatore**.
4. Vai in **Account studenti**, scarica il modello Excel, compilalo e caricalo. Premi **Crea gli account**.
5. Ora gli studenti dell'elenco possono fare il primo accesso con la loro mail @unifg.it.
6. Vai in **Tirocini svolti**, scegli II o III anno, scarica l'elenco (`tirocini-svolti.xlsx`, già compilato con gli studenti), riempi le caselle Reparto 1, Reparto 2… e ricaricalo. Lo storico viene salvato nel database.

Il modello è anche nel repository: [`modelli/elenco-studenti-2026-2027.xlsx`](../modelli/elenco-studenti-2026-2027.xlsx). Ha un foglio per anno (I anno, II anno, III anno) con le colonne Nome, Cognome, Matricola, Mail universitaria.

## 6. Brevo per mandare i codici a tutti (fatto il 9/12/2026)
Senza Brevo i codici arrivano solo ai membri del team Supabase, al massimo 2 all'ora. Passaggi seguiti:

**In Brevo** (piano gratuito, interfaccia in italiano)
1. Registrazione su brevo.com, piano **Free**.
2. **Impostazioni › Mittenti, dominio, IP › Mittenti › Aggiungi**: nome `Gestionale di Tirocinio`, mail del progetto (oggi una Gmail), verificata con il codice che Brevo manda a quella mail. Una Gmail va bene, ma i codici possono finire nello spam: con un dominio dell'ateneo o di un ente (con i record SPF/DKIM che dà Brevo) arrivano meglio.
3. **Impostazioni › SMTP e API › SMTP**: qui ci sono server `smtp-relay.brevo.com`, porta `587` e **Accesso** (un indirizzo che finisce con `@smtp-brevo.com`). Genera una chiave SMTP (nome `supabase`) e incollala subito in Supabase: Brevo la mostra una volta sola. **Non** premere "Attiva per chiavi SMTP" (blocco IP): Supabase invia da IP che cambiano.

**In Supabase**
4. **Authentication › Emails › SMTP Settings** › **Enable custom SMTP**:
   - Sender email address: il mittente verificato in Brevo, identico; Sender name: `Gestionale di Tirocinio`;
   - Host `smtp-relay.brevo.com`, Port `587`, Minimum interval `60`;
   - **Username: l'"Accesso" di Brevo (`...@smtp-brevo.com`), non il nome dell'account né la propria mail**; Password: la chiave SMTP.
   - **Save changes**.
5. Ora si possono modificare i modelli mail: fai la **sezione 2**.
6. **Authentication › Rate Limits**: con Brevo il limite parte da 30 mail all'ora, sufficiente di solito. Alzalo (es. 150) solo nei giorni di primo accesso di massa. Il tetto vero è il piano gratuito di Brevo (mail al giorno).

**Prova**: dal sito, con una mail ammessa ma fuori dal team Supabase (es. il profilo visualizzatore), premi **Inviami il codice**. Il codice è arrivato e l'accesso riesce.

**Se il codice non arriva**
- **Supabase › Logs**, filtro *Auth*: `504 Context deadline exceeded` su `/otp` = Supabase non raggiunge Brevo → controlla Host e **Port** (`587`). `500 ... transaction is aborted` = di solito la mail non è in `iscritti` (o è scritta diversa): controlla in **Table Editor › iscritti**.
- **Brevo › Transazionale › Email › Log**: se è vuoto, Supabase non è riuscito a collegarsi (Host, Port, Username o chiave sbagliati). Se c'è la mail con stato *Consegnata*, guarda nello spam.
- Tra una richiesta e l'altra aspetta almeno 1 minuto.

## 7. Ore già svolte
1. **SQL Editor › New query**: incolla [`supabase/04_ore_pregresse.sql`](../supabase/04_ore_pregresse.sql) e premi **Run**. Aggiunge le ore già svolte a ogni studente.
2. Entra come coordinatore, scegli l'anno e vai in **Presenze › Riepilogo ore › Ore già svolte prima del periodo in corso**.
3. Scarica `ore-gia-svolte.xlsx`, scrivi le ore del registro nella colonna **Ore già svolte** (vuoto per chi era in Erasmus) e ricaricalo. Controlla l'anteprima e premi **Carica le ore**.

Le ore si sommano alle timbrature nel monte ore. Si correggono anche una per una da **Studenti › Modifica dati**.

## 8. QR monouso, presenze e Incarichi di Funzione
1. **SQL Editor › New query**: incolla [`supabase/07_qr_monouso.sql`](../supabase/07_qr_monouso.sql), **dopo gli script da 01 a 06**, e premi **Run**. Si può rieseguire senza danni. Se in futuro riesegui 01, 03 o 05, riesegui anche questo.
2. Lo script crea:
   - il ruolo **incaricato** (Incarico di Funzione Amministrativa), legato a un solo reparto;
   - la tabella **qr_codici**: un codice casuale per reparto, valido per una sola timbratura e al massimo 3 ore. Gli studenti non possono leggerla;
   - la tabella **presenze**: una riga per studente e giorno, con entrata e uscita all'orario del server;
   - le funzioni **codice_qr** (il codice da mostrare sullo schermo), **timbra** (controlla il codice, lo brucia e registra entrata o uscita in un colpo solo) e **correggi_presenza** ("Segna presente" e "Inserisci uscita" del coordinatore);
   - l'aggiornamento in tempo reale dello schermo del reparto (Supabase Realtime). Se Realtime non è attivo il portale controlla da solo ogni 3 secondi.
3. **Profili degli Incarichi di Funzione**: nella sezione 8 dello script togli i `--` davanti alle righe `insert`, metti mail (tutta in minuscolo), cognome, nome e il **reparto** nella forma `ospedale:reparto`, con il nome scritto come nel portale. Esempi: `H1:Medicina Interna`, `H2:Cardiologia`, `H3:Pronto Soccorso e Medicina d''Urgenza` (l'apostrofo si scrive doppio). H1 Barletta, H2 Andria, H3 Bisceglie, H4 Trani, H5 Canosa, H6 altre strutture di Bisceglie. Premi **Run**. Le mail vere non vanno salvate nel repository.
4. L'Incarico di Funzione entra dal sito con la sua mail e il codice e vede solo il QR del suo reparto. Il QR va mostrato agli studenti all'arrivo e all'uscita.

**Prova consigliata** (con una mail @unifg.it di prova iscritta come studente e un profilo incaricato):
1. Apri il QR del reparto (come incaricato, o come coordinatore da **Presenze › QR e come funziona**).
2. Dal telefono dello studente inquadra il QR: si apre il portale, e dopo l'accesso compare "Entrata registrata alle …". Sullo schermo il codice cambia subito e sotto compare il nome.
3. Inquadra di nuovo lo **stesso** codice da un altro account studente: il portale risponde che è già stato usato e chiede di inquadrare quello nuovo.
4. Almeno 10 minuti dopo, inquadra il codice nuovo con il primo studente: "Uscita registrata". Le ore compaiono nel monte ore.

## Cosa NON c'è ancora (fase successiva)
In questa fase sono **reali** l'accesso, l'elenco degli studenti, i tirocini svolti, le ore già svolte e, con lo script 07, presenze e timbrature con il QR. Requisiti, assegnazioni e messaggi restano per ora nella pagina e si azzerano ricaricando: verranno spostati nel database nella fase successiva.
Il database non conosce ancora l'assegnazione dei reparti: accetta la timbratura con il QR di qualsiasi reparto e la registra con quel reparto. Nel registro del coordinatore le timbrature in un reparto diverso da quello assegnato sono segnate **altro reparto**.
