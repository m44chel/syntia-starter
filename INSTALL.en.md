# Installing Syntia Starter (about 15 minutes)

When you're done you'll have two AIs: an assistant (Claude Code) you chat with on Telegram, and Kontra (Gemini via the Antigravity CLI),
which reviews her work, reminds her about forgotten tasks every morning and tidies her memory every night.
Without Kontra it's just another bot, so don't skip its login.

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
npm install -g @anthropic-ai/claude-code bun
curl -fsSL https://antigravity.google/cli/install.sh | bash
```
Node.js 22 comes from NodeSource because the distro version is often too old. With `prefix ~/.local`
npm installs into your account, no sudo. `npm warn deprecated` lines are normal. Check at the end:
`claude --version` and `agy --version` (both print a version number).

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
You can run it again any time, nothing gets duplicated. Settings live in `~/syntia-starter/config.env`.

Then the installer walks you through the rest:
1. **Claude (main AI):** opens Claude Code → log in with your Claude account → link (also sent to you on Telegram) → code. The window closes by itself once you are logged in.
2. **Kontra (second AI):** opens the Antigravity CLI → sign in with your Google account with a subscription (Google AI Pro): link (also sent to you on Telegram) → sign in → paste the code. The window closes by itself.
   It tests Kontra right away. No Google subscription? Set `KONTRA_CMD="gemini -p"` in `config.env` (Gemini CLI with a free AI Studio API key) — the installer will ask for the key.
3. **Start:** starts the assistant and runs the health check. Done — message her on Telegram.

She runs in the background (tmux): peek with `tmux attach -t asystentka`, detach with `Ctrl+B`, then `D`.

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
- `tmux attach` says "can't use /dev/tty" (after `su - user`): run `script -q /dev/null` first, then `tmux attach -t asystentka`.
- `apt` hangs on "Waiting for headers": Ubuntu's servers are down. Switch to another mirror, e.g.
  `sudo sed -i -E 's#https?://(archive|security)\.ubuntu\.com#http://<your-country>.archive.ubuntu.com#g' /etc/apt/sources.list /etc/apt/sources.list.d/*` and repeat step 0.
- The bot doesn't answer: `tmux attach -t asystentka` and see if Claude is waiting for something (a permission, a login).
- Pairing didn't work in step 1: message the bot, you'll get a code, then in `tmux attach -t asystentka` type `/telegram:access pair <code>`.
- The plugin didn't install: in Claude Code type `/plugin install telegram@claude-plugins-official`.

<details><summary>By hand, if the installer gets interrupted</summary>

**A. Kontra (second AI)**
```bash
agy      # once: link → sign in with your Google AI Pro account → paste the code → /quit
python3 ~/syntia-starter/narzedzia/kontra.py sprawdz ~/syntia-starter/README.md "Kontra test"
```
Kontra should reply with a review starting with „Wniosek:” (verdict). If you see „⚠ Kontra nie działa” (Kontra is down),
check that `agy` is logged in. Don't continue until this test passes.

A free Google account is enough to try it (lighter model, about 1000 requests a day). A paid one (Google AI Pro) gives
a stronger reviewer, higher limits, and Google doesn't train on your texts. Want another model? Put a command that takes
the text as its last argument into `KONTRA_CMD` in `config.env`.

**B. Claude login**
```bash
cd ~/asystentka && claude
```
It shows a link: open it, log in with your Claude account, paste the code. Trust the folder, then type `/exit`.

**C. Start**
```bash
bash ~/syntia-starter/narzedzia/start.sh
```
Done. Message her on Telegram. She runs in the background (tmux): peek with `tmux attach -t asystentka`,
detach with `Ctrl+B`, then `D`.

The same is done by: `bash ~/syntia-starter/narzedzia/prowadz.sh`
</details>

## Security
- The assistant has access to the machine she runs on. Don't give her passwords or accounts she doesn't need.
- Irreversible actions (sending things out, payments, deleting) only after your explicit "yes". That's in her rules,
  but still keep her away from anything you don't want to risk.
- The bot token is in `~/.claude/channels/telegram/.env` (readable only by you). Don't paste it anywhere.
- Before sharing your changes, run `narzedzia/sprawdz_czystosc.sh` (finds keys and your private data).
