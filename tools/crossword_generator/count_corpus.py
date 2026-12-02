#!/usr/bin/env python3
"""Count word forms in Wikimedia XML dumps (frequency source for build_dictionary.py).

Only counts are kept (no text). Dumps: https://dumps.wikimedia.org/ (CC BY-SA).

  python tools/crossword_generator/count_corpus.py sorani   ckbwiki-latest-pages-articles.xml.bz2 [more dumps]
  python tools/crossword_generator/count_corpus.py kurmanji kuwiki-latest-pages-articles.xml.bz2

Output: sources/<ckb|kmr>_wikidump_counts.tsv   normalized form, count, lowercase count
(lowercase count only matters for Kurmanji: names are written capitalised).
"""
from __future__ import annotations

import bz2
import html
import re
import sys
from collections import Counter
from pathlib import Path

from kurdish import normalize

HERE = Path(__file__).resolve().parent
CODE = {"sorani": "ckb", "kurmanji": "kmr"}
TOKEN = {
    "sorani": re.compile(r"[ؠ-ي٠-ۿ‌]+"),
    "kurmanji": re.compile(r"[A-Za-zÇçÊêÎîŞşÛû]+"),
}
_TEMPLATE = re.compile(r"\{\{[^{}]*\}\}")
_STRIP = re.compile(
    r"<ref[^>]*/>|<ref[^>]*>.*?</ref>|<!--.*?-->|<[^>]+>|\{\|.*?\|\}"
    r"|\[\[(?:File|Image|Wêne|Dosya|Kategorî|Category|پەڕگە|وێنە|پۆل):[^\]]*\]\]"
    r"|\[https?://[^\]]*\]|https?://\S+|^[|!].*$",
    re.S | re.M,
)
MIN_COUNT = 2


def strip_markup(text: str) -> str:
    text = html.unescape(text)
    for _ in range(4):  # nested templates
        new = _TEMPLATE.sub(" ", text)
        if new == text:
            break
        text = new
    return _STRIP.sub(" ", text)


def iter_texts(path: str):
    in_text, buf = False, []
    with bz2.open(path, "rt", encoding="utf-8", errors="ignore") as f:
        for line in f:
            if not in_text:
                i = line.find("<text")
                if i < 0:
                    continue
                in_text = True
                line = line[line.find(">", i) + 1:]
            j = line.find("</text>")
            if j >= 0:
                buf.append(line[:j])
                in_text = False
                yield strip_markup("".join(buf))
                buf = []
            else:
                buf.append(line)


def main():
    dialect, dumps = sys.argv[1], sys.argv[2:]
    tok = TOKEN[dialect]
    total, lower = Counter(), Counter()
    for d in dumps:
        for text in iter_texts(d):
            for t in tok.findall(text):
                w = normalize(t.lower() if dialect == "kurmanji" else t, dialect)
                if w and len(w) >= 2:
                    total[w] += 1
                    if t[0].islower():
                        lower[w] += 1
    out = HERE / "sources" / f"{CODE[dialect]}_wikidump_counts.tsv"
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        f.write(f"# form\tcount\tlowercase  (Wikimedia dumps: {', '.join(Path(d).name for d in dumps)}; CC BY-SA)\n")
        for w, n in total.most_common():
            if n < MIN_COUNT:
                break
            f.write(f"{w}\t{n}\t{lower[w]}\n")
    print(f"{dialect}: {len(total)} forms, wrote {out}")


if __name__ == "__main__":
    main()
