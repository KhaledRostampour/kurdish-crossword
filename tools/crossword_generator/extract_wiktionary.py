#!/usr/bin/env python3
"""Extract Kurdish lemma headwords (base forms only) from Wiktionary data.

Sources (all CC BY-SA; only headwords and part of speech are kept):
  * ku.wiktionary dump   https://dumps.wikimedia.org/kuwiktionary/   Kurmanji + Sorani sections
  * ckb.wiktionary dump  https://dumps.wikimedia.org/ckbwiktionary/  Sorani sections
  * kaikki.org extracts of en.wiktionary, Northern / Central Kurdish (JSONL)

Inflected-form pages ("Formeke navdêrê", form-of senses), proper nouns, affixes,
phrases and proverbs are skipped.

  python tools/crossword_generator/extract_wiktionary.py --ku kuwiktionary.xml.bz2 \
      --ckb ckbwiktionary.xml.bz2 --kaikki-kmr kmr.jsonl --kaikki-ckb ckb.jsonl

Output: sources/wiktionary_kmr_lemmas.tsv, sources/wiktionary_ckb_lemmas.tsv  (word, pos, source)
"""
from __future__ import annotations

import argparse
import bz2
import html
import json
import re
from pathlib import Path

from kurdish import normalize

HERE = Path(__file__).resolve().parent
KU_POS = {"Navdêr": "noun", "Rengdêr": "adj", "Lêker": "verb", "Hoker": "adv", "Hejmar": "num"}
CKB_POS = {"ناو": "noun", "ھاوەڵناو": "adj", "هاوەڵناو": "adj", "کار": "verb", "ھاوەڵکار": "adv",
           "هاوەڵکار": "adv", "ژمارە": "num"}
KAIKKI_POS = {"noun": "noun", "adj": "adj", "verb": "verb", "adv": "adv", "num": "num"}
SORANI_SECTION = ("کوردیی ناوەندی", "کوردی ناوەندی", "سۆرانی")
WORD_RE = {"kmr": re.compile(r"^[a-zçêîşû]+$"), "ckb": re.compile(r"^[ؠ-ۿ‌]+$")}


def pages(path):
    title, ns, buf, intext = None, "", [], False
    with bz2.open(path, "rt", encoding="utf-8", errors="ignore") as f:
        for line in f:
            if "<title>" in line:
                title = html.unescape(line.strip()[7:-8])
            elif "<ns>" in line:
                ns = line.strip()
            if "<text" in line:
                intext, buf = True, [line[line.find(">") + 1:]]
            elif intext:
                buf.append(line)
            if intext and "</text>" in line:
                intext = False
                if ns == "<ns>0</ns>":
                    yield title, html.unescape("".join(buf))


def add(out: dict, code: str, raw: str, pos: str, src: str):
    raw = raw.strip()
    if not WORD_RE[code].match(raw):
        return
    w = normalize(raw, "kurmanji" if code == "kmr" else "sorani")
    if w and 3 <= len(w) <= 10:
        out.setdefault(w, (pos, src))


def from_ku_dump(path, kmr: dict, ckb: dict):
    split = re.compile(r"^==\s*(?=\{\{ziman\|)", re.M)
    for title, text in pages(path):
        for sec in split.split(text):
            m = re.match(r"\{\{ziman\|([\w-]+)\}\}", sec)
            if not m or m.group(1) not in ("ku", "ckb"):
                continue
            for h in re.findall(r"^===\s*([^=]+?)\s*===\s*$", sec, re.M):
                pos = KU_POS.get(re.sub(r"\s*\d+$", "", h))
                if pos:
                    if m.group(1) == "ku":
                        add(kmr, "kmr", title, pos, "ku.wiktionary")
                    else:
                        add(ckb, "ckb", title, pos, "ku.wiktionary")
                    break


def from_ckb_dump(path, ckb: dict):
    for title, text in pages(path):
        parts = re.split(r"^==\s*([^=]+?)\s*==\s*$", text, flags=re.M)
        for i in range(1, len(parts) - 1, 2):
            if parts[i].strip() not in SORANI_SECTION:
                continue
            for h in re.findall(r"^===+\s*([^=]+?)\s*===+\s*$", parts[i + 1], re.M):
                pos = CKB_POS.get(h.strip())
                if pos:
                    add(ckb, "ckb", title, pos, "ckb.wiktionary")
                    break


def from_kaikki(path, code: str, out: dict):
    for line in open(path, encoding="utf-8"):
        j = json.loads(line)
        pos = KAIKKI_POS.get(j.get("pos"))
        senses = j.get("senses") or []
        if not pos or not senses:
            continue
        if all("form_of" in s or "alt_of" in s or "form-of" in s.get("tags", []) for s in senses):
            continue
        add(out, code, j.get("word", ""), pos, "en.wiktionary")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ku")
    ap.add_argument("--ckb")
    ap.add_argument("--kaikki-kmr")
    ap.add_argument("--kaikki-ckb")
    a = ap.parse_args()
    kmr, ckb = {}, {}
    if a.ku:
        from_ku_dump(a.ku, kmr, ckb)
    if a.ckb:
        from_ckb_dump(a.ckb, ckb)
    if a.kaikki_kmr:
        from_kaikki(a.kaikki_kmr, "kmr", kmr)
    if a.kaikki_ckb:
        from_kaikki(a.kaikki_ckb, "ckb", ckb)
    for code, d in (("kmr", kmr), ("ckb", ckb)):
        out = HERE / "sources" / f"wiktionary_{code}_lemmas.tsv"
        with open(out, "w", encoding="utf-8", newline="\n") as f:
            f.write("# word\tpos\tsource   (Wiktionary headwords, CC BY-SA)\n")
            for w in sorted(d):
                f.write(f"{w}\t{d[w][0]}\t{d[w][1]}\n")
        print(f"{code}: {len(d)} lemmas -> {out.name}")


if __name__ == "__main__":
    main()
