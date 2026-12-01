# Installing Syntia Starter (about 15 minutes)

When you're done you'll have two AIs: an assistant (Claude Code) you chat with on Telegram, and Kontra (Gemini),
which reviews her work, reminds her about forgotten tasks every morning and tidies her memory every night.
Without Kontra it's just another bot, so don't skip step 2.

The assistant talks and writes notes in Polish by default. To switch her to English, tell her so in your first message
and ask her to note it in `pamiec/decyzje.md` (her decisions file). Folder and file names stay Polish:
`pamiec` = memory, `narzedzia` = tools, `decyzje` = decisions, `LEKCJE` = lessons, `STAN` = status,
`obietnice` = promises, `WYPOMINKI` = reminders from Kontra.

## What you need
- A Linux box that's always on: **a home server, a cheap VPS, a mini PC or a Raspberry Pi**.
- A regular user account. **Don't install as root** (the assistant then has only your permissions).
- A Claude subscription (Pro or Max), a Google account (for Kontra) and a Telegram account.
- **Never run the assistant with `--dangerously-skip-permissions`.** Claude Code will ask before risky commands.
  That's your safety net. You can allow trusted commands over time in `.claude/settings.json` (`permissions.allow`).

## Step 0 — software (once, the only place that needs sudo)
On Debian/Ubuntu, copy the whole block:
```bash
sudo apt update && sudo apt install -y python3 tmux git cron curl
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
npm config set prefix ~/.local
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
npm install -g @anthropic-ai/claude-code @google/gemini-cli bun
```
Node.js 22 comes from NodeSource because the distro version is often too old for Gemini. With `prefix ~/.local`
npm installs into your account, no sudo. `npm warn deprecated` lines are normal. Check at the end:
`claude --version` and `gemini --version` (both print a version number).

## Step 1 — download and install
Prepare a bot first: in Telegram message **@BotFather** → `/newbot` → pick a name and username → copy the token.
```bash
git clone https://github.com/m44chel/syntia-starter.git ~/syntia-starter
cd ~/syntia-starter
bash narzedzia/instaluj.sh
```
The installer checks your software and asks a few questions (in Polish): the assistant's name
(„Jak ma mieć na imię asystentka?”), what she should call you („Jak ma się do Ciebie zwracać?”) and the bot token.
Then it asks you to send any message to your bot. That's how it recognizes you, and from then on only you can talk to her.
It installs the Telegram plugin, creates the assistant's folder (`~/asystentka`) with her rules (`CLAUDE.md`) and memory,
and sets up the scheduled jobs: the Secretary (every 10 minutes), memory cleanup (3:30) and Kontra's reminders (6:30).
At the end it walks you through steps 2–4 itself (Gemini and Claude login, Kontra test, start). Below is the same by hand, in case something interrupts it.
You can run it again any time, nothing gets duplicated. Settings live in `~/syntia-starter/config.env`.

## Step 2 — connect the second AI (Kontra)
```bash
NO_BROWSER=true gemini   # once: "Login with Google" → link → sign in → paste the code → /quit
python3 ~/syntia-starter/narzedzia/kontra.py sprawdz ~/syntia-starter/README.md "Kontra test"
```
Kontra should reply with a review starting with „Wniosek:” (verdict). If you see „⚠ Kontra nie działa” (Kontra is down),
check that `gemini` is logged in. Don't continue until this test passes.

A free Google account is enough to try it (lighter model, about 1000 requests a day). A paid one (Google AI Pro) gives
a stronger reviewer, higher limits, and Google doesn't train on your texts. Want another model? Put a command that takes
the text as its last argument into `KONTRA_CMD` in `config.env`.

## Step 3 — log in to Claude (once)
```bash
cd ~/asystentka && claude
```
It shows a link: open it, log in with your Claude account, paste the code. Trust the folder, then type `/exit`.

## Step 4 — start
```bash
bash ~/syntia-starter/narzedzia/start.sh
```
Done. Message her on Telegram. She runs in the background (tmux): peek with `tmux attach -t asystentka`,
detach with `Ctrl+B`, then `D`.

## Is everything alive?
```bash
python3 ~/syntia-starter/narzedzia/stan.py            # quick check: green ticks or a hint what to fix
python3 ~/syntia-starter/narzedzia/stan.py --kontra   # also asks Kontra whether it responds
```

## First conversation
Tell her who you are and what you work on. Right away she shows you Kontra in action: she drafts a small plan for the week,
hands it to Kontra for review and shows you both. Every morning at 6:30 you'll also get Kontra's reminders on Telegram
(turn off in `config.env`: `KONTRA_TELEGRAM=nie`). From then on she:
- writes down every decision you make,
- puts every promise with a deadline into `narzedzia/obietnice.py`, and the Secretary reminds her,
- has Kontra review anything important before you see it,
- turns every mistake into a lesson (`pamiec/LEKCJE.md`).

Try: "remember I don't work on Fridays" and "remind me tomorrow at 9 about the invoice".

## When something doesn't work
- The bot doesn't answer: `tmux attach -t asystentka` and see if Claude is waiting for something (a permission, a login).
- Pairing didn't work in step 1: message the bot, you'll get a code, then in `tmux attach -t asystentka` type `/telegram:access pair <code>`.
- The plugin didn't install: in Claude Code type `/plugin install telegram@claude-plugins-official`.

## Security
- The assistant has access to the machine she runs on. Don't give her passwords or accounts she doesn't need.
- Irreversible actions (sending things out, payments, deleting) only after your explicit "yes". That's in her rules,
  but still keep her away from anything you don't want to risk.
- The bot token is in `~/.claude/channels/telegram/.env` (readable only by you). Don't paste it anywhere.
- Before sharing your changes, run `narzedzia/sprawdz_czystosc.sh` (finds keys and your private data).
