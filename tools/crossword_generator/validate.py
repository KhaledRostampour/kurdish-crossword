"""Strict integrity validator for generated level packs (mirrors Flutter runtime rules)."""
from __future__ import annotations

from collections import Counter, deque


def word_cells(wd, dialect):
    cells = []
    for i in range(len(wd["w"])):
        if wd["d"] == "V":
            cells.append((wd["r"] + i, wd["c"]))
        else:
            cells.append((wd["r"], wd["c"] + (-i if dialect == "sorani" else i)))
    return cells


def validate(levels, dialect):
    errs = []
    for idx, lv in enumerate(levels, 1):
        lid = f"L{lv['n']}"
        if lv["n"] != idx:
            errs.append(f"{lid}: non-sequential numbering")
        pool = Counter(lv["letters"])
        board = {}
        seen = set()
        for wd in lv["words"]:
            w = wd["w"]
            if w in seen:
                errs.append(f"{lid}: duplicate word {w}")
            seen.add(w)
            if any(Counter(w)[k] > pool[k] for k in Counter(w)):
                errs.append(f"{lid}: {w} not constructible from wheel")
            for ch, cell in zip(w, word_cells(wd, dialect)):
                r, c = cell
                if not (0 <= r < lv["rows"] and 0 <= c < lv["cols"]):
                    errs.append(f"{lid}: {w} out of bounds at {cell}")
                if cell in board and board[cell] != ch:
                    errs.append(f"{lid}: conflict at {cell} ({board[cell]} vs {ch})")
                board[cell] = ch
        # every maximal horizontal/vertical run of length>=2 must be a placed word
        placed = {(wd["d"], tuple(word_cells(wd, dialect))) for wd in lv["words"]}
        for d, (dr, dc) in (("H", (0, 1)), ("V", (1, 0))):
            for (r, c) in board:
                if (r - dr, c - dc) in board:
                    continue
                run = []
                p = (r, c)
                while p in board:
                    run.append(p)
                    p = (p[0] + dr, p[1] + dc)
                if len(run) >= 2:
                    key = tuple(run if not (d == "H" and dialect == "sorani") else list(reversed(run)))
                    if (d, key) not in placed:
                        errs.append(f"{lid}: accidental run {d} at {run[0]} len {len(run)}")
        # connectivity
        if board:
            start = next(iter(board))
            q = deque([start])
            vis = {start}
            while q:
                r, c = q.popleft()
                for nb in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
                    if nb in board and nb not in vis:
                        vis.add(nb)
                        q.append(nb)
            if len(vis) != len(board):
                errs.append(f"{lid}: disconnected grid")
        need = Counter()
        for wd in lv["words"]:
            for k, v in Counter(wd["w"]).items():
                need[k] = max(need[k], v)
        if need != pool:
            errs.append(f"{lid}: wheel has letters no word needs")
        if len(lv["words"]) < 3:
            errs.append(f"{lid}: only {len(lv['words'])} words")
    return errs
