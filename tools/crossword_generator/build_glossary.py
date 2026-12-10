#!/usr/bin/env python3
"""Build the in-app glossary and the word review spreadsheets.

Inputs (per dialect):
  assets/data/<d>/levels.json               every grid and bonus word
  wordlists/<d>_dictionary.tsv              tier, difficulty, frequency, source, part of speech
  sources/meanings_<d>.tsv                  Wiktionary meanings + Wiktionary/Wikipedia links (extract_meanings.py)
  wordlists/drafts_<d>.tsv                  DRAFT meanings written for review (+ "suspect" flags)
  wordlists/reviewed_<d>.tsv                meanings confirmed by the reviewer (apply_review.py); win over everything
  wordlists/cross_<d>.tsv                   the word in the other dialect ("alt")

Outputs:
  assets/data/<d>/glossary.json             {"WORD": {"en", "ku", "alt", "wikt", "wiki", "draft": true?}}, empty keys left out
  docs/word_review/<d>_review.xlsx          one row per puzzle word, sorted by first level, with review columns

  python tools/crossword_generator/build_glossary.py
"""
from __future__ import annotations

import json
from pathlib import Path

from kurdish import normalize, to_display
from verify import verified_set

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
VERDICTS = ["OK", "Remove", "Fix"]


def read_tsv(path: Path) -> list[list[str]]:
    if not path.exists():
        return []
    return [l.rstrip("\n").split("\t") for l in path.read_text(encoding="utf-8").splitlines()
            if l.strip() and not l.startswith("#")]


def key(word: str, d: str):
    return normalize(word.strip().lower() if d == "kurmanji" else word.strip(), d)


def load(d: str):
    levels = json.loads((ROOT / "assets" / "data" / d / "levels.json").read_text(encoding="utf-8"))
    first, uses, bonus = {}, {}, set()
    for lv in levels:
        for w in lv["words"]:
            first.setdefault(w["w"], lv["n"])
            uses[w["w"]] = uses.get(w["w"], 0) + 1
        bonus.update(lv.get("bonus", []))
    dic = {r[0]: r for r in read_tsv(HERE / "wordlists" / f"{d}_dictionary.tsv")}
    mean = {r[0]: r for r in read_tsv(HERE / "sources" / f"meanings_{d}.tsv")}
    drafts = {}
    from verify import draft_rows

    for r in draft_rows(d):
        k = key(r[0], d)
        if k:
            drafts[k] = r
    reviewed = {}
    for r in read_tsv(HERE / "wordlists" / f"reviewed_{d}.tsv"):
        k = key(r[0], d)
        if k:
            reviewed[k] = (r + ["", ""])[1:3]
    return levels, first, uses, bonus, dic, mean, drafts, reviewed


def load_cross(d: str) -> dict:
    """wordlists/cross_<d>.tsv: word<TAB>the same word in the other dialect (Kurmanji in Latin
    script for Sorani words, Sorani script for Kurmanji words); several separated by "; "."""
    out = {}
    for r in read_tsv(HERE / "wordlists" / f"cross_{d}.tsv"):
        if len(r) >= 2 and r[1].strip():
            k = key(r[0], d)
            if k:
                out[k] = r[1].strip()
    return out


def tidy_en(en: str) -> str:
    """Drop a gloss that only repeats the start of a fuller one: "new; new (recently made)" ->
    "new (recently made)"; also drops exact duplicates (case-insensitive)."""
    parts = [p.strip() for p in en.split(";") if p.strip()]
    keep = []
    for p in parts:
        pl = p.lower()
        if any(q != p and q.lower().startswith(pl + " (") for q in parts):
            continue
        if any(pl == k.lower() for k in keep):
            continue
        keep.append(p)
    return "; ".join(keep)


def glossary(d: str, words, mean, drafts, reviewed) -> dict:
    out = {}
    cross = load_cross(d)
    for w in sorted(words):
        e = {}
        m = mean.get(w)
        if m:
            if m[3]:
                e["en"] = tidy_en(m[3])
            if m[4]:
                e["ku"] = m[4]
            if m[5]:
                e["wikt"] = m[5]
            if m[6]:
                e["wiki"] = m[6]
        rv = reviewed.get(w)
        if rv and (rv[0] or rv[1]):  # reviewer's meaning replaces everything else
            if rv[0]:
                e["en"] = rv[0]
            if rv[1]:
                e["ku"] = rv[1]
        elif "en" not in e or "ku" not in e:
            # a draft fills whichever meaning the open sources left empty
            dr = drafts.get(w)
            if dr and not dr[3].strip():
                filled = False
                if dr[1] and "en" not in e:
                    e["en"] = dr[1]
                    filled = True
                if dr[2] and "ku" not in e:
                    e["ku"] = dr[2]
                    filled = True
                if filled:
                    e["draft"] = True
        if cross.get(w):
            e["alt"] = cross[w]
        out[w] = e
    return out


def review_sheet(d: str, first, uses, dic, mean, drafts, verified):
    from openpyxl import Workbook
    from openpyxl.styles import Alignment, Font, PatternFill
    from openpyxl.worksheet.datavalidation import DataValidation

    wb = Workbook()
    ws = wb.active
    ws.title = "Puzzle words"
    if d == "sorani":
        ws.sheet_view.rightToLeft = True
    head = ["word", "status", "first_level", "grid_uses", "tier", "difficulty", "part_of_speech", "source",
            "corpus_freq", "english (dictionaries)", "kurdish (dictionaries)", "meaning sources",
            "draft_en (TO VERIFY)", "draft_ku (TO VERIFY)", "suspect (my flag)", "wiktionary", "wikipedia",
            "VERDICT: OK / Remove / Fix", "corrected spelling", "corrected meaning (Kurdish)",
            "corrected meaning (English)", "notes"]
    ws.append(head)
    for c in ws[1]:
        c.font = Font(bold=True, color="FFFFFF")
        c.fill = PatternFill("solid", fgColor="13804F")
        c.alignment = Alignment(wrap_text=True, vertical="center")
    for c in ws[1][12:15]:
        c.fill = PatternFill("solid", fgColor="D9891A")  # my drafts / flags in orange
    for c in ws[1][17:22]:
        c.fill = PatternFill("solid", fgColor="1F78B4")  # reviewer's columns in blue
    pale = PatternFill("solid", fgColor="FDE7C8")
    # 1) puzzle words, in the order players meet them; 2) unverified words (bonus only), most frequent first
    puzzle = sorted(first, key=lambda w: (first[w], w))
    unver = sorted((w for w in dic if w not in first and w not in verified), key=lambda w: -int(dic[w][3] or 0))
    for status, rows in (("puzzle", puzzle), ("unverified (bonus only)", unver)):
        for w in rows:
            r = dic.get(w, [w, "", "", "", "", ""])
            m = (mean.get(w, []) + [""] * 8)[:8]
            dr = drafts.get(w, ["", "", "", ""])
            ws.append([to_display(w, d), status, first.get(w, ""), uses.get(w, 0), r[1], float(r[2] or 0), r[5], r[4],
                       int(r[3] or 0), m[3], m[4], m[7], dr[1], dr[2], dr[3], m[5], m[6], "", "", "", "", ""])
            i = ws.max_row
            if status != "puzzle":
                ws.cell(row=i, column=2).fill = pale
            for col, url in ((16, m[5]), (17, m[6])):
                if url:
                    cell = ws.cell(row=i, column=col)
                    cell.hyperlink = url
                    cell.value = "open"
                    cell.font = Font(color="1F78B4", underline="single")
    dv = DataValidation(type="list", formula1='"' + ",".join(VERDICTS) + '"', allow_blank=True)
    ws.add_data_validation(dv)
    dv.add(f"R2:R{ws.max_row}")
    widths = [16, 12, 8, 7, 5, 8, 10, 8, 9, 30, 40, 18, 26, 34, 18, 9, 9, 14, 16, 34, 30, 20]
    for i, wdt in enumerate(widths):
        ws.column_dimensions[chr(65 + i)].width = wdt
    ws.freeze_panes = "B2"
    ws.auto_filter.ref = ws.dimensions

    help_ws = wb.create_sheet("How to review")
    for line in [
        "First the words that appear in puzzles, in the order players meet them (first_level).",
        "Then words marked UNVERIFIED (no dictionary knows them): bonus words only for now. OK puts one back in puzzles.",
        "Columns in ORANGE were written by Claude as DRAFTS (no dictionary had a meaning). Check them first.",
        "'suspect' = Claude thinks it may not be a real/base Kurdish word (inflected form, fragment, name...).",
        "Fill the BLUE columns: VERDICT = OK (keep), Remove (take out of the game), Fix (wrong spelling or meaning).",
        "For Fix: write the corrected spelling and/or the corrected meaning (Kurdish and/or English).",
        "A corrected meaning replaces the draft and the Wiktionary meaning in the app.",
        "You can stop anywhere: unfilled rows stay as they are. Send the file back when ready.",
        "Meanings from Wiktionary/Wikipedia are CC BY-SA 4.0 (Wiktionary and Wikipedia contributors).",
    ]:
        help_ws.append([line])
    help_ws.column_dimensions["A"].width = 120
    out = ROOT / "docs" / "word_review" / f"{d}_review.xlsx"
    out.parent.mkdir(parents=True, exist_ok=True)
    wb.save(out)
    return out, ws.max_row - 1


def main():
    from family_filter import clean_glossary

    for d in ("sorani", "kurmanji"):
        levels, first, uses, bonus, dic, mean, drafts, reviewed = load(d)
        words = set(first) | bonus
        g = clean_glossary(d, glossary(d, words, mean, drafts, reviewed))
        out = ROOT / "assets" / "data" / d / "glossary.json"
        out.write_text(json.dumps(g, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        grid = set(first)
        has = lambda w, k: k in g.get(w, {})
        en = sum(has(w, "en") for w in grid)
        ku = sum(has(w, "ku") for w in grid)
        dr = sum(has(w, "draft") for w in grid)
        link = sum(has(w, "wikt") or has(w, "wiki") for w in grid)
        sheet, n = review_sheet(d, first, uses, dic, mean, drafts, verified_set(d))
        print(f"{d}: glossary {len(g)} words ({out.stat().st_size / 1e6:.2f} MB); grid {len(grid)}: "
              f"english {en} ({en / len(grid):.0%}), kurdish {ku} ({ku / len(grid):.0%}), drafts {dr}, "
              f"link {link} ({link / len(grid):.0%}); review sheet {n} rows -> {sheet.name}")


if __name__ == "__main__":
    main()
