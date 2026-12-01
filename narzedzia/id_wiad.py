#!/usr/bin/env python3
"""Krótkie numery wiadomości do właściciela, np. K14 — żeby mógł odpisać „14.2 tak” zamiast przepisywać pytanie.
  id_wiad.py nowe K "krótki opis"   → wypisuje kolejny numer (K15) i zapisuje, czego dotyczy
  id_wiad.py pokaz K14              → czego dotyczyła wiadomość
Litera = temat (dowolna, np. K = projekt główny, D = dom). Numer ZAWSZE z tego skryptu, nigdy z głowy."""
import json
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ustawienia import DANE  # noqa: E402

P = DANE / "id-wiadomosci.json"
d = json.loads(P.read_text(encoding="utf-8")) if P.exists() else {"licz": {}, "wpisy": {}}
if len(sys.argv) >= 3 and sys.argv[1] == "nowe":
    lit = sys.argv[2].upper()[:1]
    d["licz"][lit] = d["licz"].get(lit, 0) + 1
    i = f"{lit}{d['licz'][lit]}"
    d["wpisy"][i] = {"t": time.strftime("%Y-%m-%d %H:%M"), "opis": " ".join(sys.argv[3:])}
    P.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
    print(i)
elif len(sys.argv) >= 3 and sys.argv[1] == "pokaz":
    i = sys.argv[2].upper().split(".")[0]
    print(i, d["wpisy"].get(i, "nie znam tego numeru"))
else:
    print(__doc__)
