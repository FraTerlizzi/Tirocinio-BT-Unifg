# Gestionale di Tirocinio

Prototipo di portale per organizzare i tirocini del **Corso di Laurea in Infermieristica** negli ospedali della provincia BAT:
- Ospedale "Mons. R. Dimiccoli" di Barletta;
- Ospedale "L. Bonomo" di Andria;
- Ospedale "Vittorio Emanuele II" di Bisceglie.

È una demo statica: una pagina HTML senza server e senza database. Quello che si modifica resta in memoria fino al ricaricamento.

## Cosa fa
- **Schermata di accesso** con tre profili, ognuno con la sua homepage: Coordinatore (Michele Massaro), Studente e Incarico di Funzione Amministrativa. L'Incarico di Funzione Amministrativa mostra all'ingresso il QR del suo reparto e lo studente lo scansiona per entrata e uscita. **Ogni QR vale per una sola timbratura**: appena uno studente lo usa è bruciato e sullo schermo compare subito il nuovo. Entrata o uscita le decide il sistema (se sei già entrato oggi, la prossima scansione è l'uscita). Nella demo l'Incarico di Funzione entra con una password non verificata; con l'accesso reale entra con la mail del suo profilo e il codice, e vede solo il QR del suo reparto.
- **Area coordinatore**, divisa per anno di corso (I, II, III anno):
  - panoramica;
  - assegnazione dei reparti in 3 passi (automatica o manuale), con i criteri concordati con il coordinatore sulla base delle linee guida 2025. Esclusi Erasmus e chi non ha i requisiti obbligatori. **Chi sceglie prima**: al III anno chi non ha mai fatto area critica (la riceve se c'è posto), poi chi ha più reparti da fare, a parità la media (inserita dal coordinatore, disattivabile), poi un sorteggio fisso per il periodo. **Quale reparto**: un reparto mai fatto, poi nessun reparto adatto lasciato vuoto e distribuzione uniforme, poi complessità dell'anno, ospedale nuovo, preferenze e distanza da casa (peso regolabile, mai vincolante). Posti = Guide × 2. Legge 104, lavoratori e ripetenti si gestiscono a mano;
  - calendario dei periodi e delle sessioni d'esame, con i controlli della Consensus 2025: 4–6 settimane, niente sovrapposizioni con gli esami, 5–6 esperienze nel triennio;
  - **reparti per gruppo**, come indicato dal coordinamento: il **gruppo A** è per il I anno e il I semestre del II, il **gruppo B** per il II semestre del II anno e il III anno. Ogni anno riceve solo i reparti del suo gruppo. I livelli di complessità (1 base, 2 intermedio, 3 area critica) restano come indicazione e per l'area critica del III anno;
  - requisiti per studente (visita di sorveglianza sanitaria, corso sicurezza, laboratori propedeutici): chi non li ha non viene assegnato;
  - gestione studenti;
  - **tirocini svolti** (II e III anno): i reparti già fatti di ogni studente, fino a 15 caselle (Reparto 1, Reparto 2…), da inserire a mano o con un file Excel scaricato dal portale già compilato con gli studenti. L'assegnazione non ripete i reparti già fatti e fa scegliere prima chi ha più reparti da fare. Il I anno parte da zero; a ogni assegnazione pubblicata il reparto si aggiunge da solo allo storico;
  - reparti con Guide e **posti reali** per periodo: 116 nel gruppo A e 119 nel gruppo B, negli ospedali di Barletta, Andria, Bisceglie, Trani, Canosa e in altre strutture di Bisceglie (Don Uva, Villa San Giuseppe, RSA Madre Pia…). I tutor sono ancora di esempio;
  - presenze con QR e monte ore annuale: le **ore già svolte** prima del periodo (dal registro ore) si caricano con un file Excel da *Presenze › Riepilogo ore* e si sommano alle timbrature;
  - messaggi.
- **Area studente**: requisiti mancanti, preferenze (fino a 3 scelte, altre esigenze), reparto assegnato e motivazione, percorso, timbratura con QR, calendario dei turni, messaggi al coordinatore.

Le regole (assegnazione, rapporto Guida-studente 1:2, debito orario del 10%, ecc.) seguono il documento *Principi e standard del tirocinio professionale* (Conferenza Permanente delle Professioni Sanitarie, 2025). Il riassunto è in [`docs/fonti-tirocinio.md`](docs/fonti-tirocinio.md).

## Accesso reale (in costruzione)
Studenti e coordinatore entrano con la **mail @unifg.it** e un **codice** ricevuto per mail (Supabase, regione UE). Entra solo chi è nell'elenco caricato dal coordinatore da *Studenti › Importa elenco*.
- Database e regole di sicurezza: [`supabase/01_accesso.sql`](supabase/01_accesso.sql) (accesso), [`supabase/02_tirocini_svolti.sql`](supabase/02_tirocini_svolti.sql) (tirocini svolti: lo studente vede solo i suoi, il coordinatore tutti), [`supabase/03_visualizzatore.sql`](supabase/03_visualizzatore.sql) (profilo in sola lettura), [`supabase/04_ore_pregresse.sql`](supabase/04_ore_pregresse.sql) (ore già svolte) e [`supabase/05_amministratore.sql`](supabase/05_amministratore.sql) (profilo che modifica come il coordinatore), [`supabase/06_ospedali_trani_canosa.sql`](supabase/06_ospedali_trani_canosa.sql) (sedi di Trani, Canosa e altre strutture di Bisceglie nello storico), [`supabase/07_qr_monouso.sql`](supabase/07_qr_monouso.sql) (QR monouso, registro presenze e profilo Incarico di Funzione).
- **Timbrature sicure** (07): il codice è casuale (uuid) e legato al reparto; il database lo controlla, lo segna come usato e registra la timbratura in una sola operazione, con l'orario del server e non quello del telefono. Se due studenti scansionano insieme, il secondo riceve il messaggio di inquadrare il codice nuovo. Un codice mai usato scade dopo 3 ore. Lo studente timbra solo per sé e solo se è iscritto; nessuno può scrivere le presenze direttamente, solo attraverso le funzioni del database. Lo schermo del reparto si accorge subito del codice usato (Supabase Realtime, oppure un controllo ogni 3 secondi).
- **Come si scansiona**: il QR contiene un link al portale. Lo studente lo inquadra con la fotocamera del telefono (si apre il portale e la timbratura si registra appena è entrato) oppure dal pulsante *Scansiona* in Presenze, che apre la fotocamera nella pagina.
- Configurazione passo passo: [`docs/configurazione-supabase.md`](docs/configurazione-supabase.md).
- La demo con dati di esempio resta disponibile da "Esplora la demo".

## Dati
Tutti e tre gli anni sono studenti reali. Nella demo i nomi sono ridotti a cognome e iniziale e le matricole oscurate (es. `6342**`). In tutte le liste lo studente compare come *N. Cognome*, con la matricola sotto. Il III anno non ha ancora le matricole: il file dei reparti non le riporta. Residenze (II e III anno), criticità, Erasmus e studenti che mancano nei file stanno in `dati-coordinatore.js`, dall'elenco scritto a mano del coordinatore: si aggiorna a mano, non lo rigenera `tools/importa-dati.py`.
- **I anno** (a.a. 2026/27): dall'elenco degli iscritti; parte da zero ore e senza tirocini svolti.
- **II anno**: dall'elenco degli iscritti. Ore già svolte dal registro ore; tirocini svolti = i 2 reparti del I anno (2 mesi ciascuno), compresi servizi come laboratorio, trasfusionale, poliambulatorio ed Erasmus.
- **III anno**: 98 studenti dal PDF dei reparti del III anno (6 tirocini ciascuno, tra I, II e III anno), con le ore del III anno dal registro. I e II anno contano a monte pieno (990 h). Manca l'elenco con le mail, quindi per ora sono solo nella demo.
- Media e domicilio non sono nei registri e si completano dalla sezione Studenti. Le presenze del periodo partono dal 24/11/2026.
- Posti, tutor e messaggi sono di esempio.

I file originali restano fuori dal repository, nella cartella `dati-privati` accanto al progetto. Per rigenerare `dati.js` (serve Python con `openpyxl`):

```powershell
python tools\importa-dati.py --elenco "..\dati-privati\elenco-studenti-2026-2027.xlsx" --registro "..\dati-privati\ore_tirocinio_studenti.xlsx" --storico "..\dati-privati\tirocini-svolti-II-anno.xlsx" --terzo "..\dati-privati\tirocini-svolti-III-anno.xlsx"
```

## Provarlo in locale

```bash
python -m http.server 8765
```

Poi apri http://localhost:8765.
