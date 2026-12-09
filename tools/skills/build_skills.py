#!/usr/bin/env python3
"""Writes assets/data/skills.json from skills_content.py and checks it.

    python3 tools/skills/build_skills.py
"""
import json
from pathlib import Path

from skills_content import SKILLS as SKILLS_1
from skills_content_2 import SKILLS_2

SKILLS = SKILLS_1 + SKILLS_2

ROOT = Path(__file__).resolve().parents[2]
ids = set()
out = []
for s in SKILLS:
    assert s["id"] not in ids, s["id"]
    ids.add(s["id"])
    for lang in ("ckb", "kmr"):
        assert len(s[lang]) == 6 and all(x.strip() for x in s[lang]), (s["id"], lang)
    out.append({
        "id": s["id"], "icon": s["icon"], "colors": s["c"],
        "sorani": dict(zip(["title", "tagline", "why", "tip1", "tip2", "tip3"], s["ckb"]), source=s["src_ckb"]),
        "kurmanji": dict(zip(["title", "tagline", "why", "tip1", "tip2", "tip3"], s["kmr"]), source=s["src_kmr"]),
    })
titles = [o["sorani"]["title"] for o in out]
assert len(set(titles)) == len(titles)
(ROOT / "assets/data/skills.json").write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
print(len(out), "skills; icons:", sorted({o["icon"] for o in out}))
