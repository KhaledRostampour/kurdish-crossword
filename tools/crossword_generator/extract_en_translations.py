#!/usr/bin/env python3
"""Pull Kurdish translations out of the English Wiktionary (kaikki.org wiktextract JSONL, streamed).

Every English entry's translation table that lists a Central Kurdish (ckb) or Northern Kurdish
(kmr / ku) word gives that Kurdish word an English meaning: the English headword + its gloss.
Source: en.wiktionary (CC BY-SA 4.0) via kaikki.org.

  curl -sL https://kaikki.org/dictionary/English/kaikki.org-dictionary-English.jsonl | \
      python tools/crossword_generator/extract_en_translations.py

Output: sources/en_translations_ckb.tsv, sources/en_translations_kmr.tsv
        (kurdish word as written, english headword, english sense gloss, en.wiktionary url)
"""
from __future__ import annotations

import json
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
CODES = {"ckb": "ckb", "kmr": "kmr", "ku": "kmr"}


def main():
    out = {"ckb": [], "kmr": []}
    seen = set()
    n = 0
    for line in sys.stdin.buffer:
        n += 1
        if b'"ckb"' not in line and b'"kmr"' not in line and b'"ku"' not in line:
            continue
        j = json.loads(line)
        if j.get("lang_code") != "en":
            continue
        head = j.get("word", "")
        for t in j.get("translations") or []:
            code = CODES.get(t.get("code") or t.get("lang_code") or "")
            word = (t.get("word") or "").strip()
            if not code or not word:
                continue
            if code == "kmr" and t.get("code") == "ku" and any("؀" <= c <= "ۿ" for c in word):
                code = "ckb"  # older tables put Sorani under "ku" in Arabic script
            sense = (t.get("sense") or "").strip()
            k = (code, word, head)
            if k in seen:
                continue
            seen.add(k)
            url = "https://en.wiktionary.org/wiki/" + urllib.parse.quote(head.replace(" ", "_")) + "#English"
            out[code].append((word, head, sense, url))
    for code, rows in out.items():
        p = HERE / "sources" / f"en_translations_{code}.tsv"
        with open(p, "w", encoding="utf-8", newline="\n") as f:
            f.write("# kurdish\tenglish_headword\tenglish_sense\turl   (en.wiktionary translation tables via kaikki.org, CC BY-SA 4.0)\n")
            for r in rows:
                f.write("\t".join(x.replace("\t", " ") for x in r) + "\n")
        print(f"{code}: {len(rows)} translations -> {p.name}", file=sys.stderr)
    print(f"read {n} English entries", file=sys.stderr)


if __name__ == "__main__":
    main()
