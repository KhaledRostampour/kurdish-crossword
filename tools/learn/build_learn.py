#!/usr/bin/env python3
"""Writes assets/data/<dialect>/learn.json from learn_content.py.

    python3 tools/learn/build_learn.py

Letter lessons practise their example words plus the hand-picked "extra" words.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/crossword_generator"))
from kurdish import normalize  # noqa: E402
from learn_content import KURMANJI, SORANI  # noqa: E402
from learn_content_2 import KURMANJI_2, SORANI_2, UNITS  # noqa: E402
from learn_content_3 import KURMANJI_3, SORANI_3, UNITS_3  # noqa: E402
from learn_content_4 import KURMANJI_4, SORANI_4, UNITS_4  # noqa: E402

UNITS.update(UNITS_3)
UNITS.update(UNITS_4)

def build(dialect, lessons):
    out = []
    for les in lessons:
        unit = les.get("unit") or ("letters" if les.get("new") else "reading")
        practice = []
        for p in les.get("practice", []):
            w = normalize(p[0], dialect)
            assert w, (dialect, les["id"], p)
            item = {"w": w, "en": p[1]}
            if len(p) > 2:
                item["ctx"] = p[2]
            practice.append(item)
        if not practice:
            for c in les["cards"]:
                if c["k"] == "letter":
                    w = normalize(c["ex"], dialect)
                    assert w, (dialect, c)
                    practice.append({"w": w, "en": c["exEn"]})
            for p in les.get("extra", []):
                w = normalize(p[0], dialect)
                assert w, (dialect, p)
                practice.append({"w": w, "en": p[1]})
        for c in les["cards"]:
            # prose uses the everyday ه; tiles and letter cards keep ھ
            for key in ("h", "b", "note", "s"):
                if key in c and dialect == "sorani":
                    c[key] = c[key].replace("ھ", "ه")
            for key in ("g", "ex", "w", "s", "h", "b", "title"):
                assert key not in c or c[key].strip(), (les["id"], c)
        out.append({k: v for k, v in {
            "id": les["id"], "icon": les["icon"], "title": les["title"].replace("ھ", "ه") if dialect == "sorani" else les["title"], "titleEn": les["titleEn"],
            "review": les.get("review", False),
            "unit": unit, "unitTitle": UNITS[unit][0 if dialect == "sorani" else 1], "unitEn": UNITS[unit][2], "cards": les["cards"], "practice": practice,
        }.items()})
        print(dialect, les["id"], " ".join(p["w"] + "=" + p["en"] for p in practice))
    ids = [o["id"] for o in out]
    assert len(set(ids)) == len(ids)
    (ROOT / f"assets/data/{dialect}/learn.json").write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")


build("sorani", SORANI + SORANI_2 + SORANI_3 + SORANI_4)
build("kurmanji", KURMANJI + KURMANJI_2 + KURMANJI_3 + KURMANJI_4)
