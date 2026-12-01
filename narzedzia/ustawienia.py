"""Wspólne ustawienia narzędzi Syntia Starter: czyta config.env z katalogu repo (KLUCZ=WARTOŚĆ)."""
import os
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent


def wczytaj() -> dict:
    u = {"ASYSTENTKA_IMIE": "Syntia", "WLASCICIEL_IMIE": "Szef", "ASYSTENTKA_DOM": str(REPO),
         "TMUX_SESJA": "asystentka", "TELEGRAM_CZAT_ID": "", "TELEGRAM_TOKEN_PLIK": "", "TZ": "Europe/Warsaw"}
    plik = REPO / "config.env"
    if plik.exists():
        for linia in plik.read_text(encoding="utf-8").splitlines():
            linia = linia.strip()
            if linia and not linia.startswith("#") and "=" in linia:
                k, v = linia.split("=", 1)
                u[k.strip()] = v.strip().strip('"').strip("'")
    for k in list(u):
        u[k] = os.environ.get(k, u[k])
    return u


U = wczytaj()
DOM = Path(U["ASYSTENTKA_DOM"]).expanduser()
DANE = DOM / "dane"
DANE.mkdir(parents=True, exist_ok=True)
