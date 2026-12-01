#!/bin/bash
# Uruchamia asystentkę w tle (tmux) z kanałem Telegram. Podłączenie się: tmux attach -t <sesja>; odłączenie: Ctrl+B, D.
R="$(cd "$(dirname "$0")/.." && pwd)"; set -a; . "$R/config.env"; set +a
python3 "$R/narzedzia/telegram_watek.py" >/dev/null 2>&1 || true  # numery tematów grup (wraca po aktualizacji wtyczki)
if tmux has-session -t "$TMUX_SESJA" 2>/dev/null; then echo "Asystentka już działa (tmux attach -t $TMUX_SESJA)"; exit 0; fi
tmux new -d -s "$TMUX_SESJA" "cd '$ASYSTENTKA_DOM' && (claude --continue --channels plugin:telegram@claude-plugins-official || claude --channels plugin:telegram@claude-plugins-official)"
# pierwsze uruchomienie Claude Code pyta o motyw i pokazuje uwagi bezpieczeństwa — przechodzę je Enterem
for i in $(seq 1 30); do
  EKRAN=$(tmux capture-pane -p -J -t "$TMUX_SESJA" 2>/dev/null)
  if echo "$EKRAN" | grep -qE "Choose the text style|Press Enter to continue|Let's get started"; then
    tmux send-keys -t "$TMUX_SESJA" Enter; sleep 3; continue
  fi
  echo "$EKRAN" | grep -qE "auto mode|bypass permissions|for shortcuts|❯" && break
  sleep 1
done
# pierwszy start = pokazówka: asystentka się przedstawia i pokazuje Kontrę w akcji (raz)
ZNACZNIK="$ASYSTENTKA_DOM/dane/.pierwszy-start"
if [ ! -f "$ZNACZNIK" ] && [ -n "$TELEGRAM_CZAT_ID" ]; then
  nohup python3 "$(dirname "$0")/pokaz.py" >> "$ASYSTENTKA_DOM/dane/pokaz.log" 2>&1 &
  sleep 2
  tmux send-keys -t "$TMUX_SESJA" -l "[Pierwszy start] Właściciel dostaje teraz na Telegramie krótki pokaz Kontry (robi go skrypt, nic nie wysyłaj). Gdy odpisze, nad czym pracuje: przywitaj się jednym zdaniem i zapisz to krótko w pamiec/STAN.md."
  sleep 1; tmux send-keys -t "$TMUX_SESJA" Enter
  touch "$ZNACZNIK"
  echo "Asystentka wystartowała i za chwilę przedstawi się Ci na Telegramie (z pokazem Kontry)."
else
  echo "Asystentka wystartowała w tmux „$TMUX_SESJA”. Napisz do niej na Telegramie."
fi
