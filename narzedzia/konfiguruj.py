#!/usr/bin/env python3
"""Konfigurator Syntia Starter — pytania w konsoli zamiast ręcznej edycji plików.

Pyta o imię asystentki, Twoje imię i token bota z @BotFather, sprawdza token w Telegramie,
paruje Cię z botem (piszesz do niego jedną wiadomość) i instaluje wtyczkę Telegram do Claude Code.
Zapisuje: config.env (repo), ~/.claude/channels/telegram/.env (token, chmod 600) i access.json (tylko Ty).
Uruchamia go instaluj.sh; możesz też sam: python3 narzedzia/konfiguruj.py"""
import getpass
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

R = Path(__file__).resolve().parent.parent
CFG = R / "config.env"
TG = Path(os.environ.get("TELEGRAM_STATE_DIR") or Path(os.environ.get("CLAUDE_CONFIG_DIR") or Path.home() / ".claude") / "channels" / "telegram")


def pytaj(pytanie: str, domyslnie: str = "") -> str:
    try:
        odp = input(f"  {pytanie}" + (f" [{domyslnie}]" if domyslnie else "") + ": ").strip()
    except EOFError:
        odp = ""
    return odp or domyslnie


def api(token: str, metoda: str, **par) -> dict:
    url = f"https://api.telegram.org/bot{token}/{metoda}"
    dane = json.dumps(par).encode() if par else None
    req = urllib.request.Request(url, data=dane, headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=40) as r:
            return json.loads(r.read())
    except urllib.error.HTTPError as e:
        return json.loads(e.read() or b"{}")
    except OSError as e:
        return {"ok": False, "description": str(e)}


def zapisz_config(imie: str, wlasciciel: str, czat: str) -> None:
    tekst = (R / "config.env.example").read_text(encoding="utf-8")
    zmiany = {"ASYSTENTKA_IMIE": imie, "WLASCICIEL_IMIE": wlasciciel,
              "ASYSTENTKA_DOM": str(Path.home() / "asystentka"), "TELEGRAM_CZAT_ID": czat}
    for k, v in zmiany.items():
        tekst = re.sub(rf"^{k}=.*$", f"{k}={v}", tekst, flags=re.M)
    CFG.write_text(tekst, encoding="utf-8")


def token_bota() -> tuple:
    print("\n  Bot na Telegramie: napisz do @BotFather → /newbot → nazwa i login bota → skopiuj token.")
    while True:
        try:
            t = getpass.getpass("  Wklej token bota (nie będzie widoczny, Enter = pomiń): ").strip()
        except EOFError:
            t = ""
        if not t:
            return "", ""
        if not re.fullmatch(r"\d{6,12}:[A-Za-z0-9_-]{30,}", t):
            print("  ✗ To nie wygląda na token (ma postać 123456789:AA...). Spróbuj jeszcze raz.")
            continue
        r = api(t, "getMe")
        if r.get("ok"):
            login = r["result"]["username"]
            print(f"  ✓ Bot @{login} działa.")
            return t, login
        print(f"  ✗ Telegram nie przyjął tokenu ({r.get('description', 'brak odpowiedzi')}). Sprawdź i wklej ponownie.")


def paruj(token: str, login: str) -> str:
    """Pierwsza prywatna wiadomość do bota = właściciel (z potwierdzeniem w konsoli)."""
    stare = api(token, "getUpdates", timeout=0).get("result", [])
    offset = (stare[-1]["update_id"] + 1) if stare else 0
    print(f"\n  Parowanie: otwórz w Telegramie @{login} i napisz do niego cokolwiek (np. „cześć”). Czekam do 5 minut…")
    koniec = time.time() + 300
    while time.time() < koniec:
        for u in api(token, "getUpdates", offset=offset, timeout=25).get("result", []):
            offset = u["update_id"] + 1
            m = u.get("message") or {}
            if (m.get("chat") or {}).get("type") != "private":
                continue
            kto = m["from"]
            opis = " ".join(x for x in (kto.get("first_name"), kto.get("last_name")) if x) + (f" (@{kto['username']})" if kto.get("username") else "")
            if pytaj(f"Wiadomość od: {opis}. To Ty? (t/n)", "t").lower().startswith("t"):
                api(token, "getUpdates", offset=offset, timeout=0)  # oznacz jako przeczytane
                api(token, "sendMessage", chat_id=m["chat"]["id"], text="Sparowane ✓ Tylko Ty możesz do mnie pisać. Za chwilę się przedstawię.")
                return str(kto["id"])
            print("  Pomijam. Napisz do bota ze swojego konta.")
    print("  ✗ Nie dostałam wiadomości. Sparujesz się później: INSTALL.md, krok 6.")
    return ""


def zapisz_telegram(token: str, wlasciciel_id: str) -> None:
    TG.mkdir(parents=True, exist_ok=True)
    env = TG / ".env"
    env.write_text(f"TELEGRAM_BOT_TOKEN={token}\n", encoding="utf-8")
    env.chmod(0o600)
    p = TG / "access.json"
    d = json.loads(p.read_text()) if p.exists() else {"dmPolicy": "pairing", "allowFrom": [], "groups": {}, "pending": {}}
    if wlasciciel_id:
        d["dmPolicy"] = "allowlist"
        d["allowFrom"] = sorted(set(d.get("allowFrom", [])) | {wlasciciel_id})
    p.write_text(json.dumps(d, indent=2), encoding="utf-8")
    print(f"  ✓ token zapisany w {env} (tylko do odczytu dla Ciebie)" + (", dostęp tylko dla Ciebie" if wlasciciel_id else ""))


def wtyczka() -> None:
    kroki = [["claude", "plugin", "marketplace", "add", "anthropics/claude-plugins-official"],
             ["claude", "plugin", "marketplace", "update", "claude-plugins-official"],
             ["claude", "plugin", "install", "telegram@claude-plugins-official"]]
    for k in kroki:
        try:
            r = subprocess.run(k, capture_output=True, text=True, timeout=180)
        except (OSError, subprocess.TimeoutExpired):
            r = None
    lista = subprocess.run(["claude", "plugin", "list"], capture_output=True, text=True, timeout=60).stdout if r else ""
    if r and "telegram@claude-plugins-official" in lista:
        print("  ✓ wtyczka Telegram zainstalowana w Claude Code")
        subprocess.run(["python3", str(R / "narzedzia" / "telegram_watek.py")], timeout=30)
    else:
        print("  ! Nie udało się zainstalować wtyczki automatycznie. Zrób to w Claude Code: /plugin install telegram@claude-plugins-official")


def main() -> None:
    if not sys.stdin.isatty():
        print("Konfigurator potrzebuje konsoli (pytania). Uruchom: python3 narzedzia/konfiguruj.py"); sys.exit(1)
    print("Kilka pytań (Enter = wartość w nawiasie):")
    imie = pytaj("Jak ma mieć na imię asystentka?", "Syntia")
    wlasciciel = pytaj("Jak ma się do Ciebie zwracać?", "Szef")
    token, login = token_bota()
    czat = paruj(token, login) if token else ""
    zapisz_config(imie, wlasciciel, czat)
    print(f"  ✓ zapisane w {CFG}")
    if token:
        zapisz_telegram(token, czat)
        wtyczka()


if __name__ == "__main__":
    main()
