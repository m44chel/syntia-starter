#!/bin/bash
# Zanim asystentka coś zaproponuje: czy już tego nie ustaliliście? Szuka w rejestrze decyzji i lekcjach.
# Użycie: co_ustalilismy.sh "<słowo>"
W="${1:?podaj słowo}"; R="$(cd "$(dirname "$0")/.." && pwd)"
D="$(python3 -c "import sys; sys.path.insert(0, '$R/narzedzia'); from ustawienia import DOM; print(DOM)")"
echo "== pamiec/decyzje.md"; grep -i -- "$W" "$D/pamiec/decyzje.md" || echo "(brak)"
echo "== pamiec/LEKCJE.md"; grep -i -- "$W" "$D/pamiec/LEKCJE.md" || echo "(brak)"
