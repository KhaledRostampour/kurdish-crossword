#!/usr/bin/env python3
"""Writes assets/data/<dialect>/challenge.json from tools/challenge/sources/challenge_<ckb|kmr>.tsv.

    python3 tools/challenge/build_challenge.py

TSV columns: id, cat, prompt, answer, image, fact, info, level, source_url (header row first; info and level optional).
cat is one of place, history, person, author, book, science, culture, nature, quote.
answer is one word (3 to 10 letters) in the dialect's spelling; image is an optional
phase picture id from assets/images/phases. Rows are played in file order (easy to hard).
"""
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/crossword_generator"))
from kurdish import normalize  # noqa: E402

CATS = {"place", "history", "person", "author", "book", "science", "culture", "nature", "quote", "space", "body", "tech", "geo", "food", "mind"}
PHASES = {p.stem for p in (ROOT / "assets/images/phases").glob("*.webp")}


def _leak_key(t):
    t = t.replace("ھ", "ه").replace("ي", "ی").replace("ك", "ک").replace("\u200c", "").lower()
    return re.sub(r"[^\w]", "", t)


def build(code, dialect):
    src = ROOT / f"tools/challenge/sources/challenge_{code}.tsv"
    if not src.exists():
        print("missing", src)
        return
    out, seen, skipped = [], set(), []
    with src.open(encoding="utf-8", newline="") as f:
        for row in csv.DictReader(f, delimiter="\t"):
            prompt = (row.get("prompt") or "").strip()
            raw = (row.get("answer") or "").strip()
            cat = (row.get("cat") or "").strip().lower()
            img = (row.get("image") or "").strip() or None
            fact = (row.get("fact") or "").strip()
            info = (row.get("info") or "").strip()
            lv = (row.get("level") or "").strip().lower()
            ans = normalize(raw, dialect) if raw and " " not in raw else None
            n = len(ans) if ans else 0
            why = None
            if not prompt or not ans:
                why = "no prompt/answer or not one word"
            elif not 2 <= n <= 10:
                why = f"answer length {n}"
            elif cat not in CATS:
                why = f"cat {cat}"
            elif img and img not in PHASES:
                why = f"image {img}"
            elif (prompt, ans) in seen:
                why = "duplicate"
            if why:
                skipped.append((row.get("id"), raw, why))
                continue
            ak = _leak_key(raw)
            if len(ak) >= 3 and ak in _leak_key(prompt):
                print("  warning: answer appears in prompt", row.get("id"), raw)
            seen.add((prompt, ans))
            if dialect == "sorani":
                prompt = prompt.replace("ھ", "ه")
                fact = fact.replace("ھ", "ه")
                info = info.replace("ھ", "ه")
            item = {"id": f"{code}_{len(out) + 1:03d}", "cat": cat, "q": prompt, "a": ans}
            if img:
                item["img"] = img
            if fact:
                item["fact"] = fact
            if info:
                item["info"] = info
            if lv in ("easy", "medium", "hard"):
                item["lv"] = lv
            out.append(item)
    (ROOT / f"assets/data/{dialect}/challenge.json").write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    cats = {}
    for o in out:
        cats[o["cat"]] = cats.get(o["cat"], 0) + 1
    print(dialect, len(out), "steps", dict(sorted(cats.items())), "skipped", len(skipped))
    for s in skipped:
        print("  skip", *s)


build("ckb", "sorani")
build("kmr", "kurmanji")
