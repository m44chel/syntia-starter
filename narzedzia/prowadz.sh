#!/bin/bash
# Przewodnik po ostatnich krokach: logowanie Gemini → test Kontry → logowanie Claude → start → „czy wszystko żyje?”.
# Uruchamia go instaluj.sh na końcu (w konsoli). Możesz też sam: bash ~/syntia-starter/narzedzia/prowadz.sh
R="$(cd "$(dirname "$0")/.." && pwd)"; set -a; . "$R/config.env"; set +a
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
logowanie_gemini() {
  echo "  Jak podłączyć Gemini?"
  echo "    1) klucz API z Google AI Studio — polecane na serwerze, 1 minuta"
  echo "    2) logowanie kontem Google (link + kod) — gdy masz płatny Google AI Pro"
  read -r -p "  Wybierz 1 albo 2 [1]: " W </dev/tty
  if [ "${W:-1}" = 2 ]; then
    echo "  Wybierz „Login with Google”, otwórz link, zaloguj się, wklej kod. Gdy zobaczysz czat Gemini — /quit."
    czekaj "Gotowy"; NO_BROWSER=true GEMINI_CLI_NO_RELAUNCH=true gemini </dev/tty
  else
    klucz_gemini
  fi
}

echo; echo "${G}Krok A — druga AI (Kontra)${N}"
if [ -s "$HOME/.gemini/oauth_creds.json" ] || [ -s "$HOME/.gemini/.env" ]; then
  echo "  ✓ Gemini już podłączony"
  [ -s "$HOME/.gemini/.env" ] && [ ! -s "$HOME/.gemini/oauth_creds.json" ] && ustaw_typ
else
  logowanie_gemini
fi
for proba in 1 2 3; do
  echo "  Test Kontry…"
  if python3 "$R/narzedzia/kontra.py" sprawdz "$R/README.md" "test Kontry" | head -5; [ "${PIPESTATUS[0]}" = 0 ]; then
    echo "  ${G}✓ Kontra działa${N}"; break
  fi
  [ $proba = 3 ] && { echo "  Kontra dalej nie odpowiada. Dokończ resztę, a Kontrę napraw później (INSTALL.md, krok 2)."; break; }
  echo "  Kontra nie odpowiedziała — podłączmy Gemini jeszcze raz."
  logowanie_gemini
done

echo; echo "${G}Krok B — logowanie Claude${N}"
if [ -s "$HOME/.claude/.credentials.json" ]; then
  echo "  ✓ Claude już zalogowany"
else
  echo "  Otworzy się Claude Code. Wybierz logowanie kontem Claude (subskrypcja), otwórz link, wklej kod."
  echo "  Gdy zapyta, czy ufasz katalogowi — „Yes”. Potem wpisz /exit i Enter."
  czekaj "Gotowy"
  (cd "$ASYSTENTKA_DOM" && claude </dev/tty)
fi

echo; echo "${G}Krok C — start${N}"
bash "$R/narzedzia/start.sh"
sleep 15
python3 "$R/narzedzia/stan.py"
echo
echo "${G}Napisz teraz do swojego bota na Telegramie. Na początek przedstaw się i powiedz, nad czym pracujesz.${N}"
echo "Podgląd asystentki: tmux attach -t $TMUX_SESJA (odłączasz: Ctrl+B, potem D)."
