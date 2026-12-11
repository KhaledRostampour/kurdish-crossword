#!/usr/bin/env python3
"""Peyvistan offline crossword level generator (Sorani RTL + Kurmanji LTR).

Usage (from repo root):
  python3 tools/crossword_generator/generate.py            # both dialects
  python3 tools/crossword_generator/generate.py --dialect sorani --count 360

Outputs:
  assets/data/<dialect>/levels.json   – the level pack
  assets/data/<dialect>/phases.json   – localized phases (split from phases_master.json)

Grid coordinate convention (identical to the Flutter runtime):
  row 0 = top, col 0 = physical left.
  V words: (r+i, c).  H words: Kurmanji (r, c+i); Sorani (r, c-i) with c = rightmost cell.
"""
from __future__ import annotations

import argparse
import json
import itertools
import random
from collections import Counter
from pathlib import Path

from kurdish import normalize, read_list

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent

CORE_FILES = {"sorani": "wordlists/sorani_core.txt", "kurmanji": "wordlists/kurmanji_core.txt"}
BLOCK_FILES = {"sorani": "wordlists/sorani_block.txt", "kurmanji": "wordlists/kurmanji_block.txt"}


# ---------------------------------------------------------------- difficulty
# Levels per dialect: sized so most of the dictionary appears in some grid.
# Long words mostly enter a grid as their own wheel, so coverage needs many big-wheel levels.
LEVEL_COUNTS = {"sorani": 3000, "kurmanji": 7000}
VERIFY_DIALECTS = {"sorani"}  # grids use only words verify.py confirms (Kurmanji sources are already strong)
FIRST_PHASE_LEN = 9  # early phases are short (quick sense of progress); later ones grow
REPEAT_GAP = 100  # a grid word is never reused within this many levels (hard rule; tested)
def max_uses(w: str) -> int:
    """A grid word appears in at most this many levels (unless nothing else fits): short words
    are needed often to link grids, longer ones should mostly appear once or twice."""
    return 4 if len(w) <= 4 else (3 if len(w) == 5 else (2 if len(w) <= 8 else 1))


def phase_lengths(n: int, total: int) -> list[int]:
    """Lengths for n phases summing to total: ~9 levels at first, growing smoothly
    (length = 9 + b * t^1.3, t = 0..1 across the phases; b solved for the total)."""
    if n == 1:
        return [total]
    ts = [(i / (n - 1)) ** 1.3 for i in range(n)]
    b = max(0.0, (total - FIRST_PHASE_LEN * n) / sum(ts))
    raw = [FIRST_PHASE_LEN + b * t for t in ts]
    out = [max(4, int(x)) for x in raw]
    # hand out the rounding remainder to the phases that lost the most
    order = sorted(range(n), key=lambda i: out[i] - raw[i])
    i = 0
    while sum(out) < total:
        out[order[i % n]] += 1
        i += 1
    while sum(out) > total:
        j = max(range(n), key=lambda k: out[k])
        out[j] -= 1
    return out


def spec_for(level: int, total: int, rng: random.Random) -> dict:
    """Smooth difficulty curve: wheel size, word count and word rarity all rise slowly."""
    p = (level - 1) / max(1, total - 1)

    def pick(x: float) -> int:  # 5.3 -> 5 most of the time, 6 sometimes
        lo = int(x)
        return lo + (1 if rng.random() < x - lo else 0)

    if level <= 3:
        wheel, words, maxdim = 3, (3, 3), 5
    elif level <= 10:
        wheel, words, maxdim = 4, (3, 5), 6
    elif level <= 40:
        wheel, words, maxdim = (4 if rng.random() < 0.25 else 5), (4, 6), 7
    else:
        # 5 letters -> 9; the hardest 15% mix 9- and 10-letter wheels (Kurdish words carry
        # their vowels as letters, so long words need big wheels)
        wheel = min(9, pick(5.0 + 4.0 * p ** 0.7)) if p < 0.85 else pick(9.0 + 0.95 * (p - 0.85) / 0.15)
        lo = round(5 + 5.5 * p ** 0.8)  # 5 words -> ~10-13 words
        words = (lo, min(13, lo + 3))
        maxdim = min(11, round(8 + 3 * p ** 0.5))
    # word rarity: quantile ceiling and the average the level aims for
    qmax = min(1.0, 0.10 + 1.05 * p ** 0.75)
    qtarget = 0.04 + 0.62 * p
    return dict(wheel=wheel, words=words, maxdim=maxdim, qmax=qmax, qtarget=qtarget)


_CN: dict = {}
_SET: dict = {}


def fits(word: str, pool: Counter) -> bool:
    c = _CN.get(word)
    if c is None:
        c = _CN[word] = Counter(word)
    if len(word) > sum(pool.values()):
        return False
    return all(pool[k] >= v for k, v in c.items())


def subwords(pool: Counter, words) -> list:
    keys = set(pool)
    out = []
    for w in words:
        st = _SET.get(w)
        if st is None:
            st = _SET[w] = frozenset(w)
        if st <= keys and fits(w, pool):
            out.append(w)
    return out


# ---------------------------------------------------------------- grid build
class Grid:
    def __init__(self):
        self.cells: dict[tuple[int, int], str] = {}
        self.words: list[tuple[str, str, int, int]] = []  # word, dir, r, c (logical LTR)

    def copy(self):
        g = Grid()
        g.cells = dict(self.cells)
        g.words = list(self.words)
        return g

    def bounds(self):
        rs = [r for r, _ in self.cells]
        cs = [c for _, c in self.cells]
        return min(rs), max(rs), min(cs), max(cs)

    def can_place(self, word, d, r, c, maxdim):
        dr, dc = (0, 1) if d == "H" else (1, 0)
        n = len(word)
        # caps
        if (r - dr, c - dc) in self.cells or (r + dr * n, c + dc * n) in self.cells:
            return -1
        inter = 0
        for i, ch in enumerate(word):
            p = (r + dr * i, c + dc * i)
            if p in self.cells:
                if self.cells[p] != ch:
                    return -1
                inter += 1
            else:
                # perpendicular neighbours must be empty
                if d == "H":
                    if (p[0] - 1, p[1]) in self.cells or (p[0] + 1, p[1]) in self.cells:
                        return -1
                else:
                    if (p[0], p[1] - 1) in self.cells or (p[0], p[1] + 1) in self.cells:
                        return -1
        if self.cells and inter == 0:
            return -1
        if inter == n:
            return -1
        # no word running parallel through the same cells (overlap inside same direction)
        for w2, d2, r2, c2 in self.words:
            if d2 == d:
                if d == "H" and r2 == r and not (c + n <= c2 or c2 + len(w2) <= c):
                    return -1
                if d == "V" and c2 == c and not (r + n <= r2 or r2 + len(w2) <= r):
                    return -1
        if self.cells:
            r0, r1, c0, c1 = self.bounds()
            r0 = min(r0, r)
            c0 = min(c0, c)
            r1 = max(r1, r + dr * (n - 1))
            c1 = max(c1, c + dc * (n - 1))
            if r1 - r0 + 1 > maxdim or c1 - c0 + 1 > maxdim:
                return -1
        return inter

    def place(self, word, d, r, c):
        dr, dc = (0, 1) if d == "H" else (1, 0)
        for i, ch in enumerate(word):
            self.cells[(r + dr * i, c + dc * i)] = ch
        self.words.append((word, d, r, c))

    def options(self, word, maxdim):
        opts = []
        for (pr, pc), ch in list(self.cells.items()):
            for i, wc in enumerate(word):
                if wc != ch:
                    continue
                for d in ("H", "V"):
                    r, c = (pr, pc - i) if d == "H" else (pr - i, pc)
                    k = self.can_place(word, d, r, c, maxdim)
                    if k > 0:
                        opts.append((k, d, r, c))
        return list(set(opts))

    def score(self):
        r0, r1, c0, c1 = self.bounds()
        h, w = r1 - r0 + 1, c1 - c0 + 1
        inter = sum(len(wd) for wd, *_ in self.words) - len(self.cells)
        return 3.0 * inter + 2.5 * len(self.words) - 0.35 * h * w - 1.5 * abs(h - w)


def covers(g, wheel: Counter) -> bool:
    need = Counter()
    for w, *_ in g.words:
        for k, v in Counter(w).items():
            need[k] = max(need[k], v)
    return need == wheel


def build_grid(cands: list[str], must: str, target: int, maxdim: int, rng: random.Random, tries=60, wheel=None):
    best = None
    for _ in range(tries):
        g = Grid()
        g.place(must, rng.choice("HV") if len(must) <= maxdim else "H", 0, 0)
        pool = [w for w in cands if w != must]
        rng.shuffle(pool)
        pool.sort(key=lambda w: -len(w) + rng.random() * 2.2)
        for w in pool:
            if len(g.words) >= target:
                break
            opts = g.options(w, maxdim)
            if not opts:
                continue
            opts.sort(key=lambda o: (-o[0], rng.random()))
            k, d, r, c = opts[0] if rng.random() < 0.7 else rng.choice(opts)
            g.place(w, d, r, c)
        s = g.score() + (6 if len(g.words) >= target else 0)
        if wheel is not None and not covers(g, wheel):
            s -= 1000
        if best is None or s > best[0]:
            best = (s, g)
    return best[1]


# ---------------------------------------------------------------- pipeline
def load_phases(dialect):
    master = json.loads((HERE / "phases_master.json").read_text(encoding="utf-8"))
    out = []
    for item in master:
        loc = item[dialect]
        out.append({
            "id": item["id"], "order": item["order"], "worldId": item["worldId"],
            "worldTitle": loc["worldTitle"], "regionTag": loc["regionTag"],
            "category": item["category"], "title": loc["title"],
            "shortTeaser": loc["shortTeaser"], "fullStory": loc["fullStory"],
            "image": item.get("image", item["id"]),  # new places may reuse an existing picture
            "accent": item["accentColorHex"],
            "levelStart": item["levelStart"], "levelEnd": item["levelEnd"],
        })
    return out


def load_dictionary(dialect: str) -> list[tuple]:
    rows = []
    path = HERE / "wordlists" / f"{dialect}_dictionary.tsv"
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("#") or not line.strip():
            continue
        w, tier, d, f, kind, pos = line.split("\t")
        rows.append((w, float(d), int(f), kind, pos))
    return rows


def productive(w: str, pos: str, dialect: str) -> bool:
    """Unattested words built by a productive pattern (Kurmanji bi-...-î / bê-..., Sorani
    negated or conjugated verb forms) read as made up in a grid, so they stay bonus-only."""
    if dialect == "kurmanji":
        return (w.startswith("BI") and w.endswith("Î")) or w.startswith("BÊ") or w.endswith(("BÛYÎ", "KIRÎ"))
    if pos in ("verb", "verb_noun", "lex") and w[:2] in ("نە", "مە"):
        return True
    return w.endswith(("ت", "یت", "ێت", "تە", "مان", "تان"))


def sig(w) -> str:
    return "".join(sorted(w))


def sub_sigs(letters: str) -> set:
    """All distinct sub-multisets (size >= 3) of a wheel, as sorted signatures."""
    out = set()
    n = len(letters)
    for k in range(3, n + 1):
        for combo in itertools.combinations(letters, k):
            out.add("".join(combo))
    return out


_SUBSIG_CACHE: dict = {}


def cached_sub_sigs(letters: str) -> set:
    s = _SUBSIG_CACHE.get(letters)
    if s is None:
        s = _SUBSIG_CACHE[letters] = sub_sigs(letters)
    return s


MEANING_REQUIRED = {"kurmanji"}


def with_english(dialect: str) -> set:
    """Words that have an English meaning in the open sources, a draft or a review."""
    out = set()
    for line in (HERE / "sources" / f"meanings_{dialect}.tsv").read_text(encoding="utf-8").splitlines():
        c = line.split("\t")
        if not line.startswith("#") and len(c) > 3 and c[3].strip():
            out.add(c[0])
    from verify import draft_rows

    for w, en, _ku, flag in draft_rows(dialect):
        k = normalize(w.strip().lower() if dialect == "kurmanji" else w.strip(), dialect)
        if k and en.strip() and not flag.strip():
            out.add(k)
    rv = HERE / "wordlists" / f"reviewed_{dialect}.tsv"
    if rv.exists():
        for line in rv.read_text(encoding="utf-8").splitlines():
            c = line.split("\t")
            if not line.startswith("#") and len(c) > 1 and c[1].strip():
                k = normalize(c[0].strip().lower() if dialect == "kurmanji" else c[0].strip(), dialect)
                if k:
                    out.add(k)
    return out


def generate(dialect: str, count: int | None = None, seed: int = 7, keep: list | None = None):
    """keep: the current levels. Levels whose grid uses no blocked word are kept exactly (blocked
    bonus words dropped), so players' puzzles stay stable; only the others are rebuilt."""
    rng = random.Random(seed + (1 if dialect == "sorani" else 2))
    block = set()
    bf = HERE / BLOCK_FILES[dialect]
    if bf.exists():
        block = {normalize(w, dialect) for w in read_list(bf)} - {None}

    rows = [r for r in load_dictionary(dialect) if r[0] not in block]
    # Grid words: attested in real text, or hand-curated ("main"). Unattested plain nouns are
    # allowed sparingly in harder levels ("extra": news text rarely says "key" or "magpie").
    # Everything else is bonus-only.
    main = {r[0] for r in rows if r[2] > 0 or r[3] == "core"}
    # Unattested dictionary words are valid but rarer: they come in the second half of the curve.
    extra = {r[0] for r in rows if r[0] not in main and not productive(r[0], r[4], dialect)}
    if dialect in VERIFY_DIALECTS:
        # Only verified real words go in grids; the rest stay bonus-only until reviewed (verify.py).
        from verify import verified_set

        ok = verified_set(dialect)
        before = len(main) + len(extra)
        main, extra = main & ok, extra & ok
        print(f"  {dialect}: {before - len(main) - len(extra)} unverified words kept bonus-only")
    if dialect in MEANING_REQUIRED:
        # Players tap grid words to see their meaning: words with no English meaning anywhere
        # (mostly rare dictionary-only forms) stay bonus-only.
        known = with_english(dialect)
        before = len(main) + len(extra)
        main, extra = main & known, extra & known
        print(f"  {dialect}: {before - len(main) - len(extra)} words without an English meaning kept bonus-only")
    grid_rows = sorted((r for r in rows if r[0] in main or r[0] in extra), key=lambda r: (r[0] in extra, r[1]))
    q = {r[0]: i / max(1, len(grid_rows) - 1) for i, r in enumerate(grid_rows)}  # 0 = easiest
    pos_of = {r[0]: r[4] for r in rows}

    def pos_group(w: str) -> str:
        p = pos_of.get(w, "")
        return "noun" if p.startswith("noun") or p in ("lex", "core") else ("verb" if p.startswith("verb") else "adj")
    grid_by_sig: dict = {}
    for r in grid_rows:
        grid_by_sig.setdefault(sig(r[0]), []).append(r[0])
    all_by_sig: dict = {}
    for r in rows:
        all_by_sig.setdefault(sig(r[0]), []).append(r[0])
    print(f"  {dialect}: {len(rows)} dictionary words, {len(main)} common + {len(extra)} extra grid-eligible")

    phases = load_phases(dialect)
    total = count or LEVEL_COUNTS[dialect]
    start = 1
    phase_of = {}
    for ph, n in zip(phases, phase_lengths(len(phases), total)):
        ph["levelStart"], ph["levelEnd"] = start, start + n - 1
        for i in range(start, start + n):
            phase_of[i] = ph["id"]
        start += n

    # The wheel's seed (longest) word is a common word early on; from 25% of the curve rarer
    # words can seed wheels too, otherwise most of them could never fit in any grid.
    by_len: dict = {}
    by_len_rare: dict = {}
    for r in grid_rows:
        (by_len if r[0] in main else by_len_rare).setdefault(len(r[0]), []).append(r[0])

    used_seeds: set = set()
    relaxed = Counter()
    last_used: dict = {}
    uses = Counter()
    levels = []
    kept_lv: dict = {}
    future: dict = {}  # word -> sorted levels where a kept level uses it
    if keep:
        eligible = main | extra  # a kept level may only use words that are still grid words
        for lv in keep:
            if lv["n"] <= total and all(w["w"] not in block and w["w"] in eligible for w in lv["words"]):
                kept_lv[lv["n"]] = {**lv, "bonus": [b for b in lv["bonus"] if b not in block]}
                for w in lv["words"]:
                    future.setdefault(w["w"], []).append(lv["n"])
        print(f"  {dialect}: keeping {len(kept_lv)} levels, rebuilding {total - len(kept_lv)}")
    for lvl in range(1, total + 1):
        if lvl in kept_lv:
            lv = kept_lv[lvl]
            for w in lv["words"]:
                last_used[w["w"]] = lvl
                uses[w["w"]] += 1
            used_seeds.add(max((w["w"] for w in lv["words"]), key=len))
            levels.append(lv)
            continue
        sp = spec_for(lvl, total, rng)
        qmax, qt = sp["qmax"], sp["qtarget"]
        lo_words, hi_words = sp["words"]

        def subs_for(letters, cap):
            out = []
            for sg in cached_sub_sigs(letters):
                for w in grid_by_sig.get(sg, ()):
                    if q[w] <= cap:
                        out.append(w)
            return out

        def fresh(w):
            gap = lvl - last_used.get(w, -10_000)
            nxt = next((n for n in future.get(w, ()) if n > lvl), None)
            if nxt is not None:
                gap = min(gap, nxt - lvl)
            return 1.0 if gap > REPEAT_GAP else max(0.0, gap / REPEAT_GAP) * 0.5

        best = None
        relax = 0
        while best is None and relax < 8:
            # if the pool runs dry, loosen rarity cap, freshness and word count step by step
            cap = min(1.0, qmax + 0.07 * relax)
            min_fresh = 0.55  # hard rule: never reuse a grid word within REPEAT_GAP levels
            need = max(3, lo_words - relax // 2)
            sizes = (sp["wheel"], sp["wheel"] - 1, sp["wheel"] + 1, sp["wheel"] - 2)
            if relax >= 6:  # last resort (few verified long words): any wheel size
                sizes += tuple(range(10, 4, -1))
            for n in sizes:
                seeds = by_len.get(n, [])
                if (lvl - 1) / max(1, total - 1) >= 0.25:
                    seeds = seeds + by_len_rare.get(n, [])
                pool = [w for w in seeds if q[w] <= cap and (w not in used_seeds or relax >= 4) and fresh(w) > min_fresh
                        and uses[w] < max_uses(w)]
                if not pool:
                    continue
                for seed_w in rng.sample(pool, min(len(pool), 350)):
                    letters = sig(seed_w)
                    subs = [w for w in subs_for(letters, cap)
                            if (fresh(w) > min_fresh and (uses[w] < max_uses(w) or relax >= 3)) or w == seed_w]
                    if len(subs) < need:
                        continue
                    k = min(len(subs), hi_words)
                    mean_q = sum(q[w] for w in subs) / len(subs)
                    fr = sum(fresh(w) for w in subs) / len(subs)
                    # coverage: favour wheels that bring dictionary words never used in a grid yet
                    new = min(hi_words, sum(1 for w in subs if w not in uses))
                    # variety: a level reads better with a mix of nouns, verbs and adjectives
                    kinds = len({pos_group(w) for w in subs})
                    val = (k * 2.0 + fr * 6 + new * 4.0 - abs(mean_q - qt) * 12 + fresh(seed_w) * 4
                           + (6 if seed_w not in uses else 0) + min(kinds, 3) * 1.5 + rng.random() * 3)
                    if best is None or val > best[0]:
                        best = (val, seed_w, subs)
                if best is not None:
                    break
            relax += 1
        relaxed[relax - 1] += 1
        if best is None:
            raise SystemExit(f"{dialect}: no wheel for level {lvl}")
        _, seed_w, sub_core = best
        used_seeds.add(seed_w)
        wheel_letters = sig(seed_w)
        letters_pool = Counter(wheel_letters)
        target = rng.randint(lo_words, hi_words)
        # prefer fresh words close to the level's target difficulty
        cands = sorted(sub_core, key=lambda w: (1 - fresh(w)) * 3 + min(uses[w], 4) * 2.5
                       + abs(q[w] - qt) * 2 + rng.random() * 0.6)
        p = (lvl - 1) / max(1, total - 1)
        max_extra = 0 if p < 0.12 else int(2 + 8 * (p - 0.12) / 0.88)  # up to ~10 rarer words per late level
        kept, n_extra = [], 0
        for w in cands:
            if w in extra:
                if n_extra >= max_extra:
                    continue
                n_extra += 1
            kept.append(w)
        cands = kept
        g = build_grid(cands, seed_w, target, sp["maxdim"], rng, wheel=letters_pool)
        if len(g.words) < min(target, 3):
            g = build_grid(cands, seed_w, target, sp["maxdim"] + 1, rng, tries=150, wheel=letters_pool)
        if len(g.words) < 3:  # last resort: every candidate, bigger board, many tries
            g = build_grid(sub_core, seed_w, max(target, 4), sp["maxdim"] + 2, rng, tries=400, wheel=letters_pool)
        for w, *_ in g.words:
            last_used[w] = lvl
            uses[w] += 1
        r0, r1, c0, c1 = g.bounds()
        rows_n, cols = r1 - r0 + 1, c1 - c0 + 1
        words_out = []
        for w, d, r, c in sorted(g.words, key=lambda x: (x[2], x[3])):
            r -= r0
            c -= c0
            if dialect == "sorani":
                # mirror: logical LTR col -> physical col; H starts at rightmost
                c = cols - 1 - c
            words_out.append({"w": w, "d": d, "r": r, "c": c})
        grid_words = {w for w, *_ in g.words}
        letters = list(wheel_letters)
        rng.shuffle(letters)
        bonus = sorted({w for sg in cached_sub_sigs(wheel_letters) for w in all_by_sig.get(sg, ()) if w not in grid_words})
        level = {
            "n": lvl, "phase": phase_of.get(lvl, phases[-1]["id"]),
            "letters": letters, "rows": rows_n, "cols": cols,
            "words": words_out, "bonus": bonus,
        }
        if lvl > 4 and rng.random() < 0.4:
            cells = cells_of(level, dialect)
            inter = [k for k, v in Counter(cells).items() if v > 1]
            pick = rng.choice(inter or list(set(cells)))
            level["stars"] = [{"r": pick[0], "c": pick[1]}]
        levels.append(level)
    write_review(dialect, rows, levels, uses)
    distinct = len(uses)
    print(f"  {dialect}: {distinct} distinct grid words used ({distinct / len(rows):.0%} of {len(rows)}), "
          f"max reuse {max(uses.values())}, relax steps {dict(sorted(relaxed.items()))}")
    return phases, levels


def write_review(dialect: str, rows: list, levels: list, uses: Counter):
    """docs/word_review/<dialect>_words.csv: every dictionary word, where it first appears."""
    import csv

    from kurdish import to_display

    first: dict = {}
    for lv in levels:
        for wd in lv["words"]:
            first.setdefault(wd["w"], lv["n"])
    tier = {}
    for line in (HERE / "wordlists" / f"{dialect}_dictionary.tsv").read_text(encoding="utf-8").splitlines():
        if not line.startswith("#") and line.strip():
            parts = line.split("\t")
            tier[parts[0]] = parts[1]
    out = ROOT / "docs" / "word_review" / f"{dialect}_words.csv"
    out.parent.mkdir(parents=True, exist_ok=True)
    with open(out, "w", encoding="utf-8-sig", newline="") as f:
        cw = csv.writer(f)
        cw.writerow(["word", "first_level", "grid_uses", "tier", "difficulty", "corpus_freq", "source", "pos"])
        for w, d, fq, kind, pos in sorted(rows, key=lambda r: (first.get(r[0], 10**9), r[1])):
            cw.writerow([to_display(w, dialect), first.get(w, ""), uses.get(w, 0), tier.get(w, ""), d, fq, kind, pos])


def cells_of(level, dialect):
    out = []
    for wd in level["words"]:
        for i in range(len(wd["w"])):
            if wd["d"] == "V":
                out.append((wd["r"] + i, wd["c"]))
            else:
                out.append((wd["r"], wd["c"] + (-i if dialect == "sorani" else i)))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dialect", choices=["sorani", "kurmanji", "both"], default="both")
    ap.add_argument("--count", type=int, default=None)
    ap.add_argument("--out", default=str(ROOT / "assets" / "data"))
    ap.add_argument("--keep", action="store_true", help="keep current levels that use no blocked word; rebuild only the rest")
    args = ap.parse_args()
    from validate import validate
    for d in (["sorani", "kurmanji"] if args.dialect == "both" else [args.dialect]):
        keep = None
        if args.keep:
            keep = json.loads((Path(args.out) / d / "levels.json").read_text(encoding="utf-8"))
        phases, levels = generate(d, args.count, keep=keep)
        errs = validate(levels, d)
        if errs:
            print("\n".join(errs[:30]))
            raise SystemExit(f"[FAIL] {d}: {len(errs)} errors")
        od = Path(args.out) / d
        od.mkdir(parents=True, exist_ok=True)
        (od / "phases.json").write_text(json.dumps(phases, ensure_ascii=False, indent=1), encoding="utf-8")
        # one level per line: still a JSON array, and the app decodes a level only when needed
        (od / "levels.json").write_text(
            "[\n" + ",\n".join(json.dumps(lv, ensure_ascii=False, separators=(",", ":")) for lv in levels) + "\n]\n",
            encoding="utf-8")
        nw = [len(l["words"]) for l in levels]
        print(f"[OK] {d}: {len(levels)} levels, words/level avg {sum(nw)/len(nw):.1f} (min {min(nw)}, max {max(nw)})")


if __name__ == "__main__":
    main()
