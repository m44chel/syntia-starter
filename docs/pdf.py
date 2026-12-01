#!/usr/bin/env python3
"""INSTALL.md → docs/instalacja.html (czerń + limonka), potem PDF przez Chromium. Prosty parser tylko pod nasz plik."""
import html
import re
import sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent


def inline(t: str) -> str:
    t = html.escape(t, quote=False)
    t = re.sub(r"`([^`]+)`", r"<code>\1</code>", t)
    t = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", t)
    return t


def md(src: str) -> str:
    out, lista, kod, kodbuf = [], None, False, []
    for l in src.splitlines():
        if l.strip().startswith("```"):
            if kod:
                out.append("<pre>" + html.escape("\n".join(kodbuf)) + "</pre>"); kodbuf = []
            else:
                if lista: out.append(f"</{lista}>"); lista = None
            kod = not kod; continue
        if kod:
            kodbuf.append(l.rstrip()[3:] if l.startswith("   ") else l.rstrip()); continue
        if l.startswith("# "):
            out.append(f"<h1>{inline(l[2:])}</h1>"); continue
        if l.startswith("## "):
            if lista: out.append(f"</{lista}>"); lista = None
            if l[3:].startswith(("Krok 3 ", "Bezpieczeństwo")):
                out.append('<div class="pb"></div>')
            m = re.match(r"Krok (\w+) — (.*)", l[3:])
            out.append(f'<h2><span class="nr">{m.group(1)}</span>{inline(m.group(2))}</h2>' if m else f"<h2>{inline(l[3:])}</h2>")
            continue
        m = re.match(r"^(- |\d+\. )(.*)", l)
        if m:
            t = "ol" if m.group(1)[0].isdigit() else "ul"
            if lista != t:
                if lista: out.append(f"</{lista}>")
                out.append(f"<{t}>"); lista = t
            out.append(f"<li>{inline(m.group(2))}"); continue
        if l.startswith("  ") and lista and l.strip():
            out.append(" " + inline(l.strip())); continue
        if not l.strip():
            out.append(""); continue
        if lista: out.append(f"</{lista}>"); lista = None
        if out and out[-1].startswith("<p>") and out[-1].endswith("</p>"):
            out[-1] = out[-1][:-4] + " " + inline(l) + "</p>"
        else:
            out.append(f"<p>{inline(l)}</p>")
    if lista: out.append(f"</{lista}>")
    return "\n".join(out)


CSS = """
@page{size:A4;margin:0}
:root{--bg:#0a0a0a;--p:#121212;--l:#262626;--acc:#c8ff00;--t:#e6e6e6;--m:#8a8a8a}
*{box-sizing:border-box}
html,body{background:var(--bg);margin:0}
body{color:var(--t);font:13.5px/1.5 Inter,sans-serif;padding:44px 56px;-webkit-print-color-adjust:exact;print-color-adjust:exact}
.top{display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid var(--l);padding-bottom:14px;margin-bottom:20px}
.logo{font-weight:900;font-size:30px;letter-spacing:-.03em}.logo span{color:var(--acc)}
.tag{font:12px "JetBrains Mono",monospace;color:var(--acc);border:1px solid rgba(200,255,0,.4);padding:6px 10px}
h1{font-size:32px;font-weight:900;letter-spacing:-.03em;line-height:1.1;margin:0 0 12px}
h1+p{font-size:17px;color:#c4c4c4}
h2{font-size:19px;font-weight:800;margin:20px 0 8px;display:flex;align-items:center;gap:12px;break-after:avoid}
.nr{font:700 14px "JetBrains Mono",monospace;color:#0a0a0a;background:var(--acc);min-width:34px;height:30px;display:inline-flex;align-items:center;justify-content:center;padding:0 8px}
p,li{color:#cfcfcf}
ul,ol{padding-left:22px;margin:6px 0}li{margin:3px 0}li::marker{color:var(--acc)}
b{color:#fff}
code{font:13px "JetBrains Mono",monospace;color:var(--acc);background:rgba(200,255,0,.07);padding:1px 5px}
pre{font:12.5px/1.6 "JetBrains Mono",monospace;background:var(--p);border:1px solid var(--l);border-left:3px solid var(--acc);padding:10px 16px;margin:8px 0;white-space:pre-wrap;color:#eaeaea;break-inside:avoid}
.pb{break-before:page;height:30px}
.foot{margin-top:36px;border-top:1px solid var(--l);padding-top:14px;font:12px "JetBrains Mono",monospace;color:var(--m)}
"""

if __name__ == "__main__":
    body = md((R / "INSTALL.md").read_text(encoding="utf-8"))
    doc = f"""<!doctype html><html lang="pl"><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;800;900&family=JetBrains+Mono:wght@400;700&display=swap" rel="stylesheet">
<style>{CSS}</style></head><body>
<div class="top"><div class="logo">Syntia<span>_</span>Starter</div><div class="tag">// INSTALL · v0.1</div></div>
{body}
<div class="foot">&gt; Linux · VPS albo mini PC · licencja MIT</div></body></html>"""
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else R / "docs" / "instalacja.html"
    out.write_text(doc, encoding="utf-8")
    print(out)
