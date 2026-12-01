#!/bin/bash
# Przewodnik po ostatnich krokach: logowanie Gemini → test Kontry → logowanie Claude → start → „czy wszystko żyje?”.
# Uruchamia go instaluj.sh na końcu (w konsoli). Możesz też sam: bash ~/syntia-starter/narzedzia/prowadz.sh
R="$(cd "$(dirname "$0")/.." && pwd)"; set -a; . "$R/config.env"; set +a
G=$'\e[1;32m'; Y=$'\e[1;33m'; N=$'\e[0m'
czekaj() { read -r -p "  ${Y}$1 — naciśnij Enter${N} " _ </dev/tty; }

echo; echo "${G}Krok A — druga AI (Kontra)${N}"
if [ -s "$HOME/.gemini/oauth_creds.json" ] || [ -s "$HOME/.gemini/google_accounts.json" ]; then
  echo "  ✓ Gemini już zalogowany"
else
  echo "  Otworzy się Gemini. Wybierz „Login with Google”. Pokaże link: otwórz go na komputerze/telefonie, zaloguj się,"
  echo "  skopiuj kod z przeglądarki i wklej go w konsoli."
  echo "  Gdy zobaczysz okno czatu Gemini, wpisz /quit i Enter."
  czekaj "Gotowy"
  NO_BROWSER=true gemini </dev/tty
fi
for proba in 1 2 3; do
  echo "  Test Kontry…"
  if python3 "$R/narzedzia/kontra.py" sprawdz "$R/README.md" "test Kontry" | head -5; [ "${PIPESTATUS[0]}" = 0 ]; then
    echo "  ${G}✓ Kontra działa${N}"; break
  fi
  [ $proba = 3 ] && { echo "  Kontra dalej nie odpowiada. Dokończ resztę, a Kontrę napraw później (INSTALL.md, krok 2)."; break; }
  echo "  Kontra nie odpowiedziała — zaloguj Gemini jeszcze raz."
  czekaj "Otwieram Gemini"; NO_BROWSER=true gemini </dev/tty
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
