#!/bin/bash
# Uruchamia asystentkę w tle (tmux) z kanałem Telegram. Podłączenie się: tmux attach -t <sesja>; odłączenie: Ctrl+B, D.
R="$(cd "$(dirname "$0")/.." && pwd)"; set -a; . "$R/config.env"; set +a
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
  sleep 5
  tmux send-keys -t "$TMUX_SESJA" -l "[Pierwszy start] To nasza pierwsza rozmowa. Na Telegramie (chat_id $TELEGRAM_CZAT_ID) zrób pokazówkę dla właściciela: 1) przedstaw się w 2 zdaniach (imię, co umiesz, że masz drugą AI — Kontrę, która Cię sprawdza). 2) Napisz przykładowy plan pierwszego tygodnia naszej współpracy (3 krótkie punkty) i zapisz go do dane/plan-startowy.md. 3) Daj go Kontrze: python3 narzedzia/kontra.py sprawdz dane/plan-startowy.md \"plan startowy dla właściciela\". 4) Wyślij właścicielowi jedną wiadomość: Twój plan, co Kontra wytknęła (jej wniosek i 1–2 najważniejsze uwagi, cytatem) i poprawiony plan. 5) Na koniec zapytaj go, kim jest i nad czym pracuje, żeby zapisać to w pamięci."
  sleep 1; tmux send-keys -t "$TMUX_SESJA" Enter
  touch "$ZNACZNIK"
  echo "Asystentka wystartowała i za chwilę przedstawi się Ci na Telegramie (z pokazem Kontry)."
else
  echo "Asystentka wystartowała w tmux „$TMUX_SESJA”. Napisz do niej na Telegramie."
fi
