# Instalacja Syntia Starter (ok. 15 minut)

Po instalacji masz dwie AI: asystentkę (Claude Code), z którą piszesz na Telegramie, i Kontrę (Gemini przez Antigravity CLI),
która ją sprawdza, rano wypomina zaległe sprawy i w nocy sprząta jej pamięć. Bez Kontry to zwykły bot, więc nie pomijaj jej logowania.

## Czego potrzebujesz
- Linuksa, który chodzi cały czas: **domowy serwer, tani VPS (15–25 zł/mies.), mini PC albo Raspberry Pi**.
- Zwykłego konta użytkownika. **Nie instaluj jako root** (asystentka ma wtedy tylko Twoje uprawnienia).
- Subskrypcji Claude (Pro albo Max), konta Google (dla Kontry) i konta na Telegramie.
- **Nie uruchamiaj asystentki z `--dangerously-skip-permissions`.** Claude Code będzie pytał o zgodę na ryzykowne polecenia.
  To Twój bezpiecznik. Zaufane polecenia dodasz z czasem w `.claude/settings.json` (`permissions.allow`).

## Krok 0 — programy (raz, jedyne miejsce z sudo)
Na Debianie/Ubuntu skopiuj cały blok:
```bash
sudo apt update && sudo apt install -y python3 tmux git cron curl
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
npm config set prefix ~/.local
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
npm install -g @anthropic-ai/claude-code bun
curl -fsSL https://antigravity.google/cli/install.sh | bash
```
Node.js 22 bierzemy z NodeSource, bo systemowy bywa za stary. Dzięki `prefix ~/.local` programy z npm
instalują się na Twoim koncie, bez sudo. Ostrzeżenia `npm warn deprecated` są normalne. Na koniec sprawdź:
`claude --version` i `agy --version` (oba pokażą numer wersji).

## Krok 1 — pobierz i zainstaluj
Przygotuj bota: w Telegramie napisz do **@BotFather** → `/newbot` → nazwa i login bota → skopiuj token.
```bash
git clone https://github.com/m44chel/syntia-starter.git ~/syntia-starter
cd ~/syntia-starter
bash narzedzia/instaluj.sh
```
Instalator sprawdzi programy i zada kilka pytań: imię asystentki, jak ma się do Ciebie zwracać i token bota.
Potem poprosi, żebyś napisał cokolwiek do swojego bota. Tak Cię rozpozna i od tej chwili tylko Ty możesz do niej pisać.
Sam zainstaluje wtyczkę Telegram, utworzy katalog asystentki (`~/asystentka`) z jej „konstytucją” i pamięcią
i włączy automaty: Sekretarz (co 10 minut), porządki pamięci (3:30) i wypominki Kontry (6:30).
Możesz go uruchamiać wiele razy, niczego nie zdubluje. Ustawienia zmienisz w `~/syntia-starter/config.env`.

Dalej instalator prowadzi Cię sam, krok po kroku:
1. **Claude (główna AI):** otwiera Claude Code → logowanie kontem Claude → link (wyśle Ci go też na Telegram) → kod. Okno zamknie się samo po zalogowaniu.
2. **Kontra (druga AI):** otwiera Antigravity CLI → logujesz się kontem Google z subskrypcją (Google AI Pro): link (wyśle Ci go też na Telegram) → logowanie → wklejasz kod. Okno zamknie się samo.
   Od razu robi test Kontry. Nie masz subskrypcji Google? Ustaw w `config.env` `KONTRA_CMD="gemini -p"` (Gemini CLI z darmowym kluczem API z AI Studio) — instalator poprosi wtedy o klucz.
3. **Start:** uruchamia asystentkę i pokazuje „czy wszystko żyje?”. Gotowe — napisz do niej na Telegramie.

Asystentka działa w tle (tmux): podejrzysz ją przez `tmux attach -t asystentka`, odłączysz się `Ctrl+B`, potem `D`.

## Czy wszystko żyje?
```bash
python3 ~/syntia-starter/narzedzia/stan.py            # szybki przegląd: ptaszki albo podpowiedź, co poprawić
python3 ~/syntia-starter/narzedzia/stan.py --kontra   # dodatkowo pyta Kontrę, czy odpowiada
```

## Pierwsza rozmowa
Napisz jej, kim jesteś i nad czym pracujesz. Na start pokaże Ci Kontrę w akcji: przygotuje mały plan na tydzień,
da go Kontrze do sprawdzenia i pokaże Ci jedno i drugie. Co rano o 6:30 dostaniesz też na Telegramie wypominki od Kontry
(wyłączysz je w `config.env`: `KONTRA_TELEGRAM=nie`). Poproś, żeby zapisała najważniejsze ustalenia w `pamiec/decyzje.md`. Od tej chwili:
- każdą Twoją decyzję zapisuje,
- każdą obietnicę z terminem wpisuje do `narzedzia/obietnice.py`, a Sekretarz jej przypomina,
- zanim pokaże Ci coś ważnego, daje to do sprawdzenia Kontrze,
- każdą wpadkę zamienia w lekcję (`pamiec/LEKCJE.md`).

Sprawdź, czy działa: napisz „zapamiętaj, że w piątki nie pracuję” i „przypomnij mi jutro o 9 o fakturze”.

## Gdy coś nie działa
- `tmux attach` pisze „can't use /dev/tty” (gdy wszedłeś przez `su - użytkownik`): najpierw `script -q /dev/null`, potem `tmux attach -t asystentka`.
- `apt` wisi na „Waiting for headers”: serwery Ubuntu mają awarię. Przestaw na inny serwer lustrzany, np.
  `sudo sed -i -E 's#https?://(archive|security)\.ubuntu\.com#http://ubuntu.task.gda.pl#g' /etc/apt/sources.list /etc/apt/sources.list.d/*` i powtórz krok 0.
- Bot nie odpisuje: `tmux attach -t asystentka` i zobacz, czy Claude o coś nie pyta (zgoda na polecenie, logowanie).
- Nie sparowało się w kroku 1: napisz do bota, dostaniesz kod, potem w `tmux attach -t asystentka` wpisz `/telegram:access pair <kod>`.
- Wtyczka się nie zainstalowała: w Claude Code wpisz `/plugin install telegram@claude-plugins-official`.

<details><summary>Ręcznie, gdyby instalator coś przerwał</summary>

**A. Kontra (druga AI)**
```bash
agy      # raz: link → zaloguj się kontem Google z Pro → wklej kod → /quit
python3 ~/syntia-starter/narzedzia/kontra.py sprawdz ~/syntia-starter/README.md "test Kontry"
```
Kontra powinna odpisać ocenę zaczynającą się od „Wniosek:”. Jeśli widzisz „⚠ Kontra nie działa”, sprawdź,
czy `agy` jest zalogowany. Nie idź dalej, dopóki test nie przejdzie.

Bez subskrypcji Google: `npm install -g @google/gemini-cli`, w `config.env` `KONTRA_CMD="gemini -p"`, klucz z https://aistudio.google.com/app/apikey. Inny model? Wpisz w `KONTRA_CMD` polecenie, które przyjmuje treść jako ostatni argument.

**B. Logowanie Claude**
```bash
cd ~/asystentka && claude
```
Pokaże link: otwórz go, zaloguj się kontem Claude, wklej kod. Zgódź się na zaufanie katalogu, potem wpisz `/exit`.

**C. Start**
```bash
bash ~/syntia-starter/narzedzia/start.sh
```
Gotowe. Napisz do niej na Telegramie. Asystentka działa w tle (tmux): podejrzysz ją przez `tmux attach -t asystentka`,
odłączysz się `Ctrl+B`, potem `D`.

To samo zrobi też: `bash ~/syntia-starter/narzedzia/prowadz.sh`
</details>

## Bezpieczeństwo
- Asystentka ma dostęp do komputera, na którym działa. Nie dawaj jej haseł ani dostępu do kont, których nie potrzebuje.
- Rzeczy nieodwracalne (wysyłka na zewnątrz, płatności, kasowanie) robi tylko po Twoim wyraźnym „tak”. To jest w jej zasadach,
  ale i tak trzymaj ją z dala od tego, czego nie chcesz ryzykować.
- Token bota leży w `~/.claude/channels/telegram/.env` (tylko do odczytu dla Ciebie). Nie wrzucaj go nigdzie.
- Przed udostępnieniem swoich zmian innym uruchom `narzedzia/sprawdz_czystosc.sh` (wykrywa klucze i Twoje prywatne dane).
