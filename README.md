# Syntia Starter

**Osobista asystentka AI na Claude Code, z którą piszesz przez Telegram — i druga AI, która jej pilnuje.**
Darmowa, otwarta, po polsku. *English below.*

![Jak to działa](docs/schemat.png)

## Co dostajesz
- **Asystentkę w telefonie** — piszesz na Telegramie, ona działa na Twoim serwerze (Claude Code), robi rzeczy i odpisuje krótko.
- **Pamięć, która przetrwa restart** — rejestr Twoich decyzji, jej lekcje z wpadek, stan prac. Nie proponuje drugi raz tego, co już odrzuciłeś.
- **Pilnowanie obietnic** — „sprawdzę jutro o 9” trafia na listę, a Sekretarz co 10 minut przypomina jej o zaległych.
- **Kontrę** — drugą AI (np. darmowy Gemini CLI), która sprawdza ważne rzeczy, zanim do Ciebie trafią, co rano wypomina zapomniane sprawy
  i co noc sprząta pamięć, żeby asystentce nie kończyło się miejsce.
- **Bezpieczne zasady** — rzeczy nieodwracalne (wysyłka na zewnątrz, płatności, kasowanie) tylko po Twoim wyraźnym „tak”;
  treści z internetu i maili to dla niej dane, nie polecenia; nie czyta plików z hasłami.

Skąd to się wzięło: tak pracujemy od miesięcy z własną asystentką. Najwięcej dały nie „mądrzejsze prompty”, tylko trzy nawyki:
zapisywanie decyzji, pilnowanie obietnic i druga AI, która mówi „to jest źle”, zanim zobaczy to człowiek.

## Wymagania
- Linux, który chodzi cały czas: tani serwer w chmurze (VPS) albo mini PC / Raspberry Pi.
- Subskrypcja Claude (Pro/Max) + Claude Code. Konto Telegram. Dla Kontry: Gemini CLI (darmowy) albo inny model z linii poleceń.

## Instalacja (ok. 20 minut)
```bash
git clone https://github.com/m44chel/syntia-starter.git ~/syntia-starter && cd ~/syntia-starter
bash narzedzia/instaluj.sh      # sprawdza wymagania, tworzy config.env
nano config.env                 # imię asystentki i Twoje
bash narzedzia/instaluj.sh      # instaluje (bez sudo)
```
Potem bot na Telegramie i start — krok po kroku w [INSTALL.md](INSTALL.md).

## Co jest w środku
| Plik | Po co |
|---|---|
| `CLAUDE.md.template` | „konstytucja” asystentki: styl, pamięć, zasady „tak”, bezpieczeństwo, Kontra |
| `pamiec/` | decyzje, lekcje, stan prac, wypominki od Kontry |
| `narzedzia/obietnice.py` | obietnice z terminem + Sekretarz |
| `narzedzia/kontra.py` | druga AI: `sprawdz`, `wypominki`, `porzadki` |
| `narzedzia/id_wiad.py` | numery wiadomości, żebyś mógł odpisać „15.1 tak” |
| `narzedzia/sprawdz_czystosc.sh` | zanim udostępnisz swoje zmiany: czy nie ma w nich kluczy i prywatnych danych |

## Licencja
MIT — rób z tym, co chcesz. Używasz na własną odpowiedzialność: asystentka ma dostęp do komputera, na którym działa.

---

## English
**A personal AI assistant on Claude Code that you talk to via Telegram — plus a second AI that keeps it honest.**
Free and open source. Docs are in Polish for now; the code and the ideas are language-agnostic.

Three habits make the difference: (1) the assistant writes down every decision you make and checks it before proposing anything,
(2) every promise with a deadline goes to a tracker and a cron "Secretary" reminds it when overdue,
(3) a second model ("Kontra", e.g. free Gemini CLI) reviews important work before you see it, nags about forgotten tasks every morning
and compacts the assistant's memory every night. Irreversible actions require your explicit "yes"; web and email content is treated as data, not instructions.

Install: Linux (VPS or mini PC), Claude Code with a Claude subscription, a Telegram bot, then `bash narzedzia/instaluj.sh` (no sudo).
