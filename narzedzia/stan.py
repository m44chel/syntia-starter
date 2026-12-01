#!/usr/bin/env python3
"""„Czy wszystko żyje?” — jedno polecenie, kilka ptaszków.

  python3 ~/syntia-starter/narzedzia/stan.py          # szybko (bez pytania Kontry)
  python3 ~/syntia-starter/narzedzia/stan.py --kontra  # dodatkowo krótkie pytanie do Kontry (zużywa 1 zapytanie)"""
import json
import os
import re
import shlex
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ustawienia import DANE, DOM, U  # noqa: E402

TG = Path(os.environ.get("CLAUDE_CONFIG_DIR") or Path.home() / ".claude") / "channels" / "telegram"
wyniki = []


def punkt(ok: bool, co: str, rada: str = "") -> None:
    wyniki.append(ok)
    print(("  ✅ " if ok else "  ❌ ") + co + ("" if ok or not rada else f"\n       → {rada}"))


def sprawdz() -> None:
    s = U.get("TMUX_SESJA", "asystentka")
    punkt(subprocess.run(["tmux", "has-session", "-t", s], capture_output=True).returncode == 0,
          f"asystentka działa (tmux „{s}”)", "bash ~/syntia-starter/narzedzia/start.sh")

    token = ""
    env = TG / ".env"
    if env.exists():
        m = re.search(r"^TELEGRAM_BOT_TOKEN=(.+)$", env.read_text(), re.M)
        token = m.group(1).strip() if m else ""
    bot = ""
    if token:
        try:
            with urllib.request.urlopen(f"https://api.telegram.org/bot{token}/getMe", timeout=15) as r:
                bot = json.loads(r.read())["result"]["username"]
        except Exception:  # noqa: BLE001
            pass
    punkt(bool(bot), f"bot Telegram @{bot} odpowiada" if bot else "bot Telegram", "uruchom ponownie: bash ~/syntia-starter/narzedzia/instaluj.sh")
    try:
        allow = json.loads((TG / "access.json").read_text()).get("allowFrom", [])
    except (OSError, ValueError):
        allow = []
    punkt(bool(allow), "sparowany z Tobą (tylko Ty możesz pisać)", "INSTALL.md → „Gdy coś nie działa”, parowanie")

    cron = subprocess.run(["crontab", "-l"], capture_output=True, text=True).stdout
    punkt(cron.count("# syntia-starter") >= 3, "automaty w crontabie (Sekretarz, porządki, wypominki)", "bash ~/syntia-starter/narzedzia/instaluj.sh")
    log = DANE / "sekretarz.log"
    if not log.exists() and "obietnice.py przypomnij" in cron:
        punkt(True, "Sekretarz zaplanowany (pierwsze uruchomienie w ciągu 10 min)")
    else:
        swiezy = log.exists() and time.time() - log.stat().st_mtime < 30 * 60
        punkt(swiezy, "Sekretarz chodzi (ostatnio w ciągu 30 min)", f"sprawdź {log} i czy działa usługa cron")

    pam = DOM / "pamiec"
    brak = [f for f in ("decyzje.md", "LEKCJE.md", "STAN.md") if not (pam / f).exists()]
    punkt(not brak, "pamięć na miejscu (decyzje, lekcje, stan)", f"brakuje: {', '.join(brak)} — uruchom instalator")

    wyp = pam / "WYPOMINKI.md"
    tekst = wyp.read_text(encoding="utf-8") if wyp.exists() else ""
    if "NIE działała" in tekst:
        punkt(False, "ostatnie wypominki Kontry", "Kontra nie odpowiedziała w nocy — zaloguj ją ponownie: bash ~/syntia-starter/narzedzia/prowadz.sh")
    else:
        punkt(True, "wypominki Kontry bez błędów" + ("" if "(" in tekst.split("\n")[0] else " (jeszcze nie było pierwszych)"))

    kcmd = shlex.split(U.get("KONTRA_CMD") or "agy -p")
    if "--kontra" in sys.argv:
        try:
            r = subprocess.run(kcmd + ["Odpowiedz jednym słowem: OK"], capture_output=True, text=True, timeout=120, stdin=subprocess.DEVNULL)
            ok = r.returncode == 0 and bool(r.stdout.strip())
        except (OSError, subprocess.TimeoutExpired):
            ok = False
        punkt(ok, "Kontra odpowiada", f"zaloguj: {kcmd[0]}")
    else:
        from shutil import which
        punkt(bool(which(kcmd[0])), f"Kontra zainstalowana ({kcmd[0]}); test na żywo: stan.py --kontra", "curl -fsSL https://antigravity.google/cli/install.sh | bash")


if __name__ == "__main__":
    print("Czy wszystko żyje?")
    sprawdz()
    print("\n" + ("✅ Wszystko działa." if all(wyniki) else f"Do poprawy: {wyniki.count(False)} (podpowiedzi wyżej)."))
    sys.exit(0 if all(wyniki) else 1)
