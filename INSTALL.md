# Instalacja Syntia Starter (ok. 20 minut)

Efekt: osobista asystentka na Claude Code, z którą piszesz przez Telegram. Pamięta Twoje decyzje,
pilnuje swoich obietnic i sama przypomina sobie o zaległych sprawach.

## Czego potrzebujesz
- Linuksa, który chodzi cały czas: **tani serwer w chmurze (VPS, 15–25 zł/mies.)** albo **mini PC / Raspberry Pi w domu**.
  Python 3.10+, `tmux`, `git`, `cron` (na Debianie/Ubuntu: `sudo apt install python3 tmux git cron`).
- Zwykłego konta użytkownika — **nie instaluj jako root** (asystentka ma wtedy tylko Twoje uprawnienia).
- Node.js 18+ z npm (na Debianie/Ubuntu: `sudo apt install nodejs npm`), subskrypcji Claude (Pro albo Max)
  i zainstalowanego Claude Code (`npm install -g @anthropic-ai/claude-code`).
- **Nie uruchamiaj asystentki z `--dangerously-skip-permissions`.** Claude Code będzie pytał o zgodę na ryzykowne polecenia —
  to Twój bezpiecznik. Zaufane polecenia dodasz z czasem w `.claude/settings.json` (`permissions.allow`).
- Konta na Telegramie.

## Krok 1 — pobierz i ustaw
```bash
git clone https://github.com/m44chel/syntia-starter.git ~/syntia-starter
cd ~/syntia-starter
bash narzedzia/instaluj.sh   # sprawdzi wymagania i utworzy config.env
nano config.env              # imię asystentki i Twoje
```

## Krok 2 — zainstaluj (bez sudo)
```bash
bash narzedzia/instaluj.sh
```
Instalator sprawdzi wymagania, utworzy katalog asystentki (`~/asystentka`) z jej „konstytucją” (`CLAUDE.md`)
i pamięcią, sam dopisze hook do ustawień Claude Code i włączy Sekretarza (crontab Twojego konta, co 10 minut).
Możesz go uruchamiać wiele razy — niczego nie zdubluje ani nie nadpisze.

## Krok 3 — bot na Telegramie
1. W Telegramie napisz do **@BotFather** → `/newbot` → nazwa i login bota → dostaniesz token.
2. Uruchom Claude Code w katalogu asystentki i zainstaluj wtyczkę Telegram:
   ```
   cd ~/asystentka
   claude
   /plugin install telegram@claude-plugins-official
   /telegram:configure          (wklej token od BotFathera)
   /exit
   ```

## Krok 3b — Kontra (druga AI, polecane)
Kontra to drugi model, który sprawdza asystentkę, co noc sprząta jej pamięć i rano wypomina zaległe sprawy.
Najprościej darmowy Gemini CLI:
```bash
npm install -g @google/gemini-cli
gemini            # raz: zaloguj się kontem Google, potem /quit
```
W `config.env` zostaw `KONTRA_CMD="gemini -p"` (albo wpisz inne polecenie, które przyjmuje treść jako ostatni argument).

## Krok 4 — start
```bash
bash ~/syntia-starter/narzedzia/start.sh
```
Asystentka działa w tle (tmux). Podejrzeć ją możesz przez `tmux attach -t asystentka` (`Ctrl+B`, potem `D` — odłączasz się).

## Krok 5 — sparuj się z botem (raz)
1. Napisz cokolwiek do swojego bota — odpisze kodem parowania.
2. `tmux attach -t asystentka`, wpisz `/telegram:access pair <kod>`, odłącz się (`Ctrl+B`, `D`).
3. Od teraz tylko Ty możesz do niej pisać.

## Pierwsza rozmowa
Napisz jej na Telegramie, kim jesteś i nad czym pracujesz. Poproś, żeby zapisała najważniejsze ustalenia
w `pamiec/decyzje.md` i założyła plan na tydzień. Od tej chwili:
- każdą Twoją decyzję zapisuje,
- każdą obietnicę z terminem wpisuje do `narzedzia/obietnice.py`, a Sekretarz jej przypomina,
- każdą wpadkę zamienia w lekcję (`pamiec/LEKCJE.md`).

## Bezpieczeństwo — przeczytaj
- Asystentka ma dostęp do komputera, na którym działa. Nie dawaj jej haseł ani dostępu do kont, których nie potrzebuje.
- Rzeczy nieodwracalne (wysyłka na zewnątrz, płatności, kasowanie) robi tylko po Twoim wyraźnym „tak” — to jest w jej zasadach,
  ale i tak trzymaj ją z dala od tego, czego nie chcesz ryzykować.
- Przed udostępnieniem swoich zmian innym uruchom `narzedzia/sprawdz_czystosc.sh` (wykrywa klucze i Twoje prywatne dane).
