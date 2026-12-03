#!/usr/bin/env python3
"""Apply a returned word review spreadsheet (docs/word_review/<d>_review.xlsx) to the game data.

  python tools/crossword_generator/apply_review.py sorani path/to/returned_sorani_review.xlsx

For each row with a VERDICT:
  Remove -> word added to wordlists/<d>_block.txt (out of the game, grid and bonus)
  Fix    -> corrected spelling: old word blocked, new spelling added to wordlists/<d>_core.txt
            corrected meaning(s): written to wordlists/reviewed_<d>.tsv (replaces Wiktionary/draft in the app)
  OK     -> if the row had only a DRAFT meaning and no correction, the draft becomes a confirmed meaning
Afterwards run build_dictionary.py, generate.py and build_glossary.py.
"""
from __future__ import annotations

import sys
from pathlib import Path

from kurdish import normalize

HERE = Path(__file__).resolve().parent


def main():
    d, path = sys.argv[1], sys.argv[2]
    from openpyxl import load_workbook

    ws = load_workbook(path, read_only=True)["Puzzle words"]
    rows = ws.iter_rows(values_only=True)
    head = [str(h or "") for h in next(rows)]
    col = {h.split(" ")[0].split(":")[0].lower(): i for i, h in enumerate(head)}

    def get(r, name):
        v = r[col[name]] if col.get(name) is not None and col[name] < len(r) else None
        return str(v).strip() if v is not None else ""

    def norm(w):
        return normalize(w.lower() if d == "kurmanji" else w, d)

    block, core, reviewed, approved = [], [], [], []
    for r in rows:
        word = get(r, "word")
        verdict = get(r, "verdict").lower()
        if not word or not verdict:
            continue
        fix_sp = str(r[head.index("corrected spelling")] or "").strip()
        ku = r[head.index("corrected meaning (Kurdish)")] or ""
        en = r[head.index("corrected meaning (English)")] or ""
        if verdict == "remove":
            block.append(word)
        elif verdict == "fix":
            if fix_sp and norm(fix_sp) and norm(fix_sp) != norm(word):
                block.append(word)
                core.append(fix_sp)
            target = fix_sp or word
            approved.append(target)
            if ku or en:
                reviewed.append((target, str(en).strip(), str(ku).strip()))
        elif verdict == "ok":
            approved.append(word)  # a real word: allowed in puzzle grids (verify.py)
            dr_en, dr_ku = get(r, "draft_en"), get(r, "draft_ku")
            has_wikt = get(r, "english") or get(r, "kurdish")  # dictionary meaning present
            if not has_wikt and (dr_en or dr_ku):
                reviewed.append((word, dr_en, dr_ku))
    wl = HERE / "wordlists"
    if block:
        with open(wl / f"{d}_block.txt", "a", encoding="utf-8", newline="\n") as f:
            f.write(f"\n# removed in review ({Path(path).name})\n" + "\n".join(block) + "\n")
    if core:
        with open(wl / f"{d}_core.txt", "a", encoding="utf-8", newline="\n") as f:
            f.write(f"\n# added in review ({Path(path).name})\n" + "\n".join(core) + "\n")
    if approved:
        with open(wl / f"approved_{d}.txt", "a", encoding="utf-8", newline="\n") as f:
            f.write(f"\n# approved in review ({Path(path).name})\n" + "\n".join(approved) + "\n")
    if reviewed:
        p = wl / f"reviewed_{d}.tsv"
        new = not p.exists()
        with open(p, "a", encoding="utf-8", newline="\n") as f:
            if new:
                f.write("# word\tenglish\tkurdish   (confirmed by the reviewer)\n")
            for w, e, k in reviewed:
                f.write(f"{w}\t{e}\t{k}\n")
    print(f"{d}: removed {len(block)}, new spellings {len(core)}, approved {len(approved)}, "
          f"confirmed meanings {len(reviewed)}")


if __name__ == "__main__":
    main()
