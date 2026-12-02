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
# Levels per phase: short early phases (quick sense of progress), long late ones.
PHASE_LENGTHS = [8, 8, 10, 10, 12, 14, 14, 16, 16, 18] + [20] * 10 + [25] * 10  # 576 levels
REPEAT_GAP = 150  # a grid word is not reused within this many levels


def spec_for(level: int, total: int, rng: random.Random) -> dict:
    """Smooth difficulty curve: wheel size, word count and word rarity all rise slowly."""
    p = (level - 1) / max(1, total - 1)
    if level <= 3:
        wheel, words, maxdim = 3, (3, 3), 5
    elif level <= 10:
        wheel, words, maxdim = 4, (3, 5), 6
    elif level <= 40:
        wheel, words, maxdim = (4 if rng.random() < 0.25 else 5), (4, 6), 7
    elif level <= 110:
        wheel, words, maxdim = (6 if rng.random() < (level - 40) / 140 else 5), (5, 8), 8
    elif level <= 220:
        wheel, words, maxdim = (5 if rng.random() < 0.15 else 6), (6, 9), 9
    elif level <= 380:
        wheel, words, maxdim = (7 if rng.random() < (level - 220) / 320 else 6), (7, 11), 10
    else:
        wheel, words, maxdim = (6 if rng.random() < 0.2 else 7), (8, 12), 10
    # word rarity: quantile ceiling and the average the level aims for
    qmax = min(1.0, 0.10 + 0.95 * p ** 0.75)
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
            "image": item["id"],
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


def generate(dialect: str, count: int | None = None, seed: int = 7):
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
    extra = {r[0] for r in rows if r[0] not in main and r[4].startswith("noun") and len(r[0]) <= 6}
    grid_rows = sorted((r for r in rows if r[0] in main or r[0] in extra), key=lambda r: (r[0] in extra, r[1]))
    q = {r[0]: i / max(1, len(grid_rows) - 1) for i, r in enumerate(grid_rows)}  # 0 = easiest
    grid_by_sig: dict = {}
    for r in grid_rows:
        grid_by_sig.setdefault(sig(r[0]), []).append(r[0])
    all_by_sig: dict = {}
    for r in rows:
        all_by_sig.setdefault(sig(r[0]), []).append(r[0])
    print(f"  {dialect}: {len(rows)} dictionary words, {len(main)} common + {len(extra)} extra grid-eligible")

    phases = load_phases(dialect)
    start = 1
    phase_of = {}
    for ph, n in zip(phases, PHASE_LENGTHS):
        ph["levelStart"], ph["levelEnd"] = start, start + n - 1
        for i in range(start, start + n):
            phase_of[i] = ph["id"]
        start += n
    total = count or (start - 1)

    by_len: dict = {}
    for r in grid_rows:
        if r[0] in main:  # the wheel's seed (longest) word is always a common one
            by_len.setdefault(len(r[0]), []).append(r[0])

    used_seeds: set = set()
    relaxed = Counter()
    last_used: dict = {}
    uses = Counter()
    levels = []
    for lvl in range(1, total + 1):
        sp = spec_for(lvl, total, rng)
        qmax, qt = sp["qmax"], sp["qtarget"]
        lo_words, hi_words = sp["words"]

        def subs_for(letters, cap):
            out = []
            for sg in sub_sigs(letters):
                for w in grid_by_sig.get(sg, ()):
                    if q[w] <= cap:
                        out.append(w)
            return out

        def fresh(w):
            gap = lvl - last_used.get(w, -10_000)
            return 1.0 if gap > REPEAT_GAP else max(0.0, gap / REPEAT_GAP) * 0.5

        best = None
        relax = 0
        while best is None and relax < 8:
            # if the pool runs dry, loosen rarity cap, freshness and word count step by step
            cap = min(1.0, qmax + 0.07 * relax)
            min_fresh = 0.55 if relax < 3 else max(0.0, 0.2 - 0.05 * (relax - 3))
            need = max(3, lo_words - relax // 2)
            for n in (sp["wheel"], sp["wheel"] - 1, sp["wheel"] + 1):
                pool = [w for w in by_len.get(n, ()) if q[w] <= cap and w not in used_seeds and fresh(w) > min_fresh]
                if not pool:
                    continue
                for seed_w in rng.sample(pool, min(len(pool), 350)):
                    letters = sig(seed_w)
                    subs = [w for w in subs_for(letters, cap) if fresh(w) > min_fresh or w == seed_w]
                    if len(subs) < need:
                        continue
                    k = min(len(subs), hi_words)
                    mean_q = sum(q[w] for w in subs) / len(subs)
                    fr = sum(fresh(w) for w in subs) / len(subs)
                    val = k * 2.0 + fr * 8 - abs(mean_q - qt) * 12 + fresh(seed_w) * 4 + rng.random() * 3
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
        cands = sorted(sub_core, key=lambda w: (1 - fresh(w)) * 3 + abs(q[w] - qt) * 2 + rng.random() * 0.6)
        max_extra = int(1 + 2.5 * (lvl - 1) / max(1, total - 1)) if lvl > 60 else 0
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
        bonus = sorted({w for sg in sub_sigs(wheel_letters) for w in all_by_sig.get(sg, ()) if w not in grid_words})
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
    distinct = len(uses)
    print(f"  {dialect}: {distinct} distinct grid words used, max reuse {max(uses.values())}, relax steps {dict(sorted(relaxed.items()))}")
    return phases, levels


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
    args = ap.parse_args()
    from validate import validate
    for d in (["sorani", "kurmanji"] if args.dialect == "both" else [args.dialect]):
        phases, levels = generate(d, args.count)
        errs = validate(levels, d)
        if errs:
            print("\n".join(errs[:30]))
            raise SystemExit(f"[FAIL] {d}: {len(errs)} errors")
        od = Path(args.out) / d
        od.mkdir(parents=True, exist_ok=True)
        (od / "phases.json").write_text(json.dumps(phases, ensure_ascii=False, indent=1), encoding="utf-8")
        (od / "levels.json").write_text(json.dumps(levels, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        nw = [len(l["words"]) for l in levels]
        print(f"[OK] {d}: {len(levels)} levels, words/level avg {sum(nw)/len(nw):.1f} (min {min(nw)}, max {max(nw)})")


if __name__ == "__main__":
    main()
