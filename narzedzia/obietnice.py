#!/usr/bin/env python3
"""Obietnice z terminem — trwała lista tego, co asystentka komuś obiecała („sprawdzę jutro o 9”).

Dlaczego: Claude Code zapomina obietnice po restarcie sesji. Ten plik przetrwa wszystko, a Sekretarz
(cron co 10 min) przypomina asystentce o zaległych, wpisując wiadomość do jej sesji tmux.

  obietnice.py dodaj "2026-12-24 18:00" "Złożyć życzenia mamie" [szczegóły]
  obietnice.py zrobione <id>
  obietnice.py lista
  obietnice.py kontekst      # dla hooka UserPromptSubmit: zaległe i bliskie (≤3 h) do kontekstu rozmowy
  obietnice.py przypomnij    # z timera (Sekretarz): zaległe → wiadomość do sesji tmux
"""
import fcntl
import json
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ustawienia import DANE, U  # noqa: E402

PLIK = DANE / "obietnice.json"
PONOW_CO = 3 * 3600
SKRYPT = Path(__file__).resolve()


class _Blokada:
    """Blokada pliku na czas czytaj→zmień→zapisz (Sekretarz i asystentka mogą pisać jednocześnie)."""
    def __enter__(self):
        self.f = open(str(PLIK) + ".lock", "w"); fcntl.flock(self.f, fcntl.LOCK_EX); return self
    def __exit__(self, *a):
        fcntl.flock(self.f, fcntl.LOCK_UN); self.f.close()


def _czytaj() -> list:
    try:
        return json.loads(PLIK.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return []


def _zapisz(z: list) -> None:
    tmp = PLIK.with_suffix(".tmp")
    tmp.write_text(json.dumps(z, ensure_ascii=False, indent=1), encoding="utf-8")
    tmp.replace(PLIK)


def _ts(termin: str) -> float:
    """Termin → sekundy; zły format (ręcznie zepsuty plik) = daleka przyszłość, żeby nic nie padało."""
    try:
        return datetime.strptime(termin, "%Y-%m-%d %H:%M").timestamp()
    except (ValueError, TypeError):
        return float("inf")


def dodaj(termin: str, co: str, szczegoly: str = "") -> int:
    datetime.strptime(termin, "%Y-%m-%d %H:%M")  # zły format → błąd od razu, przy dodawaniu
    with _Blokada():
        z = _czytaj()
        nid = max([x["id"] for x in z] + [0]) + 1
        z.append({"id": nid, "termin": termin, "co": co, "szczegoly": szczegoly, "status": "otwarte",
                  "dodano": time.strftime("%Y-%m-%d %H:%M"), "przypomniano": 0})
        _zapisz(z)
    return nid


def zrobione(nid) -> bool:
    with _Blokada():
        z = _czytaj()
        traf = [x for x in z if x["id"] == int(nid)]
        for x in traf:
            x["status"], x["zamknieto"] = "zrobione", time.strftime("%Y-%m-%d %H:%M")
        if traf:
            _zapisz(z)
    return bool(traf)


def lista() -> list:
    return [x for x in _czytaj() if x["status"] == "otwarte"]


def kontekst() -> None:
    teraz = time.time()
    zal = [x for x in lista() if _ts(x["termin"]) <= teraz]
    blisko = [x for x in lista() if 0 < _ts(x["termin"]) - teraz <= 3 * 3600]
    if not zal and not blisko:
        return
    linie = ["[Sekretarz] Twoje obietnice:"]
    linie += [f"  ZALEGŁE #{x['id']} {x['termin']} — {x['co']}" for x in zal[:8]]
    linie += [f"  wkrótce #{x['id']} {x['termin']} — {x['co']}" for x in blisko[:5]]
    linie.append(f"  (zamknij: python3 {SKRYPT} zrobione <id>)")
    print("\n".join(linie))


def _do_sesji(tekst: str) -> bool:
    s = U["TMUX_SESJA"]
    if subprocess.run(["tmux", "has-session", "-t", s], capture_output=True).returncode:
        return False
    subprocess.run(["tmux", "send-keys", "-t", s, "-l", tekst], check=False)
    time.sleep(1)
    subprocess.run(["tmux", "send-keys", "-t", s, "Enter"], check=False)
    return True


def przypomnij() -> None:
    teraz = time.time()
    with _Blokada():
        z = _czytaj()
        teraz_lista = []
        for x in z:
            if x["status"] == "otwarte" and _ts(x["termin"]) <= teraz and teraz - x.get("przypomniano", 0) >= PONOW_CO:
                teraz_lista.append(x)
                x["przypomniano"] = teraz
        if teraz_lista:
            _przypomnij_w_sesji(teraz_lista)
            _zapisz(z)
    print("przypomniane:", [x["id"] for x in teraz_lista if x["przypomniano"]])


def _przypomnij_w_sesji(teraz_lista: list) -> None:
    if teraz_lista:
        tekst = ("[Sekretarz] Minął termin obietnicy: " + " | ".join(f"#{x['id']} {x['co']}" for x in teraz_lista)
                 + f". Zrób to teraz albo, jeśli nieaktualne, zamknij: python3 {SKRYPT} zrobione <id> "
                 "(i dodaj nowy termin, jeśli przesuwasz). Właścicielowi pisz tylko, jeśli coś go dotyczy.")
        if not _do_sesji(tekst):
            print("brak sesji tmux — przypomnę przy następnym uruchomieniu")
            for x in teraz_lista:
                x["przypomniano"] = 0


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["dodaj"] and len(a) >= 3:
        print("dodano #%d" % dodaj(a[1], a[2], a[3] if len(a) > 3 else ""))
    elif a[:1] == ["zrobione"] and len(a) == 2:
        if zrobione(a[1]):
            print("ok")
        else:
            print(f"nie ma obietnicy #{a[1]}"); sys.exit(1)
    elif a[:1] == ["kontekst"]:
        kontekst()
    elif a[:1] == ["przypomnij"]:
        przypomnij()
    else:
        for x in lista():
            print(f"#{x['id']} {x['termin']}  {x['co']}")
