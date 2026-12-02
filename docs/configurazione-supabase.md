# Configurazione di Supabase (accesso con mail @unifg.it e codice)

Da fare una volta sola nel pannello di Supabase del progetto `yrrgjtphtncjwdtnskbu`.
Nessun passaggio richiede di condividere la chiave *secret* o la password del database.

## 1. Crea le tabelle e le regole di sicurezza
1. Menu a sinistra › **SQL Editor** › **New query**.
2. Copia tutto il contenuto di [`supabase/01_accesso.sql`](../supabase/01_accesso.sql) e incollalo.
3. **Nell'ultima riga** sostituisci `nome.cognome@unifg.it` con la mail **@unifg.it** del coordinatore. Per le prove puoi usare la tua.
4. Premi **Run**. Deve comparire *Success*.

Lo script crea:
- la tabella **iscritti**, cioè chi può accedere;
- le regole per cui **ognuno vede solo il proprio profilo**, mentre il coordinatore vede e gestisce tutti;
- un blocco che rifiuta qualsiasi mail che **non finisce con @unifg.it** o che **non è nell'elenco**.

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
1. **Organization settings › Team › Invite**: invita la tua mail @unifg.it e accetta l'invito.
2. Apri il sito, scrivi la stessa mail e premi **Inviami il codice**.
3. Inserisci il codice: entri come **coordinatore**.
4. Vai in **Studenti › Importa elenco** e carica il CSV con `email; matricola; cognome; nome; anno`.

Per provare la vista studente con la stessa mail, in **Table Editor › iscritti** cambia il tuo `ruolo` in `studente` e imposta `anno`. Poi rimettilo a `coordinatore`.

## 6. Dopo le prove: Brevo per mandare i codici a tutti
Da fare prima di aprire l'accesso agli studenti:
1. Crea l'account su Brevo e verifica un indirizzo mittente.
2. In Brevo, **SMTP & API** › copia server, porta, utente e chiave SMTP.
3. In Supabase: **Authentication › Emails › SMTP Settings** › attiva **Custom SMTP** e incolla i dati.
4. **Authentication › Rate Limits**: alza "emails per hour", ad esempio a 150, il giorno in cui accedono tutti.

## Cosa NON c'è ancora (fase successiva)
In questa fase sono **reali** l'accesso e l'elenco degli studenti. Requisiti, assegnazioni, presenze e messaggi restano per ora nella pagina e si azzerano ricaricando: verranno spostati nel database nella fase successiva.
L'accesso dell'Incarico di Funzione Amministrativa è ancora dimostrativo.
