#!/usr/bin/env python3
"""Dopisuje do wiadomości z Telegrama numer tematu (kanału) w grupie z tematami: <channel … thread_id="584">.
Oficjalna wtyczka Telegram dla Claude Code tego nie przekazuje, a bez tego asystentka myli rozmowy z różnych tematów.
Uruchamiają to instaluj.sh i start.sh (po każdej aktualizacji wtyczki łatka wraca). Ręcznie: python3 narzedzia/telegram_watek.py"""
import glob
import os
import shutil

BAZA = os.path.join(os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude"), "plugins/cache/claude-plugins-official/telegram")
CEL = "        ...(msgId != null ? { message_id: String(msgId) } : {}),\n        user: from.username"
NOWE = ("        ...(msgId != null ? { message_id: String(msgId) } : {}),\n"
        "        ...((ctx.message as any)?.is_topic_message && (ctx.message as any)?.message_thread_id"
        " ? { thread_id: String((ctx.message as any).message_thread_id) } : {}),\n"
        "        user: from.username")
for f in glob.glob(os.path.join(BAZA, "*", "server.ts")):
    s = open(f, encoding="utf-8").read()
    if "thread_id: String(" in s:
        print("  ✓ tematy grup już włączone:", f); continue
    if CEL not in s:
        print("  ! nowa wersja wtyczki — nie umiem dopisać tematów (asystentka działa, tylko bez numerów tematów)"); continue
    shutil.copy(f, f + ".przed-watek")
    open(f, "w", encoding="utf-8").write(s.replace(CEL, NOWE, 1))
    print("  ✓ tematy grup włączone:", f)
