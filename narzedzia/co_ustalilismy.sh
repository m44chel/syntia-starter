#!/bin/bash
# Zanim asystentka coś zaproponuje: czy już tego nie ustaliliście? Szuka w rejestrze decyzji i lekcjach.
# Użycie: co_ustalilismy.sh "<słowo>"
W="${1:?podaj słowo}"; R="$(cd "$(dirname "$0")/.." && pwd)"
echo "== pamiec/decyzje.md"; grep -i -- "$W" "$R/pamiec/decyzje.md"
echo "== pamiec/LEKCJE.md"; grep -i -- "$W" "$R/pamiec/LEKCJE.md"
