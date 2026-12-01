#!/bin/bash
# Syntia Starter — instalacja na ZWYKŁYM koncie (bez sudo). Linux: VPS w chmurze albo mini PC / Raspberry Pi.
# Uruchom w katalogu repo:  bash narzedzia/instaluj.sh
set -e
R="$(cd "$(dirname "$0")/.." && pwd)"
ok()  { echo "  ✓ $*"; }
zle() { echo "  ✗ $*"; BRAK=1; }

echo "1/5 Sprawdzam wymagania"
BRAK=0
# brakujące programy z npm (bun, Claude Code, Gemini) doinstalowuję sama — bez sudo, jeśli npm instaluje na Twoim koncie
if command -v npm >/dev/null && [ -w "$(npm config get prefix 2>/dev/null)" ]; then
  DOCI=""; command -v bun >/dev/null || DOCI="$DOCI bun"
  command -v claude >/dev/null || DOCI="$DOCI @anthropic-ai/claude-code"
  command -v gemini >/dev/null || DOCI="$DOCI @google/gemini-cli"
  if [ -n "$DOCI" ]; then echo "  … doinstalowuję:$DOCI"; npm install -g $DOCI >/dev/null 2>&1 && hash -r || true; fi
fi
command -v python3 >/dev/null && python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' && ok "python3 $(python3 -V | cut -d' ' -f2)" || zle "python3 3.10+ (sudo apt install python3)"
command -v tmux >/dev/null && ok "tmux" || zle "tmux (sudo apt install tmux)"
command -v git >/dev/null && ok "git" || zle "git (sudo apt install git)"
command -v crontab >/dev/null && ok "cron" || zle "cron (sudo apt install cron)"
NV=$(node -v 2>/dev/null | tr -dc 0-9. | cut -d. -f1); [ "${NV:-0}" -ge 20 ] && ok "Node.js $NV" || zle "Node.js 20+ (masz: ${NV:-brak}) — zobacz INSTALL.md, krok 0"
command -v bun >/dev/null && ok "bun (dla wtyczki Telegram)" || zle "bun (npm install -g bun) — potrzebny wtyczce Telegram"
command -v claude >/dev/null && ok "Claude Code" || zle "Claude Code (npm install -g @anthropic-ai/claude-code, potem: claude → zaloguj się)"
KCMD=$(grep -E "^KONTRA_CMD=" "$R/config.env" 2>/dev/null | cut -d= -f2- | tr -d "\"'" | cut -d" " -f1); KCMD=${KCMD:-gemini}
command -v "$KCMD" >/dev/null && ok "Kontra: $KCMD" || zle "Kontra ($KCMD) — druga AI jest obowiązkowa: npm install -g @google/gemini-cli, potem gemini → zaloguj się"
[ "$(id -u)" = "0" ] && echo "  ! Uruchamiasz jako root — lepiej zwykłe konto (asystentka ma wtedy mniej uprawnień)."
[ "$BRAK" = 1 ] && [ "${POMIN_WYMAGANIA:-0}" != 1 ] && { echo "Doinstaluj brakujące rzeczy i uruchom ponownie."; exit 1; }

echo "2/5 Ustawienia"
if [ ! -f "$R/config.env" ]; then
  if [ -t 0 ]; then
    python3 "$R/narzedzia/konfiguruj.py" || exit 1
  else
    cp "$R/config.env.example" "$R/config.env"
    sed -i "s#^ASYSTENTKA_DOM=.*#ASYSTENTKA_DOM=$HOME/asystentka#" "$R/config.env"
    echo "  Utworzyłam $R/config.env — uzupełnij go (albo uruchom: python3 narzedzia/konfiguruj.py) i uruchom instalator jeszcze raz."
    exit 0
  fi
fi
set -a; . "$R/config.env"; set +a
ok "asystentka: $ASYSTENTKA_IMIE, właściciel: $WLASCICIEL_IMIE, katalog: $ASYSTENTKA_DOM"

echo "3/5 Katalog asystentki"
mkdir -p "$ASYSTENTKA_DOM/pamiec" "$ASYSTENTKA_DOM/.claude" "$ASYSTENTKA_DOM/dane"
if [ ! -f "$ASYSTENTKA_DOM/CLAUDE.md" ]; then
  sed -e "s/{{ASYSTENTKA_IMIE}}/$ASYSTENTKA_IMIE/g" -e "s/{{WLASCICIEL_IMIE}}/$WLASCICIEL_IMIE/g" "$R/CLAUDE.md.template" > "$ASYSTENTKA_DOM/CLAUDE.md"
  ok "CLAUDE.md (konstytucja asystentki)"
else ok "CLAUDE.md już jest — nie nadpisuję"; fi
for f in "$R"/pamiec/*.md; do [ -f "$ASYSTENTKA_DOM/pamiec/$(basename "$f")" ] || cp "$f" "$ASYSTENTKA_DOM/pamiec/"; done
[ "$ASYSTENTKA_DOM" != "$R" ] && ln -sfn "$R/narzedzia" "$ASYSTENTKA_DOM/narzedzia"
ok "pamięć: decyzje.md, LEKCJE.md, STAN.md"

echo "4/5 Hook pamięci obietnic (Claude Code)"
python3 - "$ASYSTENTKA_DOM/.claude/settings.json" "$R/narzedzia/obietnice.py" <<'PY'
import json, sys, pathlib
p, skrypt = pathlib.Path(sys.argv[1]), sys.argv[2]
d = json.loads(p.read_text()) if p.exists() else {}
cmd = f"python3 {skrypt} kontekst"
lst = d.setdefault("hooks", {}).setdefault("UserPromptSubmit", [])
if not any(h.get("command") == cmd for g in lst for h in g.get("hooks", [])):
    lst.append({"hooks": [{"type": "command", "command": cmd}]})
p.write_text(json.dumps(d, ensure_ascii=False, indent=2))
print("  ✓ dopisany do", p)
PY

echo "5/5 Automaty (Sekretarz + Kontra)"
P="PATH=$PATH"
LINIE="*/10 * * * * $P python3 $R/narzedzia/obietnice.py przypomnij >> $ASYSTENTKA_DOM/dane/sekretarz.log 2>&1 # syntia-starter
30 3 * * * $P python3 $R/narzedzia/kontra.py porzadki >> $ASYSTENTKA_DOM/dane/kontra.log 2>&1 # syntia-starter
30 6 * * * $P python3 $R/narzedzia/kontra.py wypominki >> $ASYSTENTKA_DOM/dane/kontra.log 2>&1 # syntia-starter"
{ crontab -l 2>/dev/null | grep -v '# syntia-starter' || true; echo "$LINIE"; } | crontab -
ok "crontab: Sekretarz co 10 min, porządki pamięci 3:30, wypominki Kontry 6:30"

G=$'\e[1;32m'; N=$'\e[0m'
echo
echo "${G}✅ Gotowe. Teraz wpisz dokładnie to (po kolei):${N}"
echo "   gemini                                   # zaloguj kontem Google, potem /quit"
echo "   python3 $R/narzedzia/kontra.py sprawdz $R/README.md \"test Kontry\"   # ma odpisać „Wniosek: …”"
echo "   cd $ASYSTENTKA_DOM && claude             # zaloguj Claude, zaufaj katalogowi, potem /exit"
echo "   bash $R/narzedzia/start.sh               # start — napisz do bota na Telegramie"
echo "   python3 $R/narzedzia/stan.py             # w każdej chwili: czy wszystko żyje?"
