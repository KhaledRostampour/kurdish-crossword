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
import random
from collections import Counter
from pathlib import Path

from kurdish import load_lexicon, normalize, read_list

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent

LEX_FILES = {"sorani": "lexicon/ckb-Arab.dic", "kurmanji": "lexicon/kmr-Latn.dic"}
CORE_FILES = {"sorani": "wordlists/sorani_core.txt", "kurmanji": "wordlists/kurmanji_core.txt"}
BLOCK_FILES = {"sorani": "wordlists/sorani_block.txt", "kurmanji": "wordlists/kurmanji_block.txt"}


# ---------------------------------------------------------------- difficulty
def spec_for(level: int) -> dict:
    if level <= 4:
        return dict(wheel=(3, 4), words=(3, 4), maxdim=5, ext=0)
    if level <= 12:
        return dict(wheel=(4, 5), words=(4, 6), maxdim=7, ext=0)
    if level <= 32:
        return dict(wheel=(5, 5), words=(5, 7), maxdim=8, ext=0)
    if level <= 80:
        return dict(wheel=(5, 6), words=(5, 9), maxdim=9, ext=0)
    if level <= 180:
        return dict(wheel=(5, 6), words=(6, 11), maxdim=9, ext=0)
    return dict(wheel=(6, 7), words=(7, 13), maxdim=10, ext=0)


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


def generate(dialect: str, count: int, seed: int = 7):
    rng = random.Random(seed + (1 if dialect == "sorani" else 2))
    lex = load_lexicon(HERE / LEX_FILES[dialect], dialect)
    block = set()
    bf = HERE / BLOCK_FILES[dialect]
    if bf.exists():
        block = {normalize(w, dialect) for w in read_list(bf)} - {None}

    core_order = []
    for w in read_list(HERE / CORE_FILES[dialect]):
        n = normalize(w, dialect)
        if n and 3 <= len(n) <= 8 and n not in block and n not in core_order:
            core_order.append(n)
    core = set(core_order)
    rank = {w: i for i, w in enumerate(core_order)}
    ext = {w for w, p in lex.items() if p in ("noun", "noun_fem", "noun_masc", "adj") and 3 <= len(w) <= 7
           and w not in block}
    bonus_dict = {w for w in lex if 3 <= len(w) <= 8 and w not in block} | core

    bonus_list = sorted(bonus_dict)
    phases = load_phases(dialect)
    phase_of = {}
    for p in phases:
        for n in range(p["levelStart"], p["levelEnd"] + 1):
            phase_of[n] = p["id"]

    # ---- candidate wheel pool: single core words + unions of two core words
    pool_map: dict = {}

    def add_wheel(letters_counter, is_word):
        key = "".join(sorted(letters_counter.elements()))
        if key in pool_map:
            if is_word:
                pool_map[key]["word"] = True
            return
        n = len(key)
        if not 3 <= n <= 7:
            return
        subs = subwords(letters_counter, core)
        if len(subs) < 3:
            return
        # every wheel letter must be needed by some word (max multiplicity covered)
        need = Counter()
        for w in subs:
            for k, v in Counter(w).items():
                need[k] = max(need[k], v)
        if need != letters_counter:
            return
        pool_map[key] = {"key": key, "subs": subs, "word": is_word, "n": n}

    for w in core_order:
        if 3 <= len(w) <= 7:
            add_wheel(Counter(w), True)
    short = [w for w in core_order if 3 <= len(w) <= 5]
    prng = random.Random(99)
    for _ in range(60000):
        a1, b1 = prng.choice(short), prng.choice(short)
        u = Counter(a1) | Counter(b1)
        if 4 <= sum(u.values()) <= 7:
            add_wheel(u, False)
    wheels = list(pool_map.values())
    print(f"  {dialect}: {len(wheels)} candidate wheels")

    used_keys: set = set()
    levels = []
    word_use = Counter()
    for lvl in range(1, count + 1):
        sp = spec_for(lvl)
        lo, hi = sp["wheel"]
        best = None
        for wh in wheels:
            if wh["key"] in used_keys or not lo <= wh["n"] <= hi:
                continue
            subs = wh["subs"]
            if lvl <= 12:
                subs = [w for w in subs if rank[w] < 260]
            if len(subs) < 3:
                continue
            k = min(len(subs), sp["words"][1])
            freshness = sum(1.0 / (1 + word_use[w]) for w in subs) / len(subs)
            val = k * 3 + freshness * 6 + (3 if wh["word"] else 0) + rng.random() * 4
            if len(subs) < sp["words"][0]:
                val -= 10
            if best is None or val > best[0]:
                best = (val, wh, subs)
        if best is None:
            raise SystemExit(f"{dialect}: no wheel for level {lvl}")
        _, wh, sub_core = best
        used_keys.add(wh["key"])
        letters_pool = Counter(wh["key"])
        must = max(sub_core, key=lambda w: (len(w), -word_use[w], rng.random()))
        target = rng.randint(sp["words"][0], sp["words"][1])
        cands = sorted(sub_core, key=lambda w: word_use[w] + rng.random() * 2)
        g = build_grid(cands, must, target, sp["maxdim"], rng, wheel=letters_pool)
        if len(g.words) < min(target, 3):
            g = build_grid(cands, must, target, sp["maxdim"] + 1, rng, tries=150, wheel=letters_pool)
        for w, *_ in g.words:
            word_use[w] += 1
        sw = wh["key"]
        r0, r1, c0, c1 = g.bounds()
        rows, cols = r1 - r0 + 1, c1 - c0 + 1
        words_out = []
        for w, d, r, c in sorted(g.words, key=lambda x: (x[2], x[3])):
            r -= r0
            c -= c0
            if dialect == "sorani":
                # mirror: logical LTR col -> physical col; H starts at rightmost
                c = cols - 1 - c
            words_out.append({"w": w, "d": d, "r": r, "c": c})
        grid_words = {w for w, *_ in g.words}
        letters = list(sw)
        rng.shuffle(letters)
        bonus = sorted(w for w in subwords(Counter(sw), bonus_list) if w not in grid_words)
        level = {
            "n": lvl, "phase": phase_of.get(lvl, phases[-1]["id"]),
            "letters": letters, "rows": rows, "cols": cols,
            "words": words_out, "bonus": bonus,
        }
        if lvl > 4 and rng.random() < 0.4:
            cells = cells_of(level, dialect)
            inter = [k for k, v in Counter(cells).items() if v > 1]
            pick = rng.choice(inter or list(set(cells)))
            level["stars"] = [{"r": pick[0], "c": pick[1]}]
        levels.append(level)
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
    ap.add_argument("--count", type=int, default=360)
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
