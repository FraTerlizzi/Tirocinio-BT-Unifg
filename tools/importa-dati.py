# Rigenera dati.js (studenti reali della demo) dai file privati, che non entrano mai nel repository.
# I nomi diventano "Cognome N." e le matricole vengono oscurate (es. 6342**).
#
#   I anno   : foglio "I anno" dell'elenco studenti (Nome | Cognome | Matricola | Mail universitaria)
#   II anno  : foglio "II anno" dell'elenco studenti; ore già svolte dal registro (foglio "I anno", per matricola).
#              Ogni "x" nelle colonne con una data (settimane di recupero) aggiunge 42 h, fino a 570 h (monte del I anno);
#              tirocini svolti dal file tirocini-svolti-II-anno.xlsx (per mail)
#   III anno : file tirocini-svolti-III-anno.xlsx (--terzo), dal PDF dei reparti del III anno: Cognome, Nome,
#              Ore III anno (registro), Reparto 1…6 / Ospedale 1…6, Note. Chi ha "Congelamento studi" nelle note è escluso.
#              La matricola, che il PDF non riporta, viene dal foglio "III anno" dell'elenco studenti (Nome | Cognome | Matricola), se presente.
#              Senza --terzo: registro ore (foglio "Terzo Anno": N. | STUDENTE | ORE TIROCINIO), solo cognome e ore.
#
# Serve Python con openpyxl (pip install openpyxl). Uso, dalla cartella del progetto:
#   python tools/importa-dati.py --elenco "..\dati-privati\elenco-studenti-2026-2027.xlsx" ^
#          --registro "C:\percorso\ore_tirocinio_studenti.xlsx" --storico "..\dati-privati\tirocini-svolti-II-anno.xlsx" ^
#          --terzo "..\dati-privati\tirocini-svolti-III-anno.xlsx"
import argparse, json, re
from pathlib import Path
from openpyxl import load_workbook

CITTA = {"barletta": "H1", "andria": "H2", "bisceglie": "H3", "trani": "H4", "canosa": "H5"}
ORE_SETTIMANA_RECUPERO, MONTE_I_ANNO = 42, 570   # 570 - 528 = 42: il registro conta "1 settimana" di debito fino a 42 h


def righe(path, foglio):
    ws = load_workbook(path, read_only=True, data_only=True)[foglio]
    return [["" if v is None else str(v).strip() for v in r] for r in ws.iter_rows(values_only=True)]


def matricola(v):
    return re.sub(r"\.0$", "", str(v or "").strip())


def maschera(m):
    m = matricola(m)
    return "" if not m else m[:4] + "**" if len(m) >= 6 else m[:2] + "**"


def breve(cognome, nome):
    cap = lambda s: re.sub(r"(^|[\s'\-])(\w)", lambda x: x.group(1) + x.group(2).upper(), re.sub(r"\s+", " ", s.strip()).lower())
    return f"{cap(cognome)} {nome.strip()[:1].upper()}."


def chiave(cognome, nome):
    return " ".join(f"{cognome} {nome}".lower().split())


def ore(v):
    v = str(v or "").strip()
    return round(float(v), 1) if re.fullmatch(r"\d+(\.\d+)?", v) else None


def main():
    a = argparse.ArgumentParser(description=__doc__)
    a.add_argument("--elenco", required=True)
    a.add_argument("--registro", required=True)
    a.add_argument("--storico")
    a.add_argument("--terzo")
    a.add_argument("--uscita", default=str(Path(__file__).resolve().parent.parent / "dati.js"))
    p = a.parse_args()

    reg = righe(p.registro, "I anno")
    recuperi = [i for i, x in enumerate(reg[0]) if i > 3 and x]   # colonne con la data di una settimana di recupero

    def ore_con_recupero(r):
        base = ore(r[3])
        if base is None:
            return None
        x = sum(1 for i in recuperi if len(r) > i and r[i].lower() == "x")
        return min(MONTE_I_ANNO, base + ORE_SETTIMANA_RECUPERO * x)

    reg_i = [r for r in reg[1:] if len(r) > 3 and r[1] and not r[0].upper().startswith("TOT")]
    ore_ii = {matricola(r[2]): ore_con_recupero(r) for r in reg_i}
    ore_ii_nome = {chiave(r[0], r[1]): ore_con_recupero(r) for r in reg_i}
    storico = {}
    if p.storico:
        rs = righe(p.storico, "Tirocini svolti")
        h = [x.lower() for x in rs[0]]
        im = h.index("mail universitaria")
        for r in rs[1:]:
            hist = []
            for k in range(1, 16):
                if f"reparto {k}" not in h:
                    break
                rep = r[h.index(f"reparto {k}")]
                osp = r[h.index(f"ospedale {k}")] if f"ospedale {k}" in h else ""
                if rep:
                    hist.append([rep, CITTA.get(osp.lower())])
            if hist:
                storico[r[im].lower()] = hist

    out = []
    for anno, foglio in ((1, "I anno"), (2, "II anno")):
        for r in righe(p.elenco, foglio)[1:]:
            if len(r) < 4 or not r[0] or not r[1]:
                continue
            s = {"n": breve(r[1], r[0]), "m": maschera(r[2]), "anno": anno}
            if anno == 2:
                o = ore_ii.get(matricola(r[2]))
                if o is None:
                    o = ore_ii_nome.get(chiave(r[1], r[0]))
                if o:
                    s["ore"] = o
                if r[3].lower() in storico:
                    s["hist"] = storico[r[3].lower()]
            out.append(s)
    if p.terzo:
        # Il file del III anno non ha la matricola: si prende dal foglio "III anno" dell'elenco, se c'è (per cognome e nome)
        mat_iii = {}
        if "III anno" in load_workbook(p.elenco, read_only=True).sheetnames:
            mat_iii = {chiave(r[1], r[0]): maschera(r[2]) for r in righe(p.elenco, "III anno")[1:] if len(r) > 2 and r[0] and r[1]}
        rs = righe(p.terzo, "Tirocini svolti")
        h = [x.lower() for x in rs[0]]
        c = lambda r, nome: r[h.index(nome)] if nome in h and len(r) > h.index(nome) else ""
        for r in rs[1:]:
            if not c(r, "cognome") or "congelamento" in c(r, "note").lower():
                continue
            s = {"n": breve(c(r, "cognome"), c(r, "nome")) if c(r, "nome") else breve(c(r, "cognome"), "").rstrip(" ."),
                 "m": mat_iii.get(chiave(c(r, "cognome"), c(r, "nome")), ""), "anno": 3}
            o = ore(c(r, "ore iii anno (registro)"))
            if o:
                s["ore"] = o
            hist = [[c(r, f"reparto {k}"), CITTA.get(c(r, f"ospedale {k}").lower())] for k in range(1, 16) if c(r, f"reparto {k}")]
            if hist:
                s["hist"] = hist
            out.append(s)
    else:
        for r in righe(p.registro, "Terzo Anno")[1:]:
            if len(r) < 2 or not r[1]:
                continue
            s = {"n": re.sub(r"\s+", " ", r[1]), "m": "", "anno": 3}   # il registro del III anno ha solo il cognome
            o = ore(r[2] if len(r) > 2 else "")
            if o:
                s["ore"] = o
            out.append(s)

    js = ("// Studenti reali (I, II e III anno). Nomi ridotti a cognome e iniziale, matricole oscurate.\n"
          "// ore = ore già svolte prima del periodo in corso (registro ore); hist = tirocini svolti [reparto, ospedale].\n"
          "// Generato da tools/importa-dati.py: non modificare a mano.\n"
          "window.STUDENTI_REALI = " + json.dumps(out, ensure_ascii=False, separators=(",", ":")) + ";\n")
    Path(p.uscita).write_text(js, encoding="utf-8")
    per = {k: sum(1 for s in out if s["anno"] == k) for k in (1, 2, 3)}
    senza = [s["n"] for s in out if not s["m"]]
    if senza:
        print(f"Attenzione: {len(senza)} studenti senza matricola: " + ", ".join(senza))
    print(f"Scritti {len(out)} studenti in {p.uscita}: I anno {per[1]}, II anno {per[2]}, III anno {per[3]}; "
          f"con ore {sum(1 for s in out if s.get('ore'))}, con storico {sum(1 for s in out if s.get('hist'))}")


if __name__ == "__main__":
    main()
