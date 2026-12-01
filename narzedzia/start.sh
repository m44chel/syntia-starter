#!/bin/bash
# Uruchamia asystentkę w tle (tmux) z kanałem Telegram. Podłączenie się: tmux attach -t <sesja>; odłączenie: Ctrl+B, D.
R="$(cd "$(dirname "$0")/.." && pwd)"; set -a; . "$R/config.env"; set +a
if tmux has-session -t "$TMUX_SESJA" 2>/dev/null; then echo "Asystentka już działa (tmux attach -t $TMUX_SESJA)"; exit 0; fi
tmux new -d -s "$TMUX_SESJA" "cd '$ASYSTENTKA_DOM' && (claude --continue --channels plugin:telegram@claude-plugins-official || claude --channels plugin:telegram@claude-plugins-official)"
echo "Asystentka wystartowała w tmux „$TMUX_SESJA”. Napisz do niej na Telegramie."
