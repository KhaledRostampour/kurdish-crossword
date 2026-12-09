#!/usr/bin/env python3
"""Extract Kurmanji proverbs (Gotinên pêşiyan) and their meanings from a ku.wiktionary dump.

Source: https://dumps.wikimedia.org/kuwiktionary/  (CC BY-SA 4.0; credit Wiktionary contributors,
link back to each page; the page URL is kept per row).

  python tools/proverbs/extract_kmr_proverbs.py kuwiktionary-latest-pages-articles.xml.bz2

Output: tools/proverbs/sources/kmr_wiktionary_proverbs.tsv  (proverb, meaning, url)
The meaning is the page's first definition line(s), wiki markup removed; empty if the page has none.
"""
from __future__ import annotations

import bz2
import html
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
SECTION = re.compile(r"^==\s*\{\{ziman\|ku\}\}\s*==\s*$", re.M)
OTHER_LANG = re.compile(r"^==\s*\{\{ziman\|", re.M)
HEAD = re.compile(r"^===\s*Gotineke pêşiyan\s*\d*\s*===\s*$", re.M)


def pages(path):
    title, ns, buf, intext = None, "", [], False
    with bz2.open(path, "rt", encoding="utf-8", errors="ignore") as f:
        for line in f:
            if "<title>" in line:
                title = html.unescape(line.strip()[7:-8])
            elif "<ns>" in line:
                ns = line.strip()
            if "<text" in line:
                intext, buf = True, [line[line.find(">") + 1:]]
            elif intext:
                buf.append(line)
            if intext and "</text>" in line:
                intext = False
                if ns == "<ns>0</ns>":
                    yield title, html.unescape("".join(buf))


BOILERPLATE = re.compile(r"^(gotinek[ea] pêşiyan( a kurdî)?|metelok|biwêj)\.?$", re.I)


def clean(s: str) -> str:
    s = re.sub(r"<ref[^>]*/>|<ref[^>]*>.*?</ref>", "", s, flags=re.S)  # citations
    for _ in range(3):  # nested templates
        s = re.sub(r"\{\{[^{}]*\}\}", "", s)
    s = re.sub(r"\[\[(?:[^\]|]*\|)?([^\]]*)\]\]", r"\1", s)  # [[target|label]] -> label
    s = re.sub(r"<[^>]+>", "", s)
    s = s.replace("'''", "").replace("''", "")
    return re.sub(r"\s+", " ", s).strip(" ;:,")


def meaning_of(section: str) -> str:
    m = HEAD.search(section)
    if not m:
        return ""
    body = section[m.end():]
    nxt = re.search(r"^===", body, re.M)
    body = body[: nxt.start()] if nxt else body
    defs = [clean(l[1:]) for l in body.splitlines() if l.startswith("#") and not l.startswith(("#:", "#*"))]
    return " / ".join(d for d in defs if d and not BOILERPLATE.match(d))


def main():
    rows = []
    for title, text in pages(sys.argv[1]):
        m = SECTION.search(text)
        if not m:
            continue
        sec = text[m.end():]
        o = OTHER_LANG.search(sec)
        sec = sec[: o.start()] if o else sec
        if not HEAD.search(sec):
            continue
        url = "https://ku.wiktionary.org/wiki/" + urllib.parse.quote(title.replace(" ", "_"))
        rows.append((title.strip(), meaning_of(sec), url))
    out = HERE / "sources" / "kmr_wiktionary_proverbs.tsv"
    out.parent.mkdir(parents=True, exist_ok=True)
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        f.write("# proverb\tmeaning\turl   (ku.wiktionary.org, CC BY-SA 4.0, Wiktionary contributors)\n")
        for p, mn, u in sorted(rows):
            f.write(f"{p}\t{mn}\t{u}\n")
    with_m = sum(1 for r in rows if r[1])
    print(f"{len(rows)} proverbs, {with_m} with a meaning -> {out}")


if __name__ == "__main__":
    main()
