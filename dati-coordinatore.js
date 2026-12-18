// Dati del coordinatore dall'elenco scritto a mano (dicembre 2026): residenze, criticità e studenti che mancano nei file.
// Non lo genera tools/importa-dati.py: si aggiorna a mano. Le chiavi sono l'anno di corso e il nome come in dati.js
// ("Cognome N."); se due studenti hanno lo stesso nome si aggiunge la matricola oscurata ("Fiorella A.|6344**").
// Le residenze devono essere comuni presenti in COM (index.html), altrimenti la distanza non si calcola.
window.DATI_COORDINATORE = {
  residenze: {
    2: {
      "Albanese F.":"Barletta", "Amorese G.":"Corato", "Barone G.":"Barletta", "Bianchi G.":"Bisceglie", "Bizzoca S.":"Barletta",
      "Bollino M.":"Barletta", "Borraccino L.":"Barletta", "Cafagna P.":"Barletta", "Calabrese S.":"Barletta", "Cammarrota S.":"Andria",
      "Compierchio G.":"Cerignola", "Cristiani D.":"Andria", "Del Popolo Riolo M.":"Bisceglie", "Delcuratolo A.":"Barletta",
      "Di Bitonto S.":"San Ferdinando di Puglia", "Di Pilato G.":"Bisceglie", "Dibenedetto M.":"Barletta", "Dicandia G.":"Andria",
      "Dilillo G.":"Barletta", "Dimalta C.":"Barletta", "Evangelista L.":"Bisceglie", "Evangelista M.":"Barletta", "Fasciano M.":"Barletta",
      "Ferrante V.":"Bisceglie", "Filannino L.":"Barletta", "Fiorella A.|6344**":"Barletta", "Fiorella A.|6342**":"Barletta",
      "Fortunato I.":"Andria", "Fortunato M.":"Andria", "Francavilla C.":"Barletta", "Frisari M.":"Bisceglie", "Garofalo M.":"Barletta",
      "Gissi E.":"Barletta", "Iezza A.":"Canosa di Puglia", "La Notte D.":"Bisceglie", "Lacerenza F.":"Barletta", "Lanotte F.":"Barletta",
      "Laricchia M.":"Bari", "Liso G.":"Andria", "Loprieno G.":"Bisceglie", "Losurdo D.":"Bisceglie", "Marcello A.":"Barletta",
      "Matera A.":"Andria", "Matera L.":"Andria", "Mezzina N.":"Bari", "Minerva G.":"Canosa di Puglia", "Montingelli M.":"Barletta",
      "Paparella G.":"Barletta", "Papeo D.":"Barletta", "Papeo M.":"Barletta", "Paradiso G.":"Andria", "Pasquale N.":"Bisceglie",
      "Petruzzella D.":"Andria", "Piazzolla D.":"Barletta", "Pinto D.":"Barletta", "Pistillo G.":"Andria", "Pomo F.":"Trani",
      "Porcella S.":"Barletta", "Ricco L.":"Barletta", "Rizzi F.":"Barletta", "Rizzi V.":"Barletta", "Rubano M.":"Foggia",
      "Rubino D.":"Barletta", "Salvatore R.":"Bari", "Salvemini A.":"Barletta", "Sarcinelli S.":"Barletta", "Sasso L.":"Trinitapoli",
      "Sciascia R.":"Barletta", "Spera G.":"Barletta", "Spera M.":"Barletta", "Spiriticchio S.":"Andria", "Storelli N.":"Bisceglie",
      "Tirotirro S.":"Margherita di Savoia", "Todisco M.":"Barletta", "Troia S.":"Andria", "Vero V.":"Bari", "Vitobello A.":"Barletta",
      "Zagaria A.":"Barletta"
    },
    3: {
      "Alfarano R.":"Barletta", "Amato M.":"Molfetta", "Annoscia A.":"Bitonto", "Antonucci G.":"Barletta", "Balestrucci G.":"Barletta",
      "Berardino G.":"Andria", "Binetti F.":"Barletta", "Bulzis A.":"Corato", "Buoninfante":"Bisceglie", "Cafagna R.":"Barletta",
      "Caggianelli M.":"Bisceglie", "Calefato F.":"Bisceglie", "Cappelluti A.":"Molfetta", "Capuano R.":"Barletta", "Caputo A.":"Andria",
      "Caputo E.":"Barletta", "Carpini D.":"Andria", "Cascella F.":"Barletta", "Cassatella A.":"Andria", "Centrone G.":"Trani",
      "Ciciriello G.":"Andria", "Cicolella R.":"Barletta", "Corcella G.":"Barletta", "Dambra S.":"Barletta", "De Nigris S.":"Canosa di Puglia",
      "De Vitti M.":"Canosa di Puglia", "Debenedetto E.":"Barletta", "Decorato N.":"Barletta", "Dell'Orco F.":"Bisceglie",
      "Dicera I.":"Barletta", "Di Leo I.":"Andria", "Di Pierro S.":"Bisceglie", "Di Reda D.":"Bisceglie", "Di Terlizzi M.":"Bisceglie",
      "Diaferia M.":"Corato", "Dibari V.":"Barletta", "Dibenedetto S.":"Barletta", "Dibitonto F.":"Bisceglie", "Dibitonto C.":"Barletta",
      "Digaeta V.":"Barletta", "D'Introno F.":"Corato", "Diviccaro A.":"Barletta", "Doronzo F.":"Barletta", "Ferreri I.":"Barletta",
      "Fornelli A.":"Corato", "Francavilla G.":"Barletta", "Fuzio C.":"Andria", "Gaudiano R.":"Andria", "Gemiti A.":"Andria",
      "Gisondi M.":"Bisceglie", "Grasso R.":"Barletta", "Iodice D.":"Barletta", "Lafiandra V.":"Trani", "Lattanzio M.":"Barletta",
      "Leone L.":"Barletta", "Lombardi M.":"Canosa di Puglia", "Lombardi R.":"Canosa di Puglia", "Lombardi F.":"Barletta",
      "Lorusso L.":"Barletta", "Luce S.":"Barletta", "Maffione V.":"Barletta", "Mascolo A.":"Barletta", "Mastrapasqua M.":"Bisceglie",
      "Metta M.":"Bisceglie", "Miceli A.":"Corato", "Mongelli C.":"Molfetta", "Montanaro M.":"Barletta", "Morgigno A.":"Barletta",
      "Muti P.":"Bisceglie", "Novelli S.":"Andria", "Palmitessa A.":"Barletta", "Parenza A.":"Andria", "Petrignani F.":"Molfetta",
      "Piergiovanni C.":"Bisceglie", "Piscardi L.":"Andria", "Porcelli C.":"Barletta", "Preziosa G.":"Bisceglie", "Puscasu R.":"Barletta",
      "Rizzitelli M.":"Barletta", "Rizzi A.":"Barletta", "Roggio M.":"Barletta", "Santeramo S.":"Barletta", "Sarcinelli I.":"Barletta",
      "Scardigno A.":"Bisceglie", "Scatigno D.":"Barletta", "Sciacqua L.":"Bisceglie", "Scommegna G.":"Barletta", "Sinisi M.":"Andria",
      "Soldani G.":"Barletta", "Soricaro A.":"Barletta", "Speranza S.":"Canosa di Puglia", "Strignano S.":"Barletta", "Tatoli G.":"Bisceglie",
      "Todisco D.":"Bisceglie", "Torelli M.":"Trani", "Vassalli S.":"Canosa di Puglia", "Vivo A.":"Andria", "Zampogna V.":"Andria"
    }
  },
  // Correzioni del cognome rispetto al PDF dei reparti
  nomi: {3: {"Dibitonto F.":"Di Bitetto F."}},
  // Criticità: pallino arancione prima del nome. Il testo si vede passando sul pallino e nella scheda dello studente.
  criticita: {
    2: {
      // Fiorella A.L. del foglio: la prima delle due Fiorella del II anno in ordine alfabetico (matricola 6344**)
      "Fiorella A.|6344**":"Situazione particolare"
    },
    3: {
      "Cicolella R.":"Fuori corso: fermo ai reparti del II anno, deve fare tutto il III anno",
      "Buoninfante":"Fuori corso: ha fatto un solo reparto del III anno"
    }
  },
  // In Erasmus: non vengono assegnati e non hanno presenze nel periodo. Valore = sede (qui non indicata)
  erasmus: {2: {"Mezzina N.":"sede non indicata"}},
  // Studenti nell'elenco del coordinatore che mancano nei file: senza nome, matricola e tirocini svolti, da completare
  aggiunti: [
    {n:"Caputo", anno:2, com:"Barletta", crit:"Da aggiungere: mancano nome, matricola e tirocini svolti"},
    {n:"Cardone", anno:2, com:"Barletta", crit:"Da aggiungere: mancano nome, matricola e tirocini svolti"},
    {n:"Drago", anno:2, com:"Barletta", crit:"Da aggiungere: mancano nome, matricola e tirocini svolti"},
    {n:"Luzzi", anno:2, com:"Andria", crit:"Da aggiungere: mancano nome, matricola e tirocini svolti"},
    {n:"Mosti", anno:2, com:"Barletta", crit:"Da aggiungere: mancano nome, matricola e tirocini svolti"},
    {n:"Marrone", anno:2, com:"Barletta", crit:"Da aggiungere: mancano nome, matricola e tirocini svolti"},
    {n:"Spinazzola", anno:2, com:"Barletta", crit:"Da aggiungere: mancano nome, matricola e tirocini svolti"},
    {n:"Borraccino", anno:2, com:"Barletta", crit:"Da aggiungere: secondo Borraccino del II anno; mancano nome, matricola e tirocini svolti"},
    {n:"Caputelli", anno:2, com:"Barletta", crit:"Fuori corso. Da aggiungere: mancano nome, matricola e tirocini svolti"}
  ]
};
