#!/usr/bin/env python3
"""Build assets/data/<dialect>/proverbs.json from tools/proverbs/<dialect>.tsv.

Each puzzle word is normalized exactly like the crossword tiles; words of one or two
letters start revealed. Order is shuffled with a fixed seed so neighbouring days differ.

    python3 tools/proverbs/build_proverbs.py
"""
import json
import random
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "tools" / "crossword_generator"))
from kurdish import normalize  # noqa: E402

PUNCT = "،,.!?؟:;«»\"'"
MAX_WORD = 12  # letters a wheel can hold comfortably


def build(dialect: str, folder: str):
    out = []
    for line in (HERE / f"{dialect}.tsv").read_text(encoding="utf-8").splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        text, clue = line.split("\t")[:2]
        raw = [w.strip(PUNCT) for w in text.split()]
        words = [normalize(w, dialect) for w in raw]
        if not all(words):
            raise SystemExit(f"{dialect}: cannot read every word of {text}: {raw}")
        too_long = [w for w in words if len(w) > MAX_WORD]
        if too_long:
            raise SystemExit(f"{dialect}: word too long for the wheel {too_long} in {text}")
        out.append({"text": text.strip(), "clue": clue.strip(), "words": words})
    random.Random(17).shuffle(out)
    dest = ROOT / "assets" / "data" / folder / "proverbs.json"
    dest.write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"{dialect}: {len(out)} proverbs -> {dest.relative_to(ROOT)}")


if __name__ == "__main__":
    build("sorani", "sorani")
    build("kurmanji", "kurmanji")
