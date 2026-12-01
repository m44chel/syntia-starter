# Instalacja Syntia Starter (ok. 20 minut)

Efekt: osobista asystentka na Claude Code, z którą piszesz przez Telegram. Pamięta Twoje decyzje,
pilnuje swoich obietnic i sama przypomina sobie o zaległych sprawach.

## Czego potrzebujesz
- Komputera albo serwera z Linuksem, który chodzi cały czas (np. mini PC, VPS, kontener). Python 3.10+, `tmux`, `git`.
- Subskrypcji Claude (Pro albo Max) i zainstalowanego Claude Code (`npm install -g @anthropic-ai/claude-code`).
- Konta na Telegramie.

## Krok 1 — pobierz i ustaw
```bash
git clone <adres repo> ~/syntia-starter
cd ~/syntia-starter
cp config.env.example config.env
nano config.env          # imię asystentki, Twoje imię, katalog roboczy, nazwa sesji tmux
```

## Krok 2 — zainstaluj (jako root)
```bash
sudo bash narzedzia/instaluj.sh
```
Skrypt utworzy katalog asystentki z plikiem `CLAUDE.md` (jej „konstytucja”), pamięcią i narzędziami,
włączy Sekretarza (przypomnienia co 10 minut) i wypisze fragment ustawień do wklejenia (punkt 4).

## Krok 3 — bot na Telegramie
1. W Telegramie napisz do **@BotFather** → `/newbot` → nazwa i login bota → dostaniesz token.
2. Uruchom Claude Code w katalogu asystentki i zainstaluj wtyczkę Telegram:
   ```
   claude
   /plugin install telegram@claude-plugins-official
   /telegram:configure          (wklej token od BotFathera)
   ```
3. Napisz cokolwiek do swojego bota. Dostaniesz kod parowania → w Claude Code: `/telegram:access pair <kod>`.
   Od teraz tylko Ty możesz do niej pisać.

## Krok 4 — hook pamięci obietnic
Dopisz do `<katalog asystentki>/.claude/settings.json` fragment wypisany przez instalator
(`UserPromptSubmit` → `obietnice.py kontekst`). Dzięki temu przy każdej wiadomości asystentka widzi swoje zaległe obietnice.

## Krok 5 — start na stałe
```bash
tmux new -s asystentka 'cd /opt/asystentka && claude --channels plugin:telegram@claude-plugins-official'
```
(`Ctrl+B`, potem `D` — odłączasz się, a ona działa dalej.)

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
