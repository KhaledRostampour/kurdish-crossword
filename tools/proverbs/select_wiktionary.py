#!/usr/bin/env python3
"""Pick puzzle-friendly proverbs from a Wiktionary dump TSV (proverb, meaning, url).

Keeps 3–9 words that the wheel can hold, with a usable explanation (first sentence becomes the
clue), and drops anything the family filter rejects. Output: tools/proverbs/<dialect>_wiktionary.tsv
(proverb, clue, url), which build_proverbs.py appends after the hand-written list.

    python3 tools/proverbs/select_wiktionary.py kurmanji tools/proverbs/sources/kmr_wiktionary_proverbs.tsv
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "crossword_generator"))
from family_filter import BLOCK, KU_BAD  # noqa: E402
from kurdish import normalize  # noqa: E402

PUNCT = "،,.!?؟:;«»\"'"
PLACEHOLDER = re.compile(r"^gotin\w* pêşiyan\w*( a| ya| ên)? kurd\w*\.?$", re.I)


def main(dialect: str, src: str):
    blk = set(BLOCK[dialect])
    seen, out = set(), []
    for line in Path(src).read_text(encoding="utf-8").splitlines():
        if line.startswith("#"):
            continue
        r = line.split("\t")
        if len(r) < 2:
            continue
        p, m = r[0].strip(), r[1].strip().lstrip("#").strip()
        url = r[2].strip() if len(r) > 2 else ""
        if not m or re.search(r"[()/…\[\]0-9]", p):
            continue
        ws = [w.strip(PUNCT) for w in p.replace(";", " ").split()]
        ws = [w for w in ws if w]
        if not 3 <= len(ws) <= 9:
            continue
        n = [normalize(w, dialect) for w in ws]
        if not all(n) or any(len(x) > 12 for x in n) or any(x in blk for x in n):
            continue
        if KU_BAD[dialect].search(p) or KU_BAD[dialect].search(m):
            continue
        clue = re.split(r"(?<=[.!?؟])\s*| / ", m)[0].strip()
        if not 12 <= len(clue) <= 170:
            continue
        # placeholder pages ("Gotineke pêşiyan a kurdî.") and clues that only repeat the proverb
        if PLACEHOLDER.search(clue):
            continue
        cw = {normalize(w.strip(PUNCT), dialect) for w in clue.split()}
        if len(cw & set(n)) >= 0.6 * len(set(n)):
            continue
        clue = clue[0].upper() + clue[1:]
        key = " ".join(n)
        if key in seen:
            continue
        seen.add(key)
        out.append(f"{p}\t{clue}\t{url}")
    dest = HERE / f"{dialect}_wiktionary.tsv"
    dest.write_text("# proverb\tclue (from the Wiktionary explanation)\turl — Wiktionary contributors, CC BY-SA 4.0\n"
                    + "\n".join(out) + "\n", encoding="utf-8")
    print(f"{dialect}: {len(out)} proverbs -> {dest.name}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
