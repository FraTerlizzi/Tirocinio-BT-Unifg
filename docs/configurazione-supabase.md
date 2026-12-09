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

## 2. Fai mandare un codice invece di un link
Menu **Authentication › Emails** (in alcune versioni *Email Templates*). Modifica **due** modelli: **Magic Link** e **Confirm signup**. Il primo accesso usa "Confirm signup", quelli successivi "Magic Link".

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

## 6. Dopo le prove: Brevo per mandare i codici a tutti
Da fare prima di aprire l'accesso agli studenti:
1. Crea l'account su Brevo e verifica un indirizzo mittente.
2. In Brevo, **SMTP & API** › copia server, porta, utente e chiave SMTP.
3. In Supabase: **Authentication › Emails › SMTP Settings** › attiva **Custom SMTP** e incolla i dati.
4. **Authentication › Rate Limits**: alza "emails per hour", ad esempio a 150, il giorno in cui accedono tutti.

## Cosa NON c'è ancora (fase successiva)
In questa fase sono **reali** l'accesso, l'elenco degli studenti e i tirocini svolti. Requisiti, assegnazioni, presenze e messaggi restano per ora nella pagina e si azzerano ricaricando: verranno spostati nel database nella fase successiva.
L'accesso dell'Incarico di Funzione Amministrativa è ancora dimostrativo.
