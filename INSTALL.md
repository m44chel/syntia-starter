# Instalacja Syntia Starter (ok. 20 minut)

Po instalacji masz dwie AI: asystentkę (Claude Code), z którą piszesz na Telegramie, i Kontrę (Gemini),
która ją sprawdza, rano wypomina zaległe sprawy i w nocy sprząta jej pamięć. Bez Kontry to zwykły bot, więc nie pomijaj kroku 3.

## Czego potrzebujesz
- Linuksa, który chodzi cały czas: **domowy serwer, tani VPS (15–25 zł/mies.), mini PC albo Raspberry Pi**.
- Zwykłego konta użytkownika. **Nie instaluj jako root** (asystentka ma wtedy tylko Twoje uprawnienia).
- Subskrypcji Claude (Pro albo Max), konta Google (dla Kontry, darmowe) i konta na Telegramie.
- **Nie uruchamiaj asystentki z `--dangerously-skip-permissions`.** Claude Code będzie pytał o zgodę na ryzykowne polecenia.
  To Twój bezpiecznik. Zaufane polecenia dodasz z czasem w `.claude/settings.json` (`permissions.allow`).

## Krok 0 — programy (raz, jedyne miejsce z sudo)
Na Debianie/Ubuntu:
```bash
sudo apt update && sudo apt install -y python3 tmux git cron curl
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -   # Node.js 22 (systemowy bywa za stary dla Gemini)
sudo apt install -y nodejs
npm config set prefix ~/.local
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
npm install -g @anthropic-ai/claude-code @google/gemini-cli
```
Dzięki `prefix ~/.local` programy z npm instalują się na Twoim koncie, bez sudo.

## Krok 1 — pobierz i ustaw
```bash
git clone https://github.com/m44chel/syntia-starter.git ~/syntia-starter
cd ~/syntia-starter
bash narzedzia/instaluj.sh   # sprawdzi wymagania i utworzy config.env
nano config.env              # imię asystentki i Twoje (zapis: Ctrl+O, Enter, Ctrl+X)
```

## Krok 2 — zainstaluj (bez sudo)
```bash
bash narzedzia/instaluj.sh
```
Instalator utworzy katalog asystentki (`~/asystentka`) z jej „konstytucją” (`CLAUDE.md`) i pamięcią,
sam dopisze hook do ustawień Claude Code i włączy automaty w crontabie Twojego konta:
Sekretarz (co 10 minut), porządki pamięci Kontry (3:30) i wypominki Kontry (6:30).
Możesz go uruchamiać wiele razy, niczego nie zdubluje ani nie nadpisze.

## Krok 3 — podłącz drugą AI (Kontrę)
```bash
gemini            # raz: wybierz logowanie kontem Google, zaloguj się, potem wpisz /quit
python3 ~/syntia-starter/narzedzia/kontra.py sprawdz ~/syntia-starter/README.md "test Kontry"
```
Kontra powinna odpisać ocenę zaczynającą się od „Wniosek:”. Jeśli zamiast tego widzisz „⚠ Kontra nie działa”,
sprawdź, czy `gemini` jest zalogowany. Nie idź dalej, dopóki test nie przejdzie.
Logujesz się darmowym albo płatnym kontem Google. Darmowe wystarczy na próbę (słabszy model, ok. 1000 zapytań dziennie).
Płatne (Google AI Pro) daje mocniejszą Kontrę, wyższe limity i Google nie uczy się na Twoich tekstach.
Chcesz inny model? Wpisz w `config.env` w `KONTRA_CMD` polecenie, które przyjmuje treść jako ostatni argument.

## Krok 4 — bot na Telegramie
1. W Telegramie napisz do **@BotFather** → `/newbot` → nazwa i login bota → dostaniesz token.
2. Zaloguj Claude Code i zainstaluj wtyczkę Telegram:
   ```
   cd ~/asystentka
   claude
   /plugin install telegram@claude-plugins-official
   /telegram:configure          (wklej token od BotFathera)
   /exit
   ```

## Krok 5 — start
```bash
bash ~/syntia-starter/narzedzia/start.sh
```
Asystentka działa w tle (tmux). Podejrzeć ją możesz przez `tmux attach -t asystentka` (`Ctrl+B`, potem `D` odłącza).

## Krok 6 — sparuj się z botem (raz)
1. Napisz cokolwiek do swojego bota. Odpisze kodem parowania.
2. `tmux attach -t asystentka`, wpisz `/telegram:access pair <kod>`, odłącz się (`Ctrl+B`, `D`).
3. Od teraz tylko Ty możesz do niej pisać.

## Pierwsza rozmowa
Napisz jej na Telegramie, kim jesteś i nad czym pracujesz. Poproś, żeby zapisała najważniejsze ustalenia
w `pamiec/decyzje.md`. Od tej chwili:
- każdą Twoją decyzję zapisuje,
- każdą obietnicę z terminem wpisuje do `narzedzia/obietnice.py`, a Sekretarz jej przypomina,
- zanim pokaże Ci coś ważnego, daje to do sprawdzenia Kontrze,
- każdą wpadkę zamienia w lekcję (`pamiec/LEKCJE.md`).

Sprawdź, czy działa: napisz „zapamiętaj, że w piątki nie pracuję” i „przypomnij mi jutro o 9 o fakturze”.

## Bezpieczeństwo
- Asystentka ma dostęp do komputera, na którym działa. Nie dawaj jej haseł ani dostępu do kont, których nie potrzebuje.
- Rzeczy nieodwracalne (wysyłka na zewnątrz, płatności, kasowanie) robi tylko po Twoim wyraźnym „tak”. To jest w jej zasadach,
  ale i tak trzymaj ją z dala od tego, czego nie chcesz ryzykować.
- Przed udostępnieniem swoich zmian innym uruchom `narzedzia/sprawdz_czystosc.sh` (wykrywa klucze i Twoje prywatne dane).
