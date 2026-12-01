#!/bin/bash
# Syntia Starter — instalacja (Linux z systemd, Python 3.10+, tmux, Claude Code). Uruchom w katalogu repo jako root.
set -e
R="$(cd "$(dirname "$0")/.." && pwd)"
[ -f "$R/config.env" ] || { cp "$R/config.env.example" "$R/config.env"; echo "Uzupełnij $R/config.env i uruchom ponownie."; exit 1; }
set -a; . "$R/config.env"; set +a
mkdir -p "$ASYSTENTKA_DOM"
# CLAUDE.md z szablonu (nie nadpisuje istniejącego)
if [ ! -f "$ASYSTENTKA_DOM/CLAUDE.md" ]; then
  sed -e "s/{{ASYSTENTKA_IMIE}}/$ASYSTENTKA_IMIE/g" -e "s/{{WLASCICIEL_IMIE}}/$WLASCICIEL_IMIE/g" "$R/CLAUDE.md.template" > "$ASYSTENTKA_DOM/CLAUDE.md"
fi
[ "$ASYSTENTKA_DOM" != "$R" ] && { mkdir -p "$ASYSTENTKA_DOM/pamiec"; cp -n "$R"/pamiec/*.md "$ASYSTENTKA_DOM/pamiec/"; ln -sfn "$R/narzedzia" "$ASYSTENTKA_DOM/narzedzia"; }
# Sekretarz (systemd) — BEZ_SYSTEMD=1 pomija (np. test)
if [ "${BEZ_SYSTEMD:-0}" != "1" ]; then
for f in sekretarz.service sekretarz.timer; do sed "s#__REPO__#$R#g" "$R/systemd/$f" > "/etc/systemd/system/asystentka-$f"; done
systemctl daemon-reload && systemctl enable --now asystentka-sekretarz.timer
fi
# Hook dla Claude Code (obietnice w kontekście każdej rozmowy) — wydruk do wklejenia
echo; echo "Dopisz do $ASYSTENTKA_DOM/.claude/settings.json (lub ~/.claude/settings.json):"; sed "s#__REPO__#$R#g" "$R/docs/hook-settings.json"
echo; echo "Gotowe. Start asystentki: tmux new -s $TMUX_SESJA 'cd $ASYSTENTKA_DOM && claude --channels plugin:telegram@claude-plugins-official'"
