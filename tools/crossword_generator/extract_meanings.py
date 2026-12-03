#!/usr/bin/env python3
"""Collect word meanings and links for the in-app glossary and the word review sheet.

Sources (all CC BY-SA 4.0; credit Wiktionary / Wikipedia contributors and link the page):
  * en.wiktionary via kaikki.org (wiktextract) JSONL, Northern Kurdish + Central Kurdish -> English glosses
  * ku.wiktionary dump (dumps.wikimedia.org/kuwiktionary) -> Kurmanji definitions (also its Sorani sections)
  * ckb.wiktionary dump (dumps.wikimedia.org/ckbwiktionary) -> Sorani definitions in Sorani
  * ckb/ku.wikipedia "all-titles-in-ns0" lists -> which words have a Wikipedia article
  * KurdNet, the Sorani WordNet (github.com/sinaahmadi/kurdnet, CC BY-SA 4.0): Sorani definitions +
    English WordNet glosses (Princeton WordNet licence)
  * en.wiktionary translation tables (extract_en_translations.py): Kurdish word -> English headword

  python tools/crossword_generator/extract_meanings.py --kaikki-kmr kmr.jsonl --kaikki-ckb ckb.jsonl \
      --ku-wikt kuwiktionary.xml.bz2 --ckb-wikt ckbwiktionary.xml.bz2 \
      --ckb-titles ckbwiki-latest-all-titles-in-ns0.gz --ku-titles kuwiki-latest-all-titles-in-ns0.gz

Output: sources/meanings_<dialect>.tsv
  word (normalized) | headword | pos | english | kurdish | wiktionary_url | wikipedia_url
"""
from __future__ import annotations

import argparse
import bz2
import gzip
import html
import json
import re
import urllib.parse
from pathlib import Path

from kurdish import normalize

HERE = Path(__file__).resolve().parent
EN_MAX, KU_MAX = 120, 160
KU_POS = {"Navdêr": "noun", "Rengdêr": "adj", "Lêker": "verb", "Hoker": "adv", "Hejmar": "num", "Cînav": "pron",
          "Daçek": "prep", "Baneşan": "intj", "Girêdek": "conj"}
CKB_POS = {"ناو": "noun", "ھاوەڵناو": "adj", "هاوەڵناو": "adj", "کار": "verb", "ھاوەڵکار": "adv", "هاوەڵکار": "adv",
           "ژمارە": "num", "جێناو": "pron"}
SORANI_SECTION = ("کوردیی ناوەندی", "کوردی ناوەندی", "سۆرانی")
DIALECT = {"kmr": "kurmanji", "ckb": "sorani"}


def wiki_url(host: str, title: str) -> str:
    return f"https://{host}/wiki/" + urllib.parse.quote(title.replace(" ", "_"))


def clip(s: str, n: int) -> str:
    s = s.strip()
    return s if len(s) <= n else s[: n - 1].rsplit(" ", 1)[0].rstrip(",;:") + "…"


def clean(s: str) -> str:
    s = re.sub(r"<ref[^>]*/>|<ref[^>]*>.*?</ref>", "", s, flags=re.S)
    # keep the visible text of label templates like {{f|ku|fêkî}} -> (fêkî)
    s = re.sub(r"\{\{(?:f|b|ferhengok)\|[^|}]*\|([^|}]*)\}\}", r"(\1)", s)
    for _ in range(3):
        s = re.sub(r"\{\{[^{}]*\}\}", "", s)
    s = re.sub(r"\[\[(?:[^\]|]*\|)?([^\]]*)\]\]", r"\1", s)
    s = re.sub(r"<[^>]+>", "", s)
    s = s.replace("'''", "").replace("''", "")
    s = re.sub(r"\(\s*\)", "", s)
    return re.sub(r"\s+", " ", s).strip(" ;:,.")


def norm(word: str, code: str):
    w = word.strip()
    if code == "kmr":
        w = w.lower()
    if " " in w or "-" in w:
        return None
    return normalize(w, DIALECT[code])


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


def definitions(body: str, n: int = 2) -> list[str]:
    out = []
    for line in body.splitlines():
        if line.startswith("#") and not line.startswith(("#:", "#*", "##")):
            d = clean(line.lstrip("#"))
            if d:
                out.append(d)
            if len(out) >= n:
                break
    return out


class Entry:
    __slots__ = ("headword", "pos", "en", "ku", "wikt", "wiki", "src")

    def __init__(self, headword):
        self.headword, self.pos, self.en, self.ku, self.wikt, self.wiki = headword, "", [], [], {}, ""
        self.src = set()  # which dictionaries know this word


def from_kurdnet(tab_path, glosses_path, ckb):
    """KurdNet (Sorani WordNet, CC BY-SA 4.0): lemma -> Sorani definition (expert-translated) and the
    English WordNet synonyms + gloss of the same synset (matched through the Sorani definition)."""
    english = {}
    with open(glosses_path, encoding="utf-8") as f:
        next(f)
        for line in f:
            c = line.rstrip("\n").split("\t")
            if len(c) >= 4 and c[3].strip():
                syn = ", ".join(s.strip() for s in c[1].split(";") if s.strip())[:60]
                english[c[3].strip()] = f"{syn}: {c[2].strip()}" if syn else c[2].strip()
    defs, lemmas = {}, {}
    with open(tab_path, encoding="utf-8") as f:
        for line in f:
            if line.startswith("#"):
                continue
            c = line.rstrip("\n").split("\t")
            if len(c) >= 4 and c[1] == "ckb:def":
                defs[c[0]] = c[3].strip()
            elif len(c) >= 3 and c[1] == "ckb:lemma":
                lemmas.setdefault(c[0], []).append(c[2].strip())
    for syn_id, ls in lemmas.items():
        d = defs.get(syn_id, "")
        for raw in ls:
            if not raw or any(ch in raw for ch in " ()"):
                continue
            e = get(ckb, "ckb", raw.replace("‌", ""))
            if e is None:
                continue
            e.src.add("KurdNet")
            e.pos = e.pos or {"n": "noun", "v": "verb", "a": "adj", "s": "adj", "r": "adv"}.get(syn_id[-1], "")
            if d and d not in e.ku and len(e.ku) < 3:
                e.ku.append(d)
            en = english.get(d)
            if en and en not in e.en and len(e.en) < 3:
                e.en.append(en)


def from_en_translations(path, code, d):
    """English Wiktionary translation tables (reverse lookup): Kurdish word -> English headword (sense)."""
    with open(path, encoding="utf-8") as f:
        for line in f:
            if line.startswith("#"):
                continue
            c = line.rstrip("\n").split("\t")
            if len(c) < 4:
                continue
            raw, head, sense, url = c[0], c[1], c[2], c[3]
            e = get(d, code, raw.replace("‌", ""))
            if e is None:
                continue
            e.src.add("en.wiktionary translations")
            g = f"{head} ({sense})" if sense and len(sense) < 50 else head
            if g not in e.en and len(e.en) < 4:
                e.en.append(g)
            e.wikt.setdefault("en_tr", url)


def get(d: dict, code: str, raw: str):
    w = norm(raw, code)
    if not w:
        return None
    e = d.get(w)
    if e is None:
        e = d[w] = Entry(raw.strip())
    return e


def from_kaikki(path, code, d):
    lang = "Northern_Kurdish" if code == "kmr" else "Central_Kurdish"
    for line in open(path, encoding="utf-8"):
        j = json.loads(line)
        if j.get("pos") in ("name", "character", "suffix", "prefix", "infix", "phrase", "proverb"):
            continue
        glosses = []
        for s in j.get("senses") or []:
            if "form_of" in s or "alt_of" in s or "form-of" in s.get("tags", []):
                continue
            glosses += s.get("glosses") or []
        if not glosses:
            continue
        e = get(d, code, j.get("word", ""))
        if e is None:
            continue
        e.src.add("en.wiktionary")
        e.pos = e.pos or j.get("pos", "")
        for g in glosses:
            if g not in e.en:
                e.en.append(g)
        e.wikt.setdefault("en", wiki_url("en.wiktionary.org", j["word"]) + f"#{lang}")


EN_TRANS = re.compile(r"\{\{W[+-]?\|en\|([^|}]+)")  # ku.wiktionary translation tables
CKB_LINK = re.compile(r"\{\{(?:g|W[+-]?)\|ckb\|([^|}]+)")  # "Bi zaravayên din: soranî ..."
T_EN = re.compile(r"\{\{t\+?\|en\|([^|}]+)")  # ckb.wiktionary translation tables


def add_en(e, words):
    for w in words:
        w = clean(w)
        if w and w not in e.en and len(e.en) < 4:
            e.en.append(w)


def from_ku_wikt(path, kmr, ckb):
    """Kurmanji (and Arabic-script Sorani) definitions, English translations, and the Sorani
    equivalents listed on Kurmanji pages (they inherit the page's English and a Kurmanji gloss)."""
    split = re.compile(r"^==\s*(?=\{\{ziman\|)", re.M)
    sorani_equiv = []  # (sorani raw word, kurmanji normalized word)
    for title, text in pages(path):
        for sec in split.split(text):
            m = re.match(r"\{\{ziman\|([\w-]+)\}\}", sec)
            if not m or m.group(1) not in ("ku", "ckb"):
                continue
            code = "kmr" if m.group(1) == "ku" else "ckb"
            if code == "kmr" and title[:1].islower():
                e = get(kmr, "kmr", title)
                if e is not None:
                    add_en(e, EN_TRANS.findall(sec))
                    for s in CKB_LINK.findall(sec):
                        sorani_equiv.append((s, norm(title, "kmr")))
            parts = re.split(r"^===\s*([^=]+?)\s*===\s*$", sec, flags=re.M)
            for i in range(1, len(parts) - 1, 2):
                pos = KU_POS.get(re.sub(r"\s*\d+$", "", parts[i]))
                if not pos:
                    continue
                if code == "ckb" and not re.search(r"[؀-ۿ]", title):
                    break  # Latin-script Sorani pages: not matchable to our Arabic-script words
                e = get(kmr if code == "kmr" else ckb, code, title)
                if e is None:
                    break
                e.pos = e.pos or pos
                e.src.add("ku.wiktionary")
                for dfn in definitions(parts[i + 1]):
                    # a Sorani entry's "Kurdish meaning" must be in Sorani script
                    if code == "ckb" and not re.search(r"[؀-ۿ]", dfn):
                        continue
                    if dfn not in e.ku:
                        e.ku.append(dfn)
                e.wikt.setdefault("ku", wiki_url("ku.wiktionary.org", title))
                break
    # Sorani words named on Kurmanji pages: borrow that page's English
    for raw, k in sorani_equiv:
        e = get(ckb, "ckb", raw.replace("‌", ""))
        src = kmr.get(k) if k else None
        if e is None or src is None:
            continue
        e.src.add("ku.wiktionary (Kurmanji page)")
        if not e.en:
            add_en(e, src.en)
        e.wikt.setdefault("ku", wiki_url("ku.wiktionary.org", src.headword))


def from_ckb_wikt(path, ckb):
    for title, text in pages(path):
        parts = re.split(r"^==\s*([^=]+?)\s*==\s*$", text, flags=re.M)
        for i in range(1, len(parts) - 1, 2):
            if parts[i].strip() not in SORANI_SECTION:
                continue
            trans = T_EN.findall(parts[i + 1])
            if trans:
                e = get(ckb, "ckb", title)
                if e is not None:
                    e.src.add("ckb.wiktionary")
                    add_en(e, trans)
            sub = re.split(r"^===+\s*([^=]+?)\s*===+\s*$", parts[i + 1], flags=re.M)
            for k in range(1, len(sub) - 1, 2):
                pos = CKB_POS.get(sub[k].strip())
                if not pos:
                    continue
                e = get(ckb, "ckb", title)
                if e is None:
                    break
                e.pos = e.pos or pos
                e.src.add("ckb.wiktionary")
                for dfn in definitions(sub[k + 1]):
                    if dfn not in e.ku:
                        e.ku.insert(0, dfn)  # Sorani-language definitions first
                e.wikt["ckb"] = wiki_url("ckb.wiktionary.org", title)
                break


def wiki_titles(path, code) -> dict:
    """normalized word -> article title (prefers an exact lowercase-insensitive single-word title)."""
    out = {}
    with gzip.open(path, "rt", encoding="utf-8", errors="ignore") as f:
        next(f, None)
        for line in f:
            t = line.rstrip("\n")
            if not t or "_" in t:  # multi-word titles use underscores
                continue
            w = norm(t, code)
            if w and w not in out:
                out[w] = t
    return out


def write(code, d, titles, host):
    dialect = DIALECT[code]
    rows = 0
    out = HERE / "sources" / f"meanings_{dialect}.tsv"
    with open(out, "w", encoding="utf-8", newline="\n") as f:
        f.write("# word\theadword\tpos\tenglish\tkurdish\twiktionary_url\twikipedia_url\tsources"
                "   (Wiktionary + Wikipedia, CC BY-SA 4.0; English via kaikki.org/wiktextract)\n")
        keys = set(d) | set(titles)
        for w in sorted(keys):
            e = d.get(w)
            wiki = wiki_url(host, titles[w]) if w in titles else ""
            if e is None:
                e = Entry(titles[w])
            en = clip("; ".join(e.en), EN_MAX)
            ku = clip(" / ".join(e.ku), KU_MAX)
            wikt = e.wikt.get("ckb") or e.wikt.get("ku") or e.wikt.get("en") or e.wikt.get("en_tr") or ""
            srcs = sorted(e.src | ({"wikipedia"} if wiki else set()))
            if not (en or ku or wikt or wiki):
                continue
            cells = [w, e.headword, e.pos, en, ku, wikt, wiki, ", ".join(srcs)]
            f.write("\t".join(c.replace("\t", " ").replace("\n", " ") for c in cells) + "\n")
            rows += 1
    print(f"{dialect}: {rows} rows -> {out.name}")


def main():
    ap = argparse.ArgumentParser()
    for a in ("--kaikki-kmr", "--kaikki-ckb", "--ku-wikt", "--ckb-wikt", "--ckb-titles", "--ku-titles"):
        ap.add_argument(a, required=True)
    ap.add_argument("--kurdnet-tab")  # KurdNet ckb/wn-data-ckb.tab
    ap.add_argument("--kurdnet-glosses")  # KurdNet Translated_Glosses.tsv
    ap.add_argument("--en-trans-ckb")  # sources/en_translations_ckb.tsv (extract_en_translations.py)
    ap.add_argument("--en-trans-kmr")
    a = ap.parse_args()
    kmr, ckb = {}, {}
    from_kaikki(a.kaikki_kmr, "kmr", kmr)
    from_kaikki(a.kaikki_ckb, "ckb", ckb)
    from_ku_wikt(a.ku_wikt, kmr, ckb)
    from_ckb_wikt(a.ckb_wikt, ckb)
    if a.kurdnet_tab and a.kurdnet_glosses:
        from_kurdnet(a.kurdnet_tab, a.kurdnet_glosses, ckb)
    if a.en_trans_ckb:
        from_en_translations(a.en_trans_ckb, "ckb", ckb)
    if a.en_trans_kmr:
        from_en_translations(a.en_trans_kmr, "kmr", kmr)
    write("kmr", kmr, wiki_titles(a.ku_titles, "kmr"), "ku.wikipedia.org")
    write("ckb", ckb, wiki_titles(a.ckb_titles, "ckb"), "ckb.wikipedia.org")


if __name__ == "__main__":
    main()
