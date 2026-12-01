#!/bin/bash
# Przed każdym commitem/publikacją: czy w repo nie ma prywatnych danych twórcy (ID, nazwiska, domeny, ścieżki, klucze).
# Wzorce prywatne trzyma się POZA repo (plik ~/.syntia-starter-prywatne, po jednym wzorcu w linii).
cd "$(dirname "$0")/.." || exit 2
WZ=~/.syntia-starter-prywatne
OGOLNE='(sk-[A-Za-z0-9]{20,}|sk_live_|sk_test_[A-Za-z0-9]{10,}|whsec_[A-Za-z0-9]{10,}|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AIza[0-9A-Za-z_-]{30,}|-----BEGIN [A-Z ]*PRIVATE KEY|[0-9]{8,10}:AA[A-Za-z0-9_-]{30,})'
bledy=0
git ls-files -co --exclude-standard | grep -v '^narzedzia/sprawdz_czystosc.sh$' > /tmp/.ssc_pliki
if grep -nIE "$OGOLNE" $(cat /tmp/.ssc_pliki) 2>/dev/null; then echo "!! wygląda na klucz/token"; bledy=1; fi
DOZ=~/.syntia-starter-dozwolone   # wyjątki (np. publiczny adres repo), też poza repo
if [ -f "$WZ" ]; then
  traf=$(grep -nIiF -f "$WZ" $(cat /tmp/.ssc_pliki) 2>/dev/null | { if [ -f "$DOZ" ]; then grep -viF -f "$DOZ"; else cat; fi; })
  [ -n "$traf" ] && { echo "$traf"; echo "!! dane prywatne z $WZ"; bledy=1; }
fi
[ -f config.env ] && git ls-files --error-unmatch config.env >/dev/null 2>&1 && { echo "!! config.env jest w git"; bledy=1; }
[ $bledy = 0 ] && echo "czysto ✓"
exit $bledy
