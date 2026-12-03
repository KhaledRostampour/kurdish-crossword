#!/usr/bin/env python3
"""Build the scored word dictionaries the level generator draws from.

For each dialect this merges:
  * KurdishHunspell lemmas (Sina Ahmadi, CC BY-SA 4.0)          sources/<lang>.dic
  * KLPT lexicon entries (Sina Ahmadi, CC BY-SA 4.0)            sources/lexicon_*.json
  * our hand-curated everyday words                              wordlists/*_core.txt
  * frequent corpus word forms that the Hunspell checker accepts
and gives every word a frequency and a difficulty score (0 = easiest, 1 = hardest)
plus a tier 1..5.

Frequency sources (only counts are used, offline, to rank difficulty):
  * Sorani: KurdishHunspell corpus frequency list (CC BY-SA 4.0) + Kurdish Wikipedia counts (0xdolan/kww, MIT)
  * Kurmanji: KurdishHunspell corpus frequency ranking (CC BY-SA 4.0)

Output: wordlists/<dialect>_dictionary.tsv  (word, tier, difficulty, freq, kind, pos)

    python3 tools/crossword_generator/build_dictionary.py
"""
from __future__ import annotations

import collections
import json
import math
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from kurdish import normalize, read_list, to_display  # noqa: E402

SRC = HERE / "sources"
MIN_LEN, MAX_LEN = 3, 10  # the wheel holds up to 10 letters in the hardest levels

CFG = {
    "sorani": dict(dic="ckb-Arab", klpt="lexicon_ckb_arab.json", core="sorani_core.txt",
                   # ckb_hunspell_freq.txt is not used: it is built partly from the AsoSoft corpus (non-commercial)
                   freq=[("ckb_wikidump_counts.tsv", "tsv", 1.0), ("ckb_wikipedia_freqs.txt", ",", 0.5)],
                   wikt="wiktionary_ckb_lemmas.tsv",
                   # endings that mark an inflected form (definite / indefinite / plural + ezafe)
                   inflections=["ەکانی", "ەکەی", "ەکان", "ەکە", "ێکی", "ێک", "انی"],
                   suffixes=["", "ەکە", "ەکان", "ان", "ی", "ێک", "یەک", "ەکەی", "ەکانی", "انی", "ێکی", "یەکی",
                             "کە", "کان", "یان", "کەی", "کانی", "دا", "ەوە", "ییەکان", "ییەکە"]),
    "kurmanji": dict(dic="kmr-Latn", klpt="lexicon_kmr_latn.json", core="kurmanji_core.txt",
                     freq=[("kmr_hunspell_freq_rank.txt", "rank", 1.0), ("kmr_wikidump_counts.tsv", "tsv", 1.0)],
                     wikt="wiktionary_kmr_lemmas.tsv",
                     # (not -an/-ên: too many real lemmas end that way, e.g. BARAN)
                     inflections=["EKÊ", "EKÎ", "EKE", "YAN", "YÊN"],
                     suffixes=["", "A", "Ê", "AN", "ÊN", "EK", "EKÊ", "EKE", "Î", "YA", "YÊ", "YÊN", "YAN", "YEK",
                               "IN", "Ç", "DA", "DE", "ÎYA", "ÎYÊ"]),
}
KEEP_POS = {"noun", "noun_fem", "noun_masc", "noun_fem_masc", "adj", "adj_adv", "adv", "verb", "verb_noun", "num"}
# Kurmanji derived adjectives that are rarely used on their own make poor puzzle words.
KMR_RARE_SUFFIXES = ("ane", "kirî", "bûyî", "dar î")


def read_dic(path: Path, dialect: str) -> dict[str, str]:
    out: dict[str, str] = {}
    with open(path, encoding="utf-8") as f:
        next(f)
        for line in f:
            parts = line.split()
            if not parts:
                continue
            raw = parts[0].split("/")[0]
            tags = dict(p.split(":", 1) for p in parts[1:] if ":" in p)
            pos = tags.get("po", "")
            if pos not in KEEP_POS:
                continue
            if "is" in tags and "infinitive" not in tags["is"]:
                continue  # verb stems are fragments, not words
            if not raw or raw[0].isupper() or any(ch in raw for ch in "-'’ .0123456789"):
                continue
            w = normalize(raw, dialect)
            if w and MIN_LEN <= len(w) <= MAX_LEN:
                out.setdefault(w, pos)
    return out


def read_names(path: Path, dialect: str) -> set:
    """Proper-noun entries of the Hunspell dictionary, normalized (also lowercase variants)."""
    out = set()
    with open(path, encoding="utf-8") as f:
        next(f)
        for line in f:
            if "po:propn" not in line:
                continue
            raw = line.split()[0].split("/")[0]
            w = normalize(raw.lower() if dialect == "kurmanji" else raw, dialect)
            if w:
                out.add(w)
    return out


def read_freq(dialect: str) -> collections.Counter:
    total = collections.Counter()
    for fname, sep, weight in CFG[dialect]["freq"]:
        with open(SRC / fname, encoding="utf-8") as f:
            for i, line in enumerate(f):
                line = line.strip()
                if not line or line.startswith("#"):
                    continue
                if sep == "tsv":  # form \t count \t lowercase-count
                    parts = line.split("\t")
                    raw, n = parts[0], int(parts[1])
                elif sep == "rank":  # rank-ordered list: Zipf estimate
                    raw, n = line.rstrip(","), int(2_000_000 / (i + 10))
                elif sep == "count_first":
                    parts = line.split(None, 1)
                    if len(parts) != 2 or not parts[0].isdigit():
                        continue
                    n, raw = int(parts[0]), parts[1]
                else:
                    if sep not in line:
                        continue
                    raw, n = line.rsplit(sep, 1)
                    if not n.strip().isdigit():
                        continue
                    n = int(n)
                w = normalize(raw, dialect)
                if w:
                    total[w] += int(n * weight)
    return total


def lemma_freq(words, forms: collections.Counter, suffixes) -> collections.Counter:
    """A lemma's frequency = its own count + counts of its common inflected forms."""
    out = collections.Counter()
    for w in words:
        out[w] = sum(forms.get(w + s, 0) for s in suffixes)
    return out


def build(dialect: str) -> list[dict]:
    from spylls.hunspell import Dictionary

    cfg = CFG[dialect]
    checker = Dictionary.from_files(str(SRC / cfg["dic"]))
    words = read_dic(SRC / f"{cfg['dic']}.dic", dialect)  # word -> pos
    kind = {w: "lemma" for w in words}
    dic_words = set(words)

    lex = json.loads((SRC / cfg["klpt"]).read_text(encoding="utf-8"))["Lexicon"]
    klpt_words = {normalize(raw, dialect) for raw in lex if raw} - {None}
    for raw in lex:
        if not raw or raw[0].isupper() or any(ch in raw for ch in "-' .0123456789"):
            continue
        w = normalize(raw, dialect)
        if w and MIN_LEN <= len(w) <= MAX_LEN and w not in words and checker.lookup(raw):
            words[w] = "lex"
            kind[w] = "lemma"

    def accepted(w: str) -> bool:
        if dialect == "sorani":  # the Sorani checker spells "h" as U+0647
            return bool(checker.lookup(w.replace("ھ", "ه")))
        return bool(checker.lookup(to_display(w, dialect)))

    # Wiktionary lemma headwords, kept only when the spell checker also accepts them.
    wikt_lemmas = set()
    for line in (SRC / cfg["wikt"]).read_text(encoding="utf-8").splitlines():
        if line.startswith("#") or not line.strip():
            continue
        w, pos, _src = line.split("\t")
        wikt_lemmas.add(w)
        if w not in words and MIN_LEN <= len(w) <= MAX_LEN and accepted(w):
            words[w] = pos
            kind[w] = "lemma"

    # Proper names: Hunspell/KLPT name entries, and (Kurmanji) words that Wikipedia
    # writes capitalised most of the time (countries, cities, people).
    names = read_names(SRC / f"{cfg['dic']}.dic", dialect)
    caps_names = set()
    if dialect == "kurmanji":
        for line in (SRC / "kmr_wikidump_counts.tsv").read_text(encoding="utf-8").splitlines()[1:]:
            form, n, low = line.split("\t")
            if int(n) >= 20 and int(low) < 0.2 * int(n):
                caps_names.add(form)
    names |= caps_names
    block = set()
    bf = HERE / "wordlists" / f"{dialect}_block.txt"
    if bf.exists():
        block = {normalize(w, dialect) for w in read_list(bf)} - {None}

    core = []
    for raw in read_list(HERE / "wordlists" / cfg["core"]):
        w = normalize(raw, dialect)
        if w and MIN_LEN <= len(w) <= MAX_LEN:
            core.append(w)
            words.setdefault(w, "core")
            kind[w] = "core"
    core_set = set(core)

    # Drop names, blocked words and inflected forms (a known word + an inflection ending),
    # except hand-curated core words.
    for w in list(words):
        if w in core_set:
            continue
        if w in dic_words and w not in block and w not in caps_names:
            continue  # Hunspell lemma entries are base forms (and common words even if also a given name)
        if w in wikt_lemmas and w not in block:
            continue  # Wiktionary has a lowercase common-word page for it (e.g. AFERÎN, تازە)
        if dialect == "sorani" and w in klpt_words and w not in block:
            continue  # Sorani Hunspell tags many ordinary words as names too (توانا, دووەم); trust KLPT
        if w in block or w in names or any(
            w.endswith(s) and len(w) - len(s) >= MIN_LEN and w[: -len(s)] in words for s in cfg["inflections"]
        ):
            del words[w]
            kind.pop(w, None)

    # Inflected forms are not added as puzzle words; they only feed their lemma's frequency.
    freq = lemma_freq(words, read_freq(dialect), cfg["suffixes"])

    # ---- difficulty
    attested = sorted((w for w in words if freq[w] > 0), key=lambda w: -freq[w])
    rank = {w: i for i, w in enumerate(attested)}
    na = max(1, len(attested))
    rows = []
    for w, pos in words.items():
        if w in rank:
            rarity = 0.85 * math.log1p(rank[w]) / math.log1p(na)
        else:
            rarity = 1.0
        if w in core_set:
            rarity *= 0.35  # hand-picked everyday words
        L = len(w)
        length = (L - MIN_LEN) / (MAX_LEN - MIN_LEN)
        d = 0.72 * rarity + 0.28 * length
        if kind[w] == "form":
            d += 0.06
        if dialect == "kurmanji" and w.lower().endswith(tuple(s.upper() for s in KMR_RARE_SUFFIXES)):
            d += 0.1
        rows.append({"w": w, "d": round(min(d, 1.0), 4), "f": freq[w], "k": kind[w], "p": pos})

    rows.sort(key=lambda r: (r["d"], r["w"]))
    n = len(rows)
    cuts = [0.08, 0.25, 0.50, 0.75]  # tier boundaries by rank
    for i, r in enumerate(rows):
        q = i / n
        r["t"] = 1 + sum(q >= c for c in cuts)
    return rows


def main():
    for dialect in ("sorani", "kurmanji"):
        rows = build(dialect)
        out = HERE / "wordlists" / f"{dialect}_dictionary.tsv"
        with open(out, "w", encoding="utf-8") as f:
            f.write("# word\ttier\tdifficulty\tfreq\tkind\tpos\n")
            for r in rows:
                f.write(f"{r['w']}\t{r['t']}\t{r['d']}\t{r['f']}\t{r['k']}\t{r['p']}\n")
        tiers = collections.Counter(r["t"] for r in rows)
        kinds = collections.Counter(r["k"] for r in rows)
        lens = collections.Counter(len(r["w"]) for r in rows)
        print(f"{dialect}: {len(rows)} words  tiers={dict(sorted(tiers.items()))}  kinds={dict(kinds)}  lens={dict(sorted(lens.items()))}")


if __name__ == "__main__":
    main()
