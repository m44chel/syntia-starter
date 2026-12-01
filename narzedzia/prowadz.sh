#!/bin/bash
# Przewodnik po ostatnich krokach: logowanie Claude → logowanie Kontry (Antigravity) i test → start → „czy wszystko żyje?”.
# Uruchamia go instaluj.sh na końcu (w konsoli). Możesz też sam: bash ~/syntia-starter/narzedzia/prowadz.sh
R="$(cd "$(dirname "$0")/.." && pwd)"; export R; set -a; . "$R/config.env"; set +a
G=$'\e[1;32m'; Y=$'\e[1;33m'; N=$'\e[0m'
czekaj() { read -r -p "  ${Y}$1 — naciśnij Enter${N} " _ </dev/tty; }

ustaw_typ() {
  python3 - "$HOME/.gemini/settings.json" <<'PY'
import json, sys, pathlib
p = pathlib.Path(sys.argv[1]); d = json.loads(p.read_text()) if p.exists() and p.read_text().strip() else {}
d.setdefault("security", {}).setdefault("auth", {})["selectedType"] = "gemini-api-key"
p.write_text(json.dumps(d, indent=2))
PY
}
klucz_gemini() {
  echo "  Wejdź na https://aistudio.google.com/app/apikey (zalogowany kontem Google) → „Create API key” → skopiuj."
  read -r -s -p "  Wklej klucz (nie będzie widoczny): " K </dev/tty; echo
  [ -z "$K" ] && return 1
  mkdir -p "$HOME/.gemini" && printf 'GEMINI_API_KEY=%s\n' "$K" > "$HOME/.gemini/.env" && chmod 600 "$HOME/.gemini/.env"
  ustaw_typ
  echo "  ✓ klucz zapisany w ~/.gemini/.env (tylko dla Ciebie)"
}
wyslij_tg() {  # link logowania także na Telegram (konsola Proxmoxa/SSH potrafi łamać długie linki)
  python3 - "$1" <<'PY'
import json, os, re, sys, urllib.request
from pathlib import Path
env = Path.home() / ".claude/channels/telegram/.env"
cfg = Path(os.environ.get("R", "")) / "config.env"
czat = os.environ.get("TELEGRAM_CZAT_ID", "").strip()
m = re.search(r"^TELEGRAM_BOT_TOKEN=(.+)$", env.read_text(), re.M) if env.exists() else None
if m and czat:
    dane = json.dumps({"chat_id": czat, "text": "Link do logowania (otwórz, zaloguj się, skopiuj kod do konsoli):\n" + sys.argv[1]}).encode()
    try:
        urllib.request.urlopen(urllib.request.Request(f"https://api.telegram.org/bot{m.group(1).strip()}/sendMessage", data=dane,
                               headers={"Content-Type": "application/json"}), timeout=15)
        print("  ✓ link wysłałam Ci też na Telegram")
    except OSError:
        pass
PY
}
wytnij_link() {  # pełny link z ekranu okna (TUI łamie go na kilka linijek z ramką) — skleja kolejne linijki
  python3 -c '
import re, sys
linie = sys.stdin.read().split("\n")
for i, l in enumerate(linie):
    m = re.search(r"https://\S*(oauth|authorize|accounts\.google|claude\.ai|console\.anthropic)\S*", l)
    if not m:
        continue
    url = l[m.start():].strip().split()[0]
    for n in linie[i + 1:]:
        n = n.strip().strip("│|").strip()
        if n and re.fullmatch(r"[A-Za-z0-9%&=._~:/?+#\-]+", n):
            url += n
        else:
            break
    print(url)
    break
'
}
logowanie_w_tmux() {  # $1 nazwa, $2 katalog, $3 plik, który powstaje po zalogowaniu, $4.. polecenie
  # link logowania łapię przez cały czas i wysyłam na Telegram; po zalogowaniu sama zamykam okno i wracam do instalatora
  NAZWA=$1; KAT=$2; GOTOWE=$3; shift 3
  START=$(date +%s)
  tmux kill-session -t "$NAZWA" 2>/dev/null
  tmux new -d -s "$NAZWA" -x 250 -y 50 -c "$KAT" "$@"
  (
    WYSLANY=""
    for i in $(seq 1 900); do
      tmux has-session -t "$NAZWA" 2>/dev/null || exit 0
      if [ -z "$WYSLANY" ]; then
        URL=$(tmux capture-pane -p -J -t "$NAZWA" 2>/dev/null | wytnij_link)
        [ -n "$URL" ] && { wyslij_tg "$URL" >/dev/null; WYSLANY=1; }
      fi
      if [ -s "$GOTOWE" ] && [ "$(stat -c %Y "$GOTOWE")" -ge "$START" ]; then
        tmux display-message -t "$NAZWA" "✓ Zalogowano — wracam do instalatora" 2>/dev/null
        sleep 3; tmux kill-session -t "$NAZWA" 2>/dev/null; exit 0
      fi
      sleep 1
    done
  ) &
  OBSERWATOR=$!
  # po „su - użytkownik” terminal należy do roota i tmux odmawia („can't use /dev/tty”) — script daje własny terminal
  tmux attach -t "$NAZWA" 2>/dev/null || script -qc "tmux attach -t $NAZWA" /dev/null
  kill "$OBSERWATOR" 2>/dev/null
  tmux kill-session -t "$NAZWA" 2>/dev/null
}
zaufaj_katalogowi() {  # żeby Claude nie pytał „Do you trust this folder?” o katalog asystentki
  python3 - "$HOME/.claude.json" "$ASYSTENTKA_DOM" <<'PY'
import json, sys, pathlib
p = pathlib.Path(sys.argv[1]); d = json.loads(p.read_text()) if p.exists() and p.read_text().strip() else {}
d.setdefault("projects", {}).setdefault(sys.argv[2], {})["hasTrustDialogAccepted"] = True
p.write_text(json.dumps(d, indent=2))
PY
}
logowanie_agy() {
  echo "  Kontra działa na Antigravity CLI. Zaloguj się kontem Google z subskrypcją (Google AI Pro)."
  echo "  Pokaże się okno z linkiem — wyślę Ci go też na Telegram (w konsoli linki się łamią)."
  echo "  Otwórz link, zaloguj się, skopiuj kod i wklej go w oknie. Po zalogowaniu okno samo się zamknie."
  czekaj "Gotowy"
  logowanie_w_tmux kontra-login "$HOME" "$HOME/.gemini/antigravity-cli/antigravity-oauth-token" agy
}
logowanie_gemini() {
  if [ "$(echo "$KONTRA_CMD" | cut -d' ' -f1)" = agy ]; then
    logowanie_agy
  else
    klucz_gemini
  fi
}

# starsza konfiguracja (gemini -p bez klucza) → Antigravity, jeśli jest zainstalowany
if command -v agy >/dev/null && [ "$(echo "$KONTRA_CMD" | cut -d' ' -f1)" = gemini ] && [ ! -s "$HOME/.gemini/.env" ]; then
  KONTRA_CMD="agy --sandbox --output-format text --disable-slash-commands --print-timeout 300s -p"
  sed -i "s|^KONTRA_CMD=.*|KONTRA_CMD=\"$KONTRA_CMD\"|" "$R/config.env"
fi

echo; echo "${G}Krok A — logowanie Claude (główna AI)${N}"
if [ -s "$HOME/.claude/.credentials.json" ]; then
  echo "  ✓ Claude już zalogowany"
else
  echo "  Otworzy się Claude Code. Wybierz logowanie kontem Claude (subskrypcja Pro/Max). Link wyślę Ci też na Telegram."
  echo "  Otwórz go, zaloguj się, wklej kod w oknie. Po zalogowaniu okno samo się zamknie i pójdziemy dalej."
  czekaj "Gotowy"
  zaufaj_katalogowi
  logowanie_w_tmux claude-login "$ASYSTENTKA_DOM" "$HOME/.claude/.credentials.json" claude
fi

echo; echo "${G}Krok B — druga AI (Kontra)${N}"
if [ -s "$HOME/.gemini/antigravity-cli/antigravity-oauth-token" ] || [ -s "$HOME/.gemini/oauth_creds.json" ] || { [ -s "$HOME/.gemini/.env" ] && [ "$(echo "$KONTRA_CMD" | cut -d' ' -f1)" = gemini ]; }; then
  echo "  ✓ Kontra już zalogowana"
  [ -s "$HOME/.gemini/.env" ] && [ ! -s "$HOME/.gemini/oauth_creds.json" ] && ustaw_typ
else
  logowanie_gemini
fi
for proba in 1 2 3; do
  echo "  Test Kontry: daję jej do oceny przykładową notatkę (tak będzie sprawdzać asystentkę)…"
  printf 'Plan na jutro: o 9:00 wysłać klientowi fakturę i przypomnieć o płatności. Termin płatności 7 dni.\n' > "$ASYSTENTKA_DOM/dane/test-kontry.txt"
  if python3 "$R/narzedzia/kontra.py" sprawdz "$ASYSTENTKA_DOM/dane/test-kontry.txt" "krótki plan dnia (test)" | head -4; [ "${PIPESTATUS[0]}" = 0 ]; then
    echo "  ${G}✓ Kontra działa${N}"; break
  fi
  [ $proba = 3 ] && { echo "  Kontra dalej nie odpowiada. Dokończ resztę, a Kontrę napraw później (INSTALL.md, krok 2)."; break; }
  echo "  Kontra nie odpowiedziała — zalogujmy ją jeszcze raz."
  logowanie_gemini
done

echo; echo "${G}Krok C — start${N}"
bash "$R/narzedzia/start.sh"
sleep 15
python3 "$R/narzedzia/stan.py"
echo
echo "${G}Za chwilę asystentka napisze do Ciebie na Telegramie: przedstawi się i pokaże, jak Kontra sprawdza jej pracę.${N}"
echo "Podgląd asystentki: tmux attach -t $TMUX_SESJA (odłączasz: Ctrl+B, potem D)."
