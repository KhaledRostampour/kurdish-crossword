#!/usr/bin/env python3
"""Writes assets/data/<dialect>/gulcin.json from tools/gulcin/sources/<code>_gulcin.tsv (written by curate.py).

TSV columns: text, author, work, author_death_year, licence, source_url[, kind].
Verse lines may be separated by a literal \\n, " / " or "|". Rows whose licence says
"permission" are marked modern (hidden by gulcinIncludeModern = false in the app).
Every item gets one of the painted place pictures as its background.

    python3 tools/gulcin/build_gulcin.py
"""
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/crossword_generator"))
from family_filter import KU_BAD  # noqa: E402

MAX_CHARS = 420


def backgrounds():
    return sorted(p.stem for p in (ROOT / "assets/images/phases").glob("*.webp"))


def build(dialect, code):
    src = ROOT / f"tools/gulcin/sources/{code}_gulcin.tsv"
    if not src.exists():
        print(dialect, "no source yet")
        return
    bgs = backgrounds()
    out, seen = [], set()
    rows = [r.split("\t") for r in src.read_text(encoding="utf-8").splitlines() if r.strip() and not r.startswith("#")]
    head = [h.strip().lower() for h in rows[0]]
    col = {h: i for i, h in enumerate(head)}
    for r in rows[1:]:
        get = lambda k: r[col[k]].strip() if k in col and col[k] < len(r) else ""  # noqa: E731
        text = get("text").strip('"')
        text = re.sub(r"\s*(\\n| / |\|)\s*", "\n", text).strip()
        if dialect == "sorani":
            text = text.replace("ھ", "ه")  # prose uses the ordinary he; ھ is only for puzzle tiles
        if not text or len(text) > MAX_CHARS:
            continue
        if KU_BAD[dialect].search(text):
            continue
        key = re.sub(r"\W", "", text)
        if key in seen:
            continue
        seen.add(key)
        kind = get("kind") or ("poem" if "\n" in text else "saying")
        iid = hashlib.sha1(text.encode()).hexdigest()[:10]
        modern = "permission" in get("licence").lower()
        author = get("author").replace("ھ", "ه")
        # category chips in the app: Kurdish poems, new poets, proverbs, wise words
        if kind == "proverb" or author in ("پەندی پێشینان", "Gotina pêşiyan a kurdî"):
            cat = "proverb"
        elif kind.startswith("poem"):
            cat = "modern" if modern or kind == "poem_modern" else "poem"
        else:
            cat = "wisdom"
        out.append({
            "id": iid, "text": text, "author": author, "work": get("work"), "cat": cat,
            "kind": "poem" if kind.startswith("poem") else "saying",
            "modern": modern,
            "bg": bgs[int(iid, 16) % len(bgs)],
        })
    import random
    random.Random(11).shuffle(out)
    # spread the poems evenly between the sayings, starting with a poem
    poems = [o for o in out if o["kind"] == "poem"]
    others = [o for o in out if o["kind"] != "poem"]
    if poems and others:
        step = len(out) / len(poems)
        slots = {int(i * step) for i in range(len(poems))}
        pi, oi, mixed = iter(poems), iter(others), []
        for i in range(len(out)):
            mixed.append(next(pi) if i in slots else next(oi, None) or next(pi))
        out = mixed
    (ROOT / f"assets/data/{dialect}/gulcin.json").write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    from collections import Counter
    print(dialect, dict(Counter(o["cat"] for o in out)))
    print(dialect, len(out), "items;", sum(o["modern"] for o in out), "modern;", sum(o["kind"] == "poem" for o in out), "poems")


build("sorani", "ckb")
build("kurmanji", "kmr")
