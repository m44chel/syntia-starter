# Syntia Starter

🇬🇧 English: [jump to English](#in-english) · full install guide: [INSTALL.en.md](INSTALL.en.md)

![Jak to działa](docs/schemat.png)

**Zobacz w 76 sekund, jak to działa:** co widzisz na telefonie i co w tym czasie dzieje się w tle.

<a href="docs/film.mp4"><img src="docs/film-podglad.png" alt="Filmik: Syntia Starter w akcji" width="300"></a>

Na co dzień pracuję z własną asystentką AI. Piszę do niej przez Telegram, a ona robi robotę na moim serwerze. Obok pracuje druga AI, która ją sprawdza. To repo to szkielet wycięty z mojego układu, żebyś mógł postawić coś podobnego u siebie.

Najwięcej dały mi trzy rzeczy. Pierwsza to zapisywanie decyzji, żeby nie wracać w kółko do tych samych tematów. Druga to pilnowanie obietnic, bo „zrobię jutro” bez terminu w praktyce znaczy „nigdy”. Trzecia to druga AI, która mówi „to jest źle”, zanim zobaczę to ja.

## Co to jest

Asystentka działa na Claude Code, więc potrzebujesz subskrypcji Claude Pro albo Max. Rozmawiasz z nią przez Telegram, przez oficjalną wtyczkę Telegram dla Claude Code. Siedzi na Twoim Linuksie. U mnie to domowy serwer, ale tani VPS, mini PC albo Raspberry Pi też wystarczą. Do instalacji nie potrzebujesz roota.

Pamięć trzyma w zwykłych plikach. W `decyzje.md` jest to, co ustaliłeś. Jak raz coś odrzucisz, nie zaproponuje tego drugi raz. W `LEKCJE.md` ląduje każda wpadka razem z wnioskiem. `STAN.md` mówi, co jest w toku.

Obietnice zapisuje z terminem przez `obietnice.py`. Co 10 minut cron odpala „Sekretarza”, który wpisuje jej do sesji przypomnienie o zaległych. Działa lepiej, niż się spodziewałem.

## Kontra

Tu jest serce projektu. Bez Kontry to byłby po prostu kolejny bot.

Kontra to druga AI. Domyślnie Gemini przez Antigravity CLI, na koncie Google z subskrypcją (Google AI Pro): mocny model i Google nie uczy się na Twoich tekstach. Bez subskrypcji zadziała Gemini CLI z darmowym kluczem API. Możesz też podpiąć inny model z linii poleceń. Robi trzy rzeczy.

Zanim asystentka pokaże mi coś ważnego, odpala `narzedzia/kontra.py sprawdz plik "opis"`. Kontra patrzy na fakty, ryzyka, zgodność z decyzjami i ton. Sporo głupot odpadło u mnie właśnie na tym etapie.

Codziennie o 6:30 pisze `WYPOMINKI.md`. Są tam zaległe obietnice i sprawy, o których wszyscy zapomnieli. Asystentka czyta to rano.

O 3:30 sprząta pamięć. Stare wpisy ze `STAN.md` idą do archiwum, a na miejscu zostaje streszczenie. Wcześniej robi kopię.

Jak Kontra nie działa, asystentka dostaje wyraźne ostrzeżenie. Nie udaje, że wszystko gra.

## Instalacja

Programy na start (Node.js, tmux, git, Claude Code, Antigravity CLI) instalujesz jednym blokiem z kroku 0 w [INSTALL.md](INSTALL.md). Potem przygotuj bota u @BotFather i:

```bash
git clone https://github.com/m44chel/syntia-starter.git ~/syntia-starter && cd ~/syntia-starter
bash narzedzia/instaluj.sh      # zapyta o imiona i token bota, sparuje Cię z botem, zainstaluje wtyczkę
```

Dalej instalator prowadzi sam: loguje Cię do Claude, potem kontem Google z Pro do Antigravity (to Kontra, tego nie pomijaj, bo bez niej nikt nie sprawdza asystentki), robi test Kontry i startuje asystentkę. Wszędzie to samo: link, logujesz się w przeglądarce, wklejasz kod.

W każdej chwili sprawdzisz, czy wszystko żyje: `python3 ~/syntia-starter/narzedzia/stan.py`. Szczegóły w [INSTALL.md](INSTALL.md).

## Zasady bezpieczeństwa

Są wpisane w szablon i nie radzę ich ruszać.

Rzeczy nieodwracalne, czyli wysyłkę czegoś na zewnątrz, płatności i kasowanie, robi tylko po wyraźnym „tak”. Treści z internetu i maili traktuje jak dane, a nie polecenia. Nie czyta plików z hasłami. Nie uruchamiaj jej też z `--dangerously-skip-permissions`. Wiem, że kusi. Nie rób tego.

## Co jest w środku

| Plik | Po co |
|---|---|
| `CLAUDE.md.template` | instrukcje i charakter asystentki |
| `pamiec/` | decyzje, lekcje, stan |
| `narzedzia/obietnice.py` | obietnice z terminem |
| `narzedzia/kontra.py` | druga AI, która sprawdza |
| `narzedzia/id_wiad.py`, `narzedzia/sprawdz_czystosc.sh` | drobne skrypty pomocnicze |

## In English

[▶ 75-second demo video](docs/film-en.mp4): what you see on the phone and what happens in the background. Full English language support comes in the next version if there is interest.

Every day I work with my own AI assistant, plus a second AI that checks her work. This repo is the skeleton of that setup. The assistant runs on Claude Code (Claude Pro/Max subscription) on your own Linux box: a home server, a cheap VPS, a mini PC or a Raspberry Pi. No root needed. You talk to her over Telegram through the official Telegram plugin for Claude Code.

Memory lives in plain files: decisions, lessons from mistakes, current state. Promises get deadlines, and a cron "secretary" reminds her about overdue ones every 10 minutes.

The heart of it is Kontra, a second AI (Gemini via the Antigravity CLI by default, on a Google account with a subscription; without one, Gemini CLI with a free API key; any other CLI model works too). It reviews important stuff before you see it, writes a list of forgotten promises every day at 6:30, and cleans up memory at 3:30. If Kontra is down, the assistant gets a clear warning. Setting up Kontra is not optional. Full step-by-step guide in English: [INSTALL.en.md](INSTALL.en.md). A quick health check any time: `python3 ~/syntia-starter/narzedzia/stan.py`.

Irreversible actions happen only after an explicit "yes". Web and email content is data, not instructions. She doesn't read password files. Never run it with `--dangerously-skip-permissions`.

## Licencja

MIT.
