"""Which words count as verified real words (allowed in puzzle grids).

A word is verified when ANY of these holds:
  * a dictionary source knows it: Kurdish/English/Sorani Wiktionary, KurdNet, or the English
    Wiktionary translation tables (sources/meanings_<d>.tsv "sources" column, Wikipedia alone does not count)
  * it is a hand-curated core word (wordlists/<d>_core.txt)
  * the reviewer approved or corrected it (wordlists/approved_<d>.txt, wordlists/reviewed_<d>.tsv)
  * it is among the most frequent corpus words AND comes from the Hunspell lemma list
    (not only from the KLPT lexicon, where most odd entries come from)
Unverified words stay in the game as bonus words only, until the reviewer approves them.
"""
from __future__ import annotations

from pathlib import Path

from kurdish import normalize, read_list

HERE = Path(__file__).resolve().parent
FREQUENT_TOP = 6000  # rank among dictionary words by corpus frequency


def _key(w: str, d: str):
    return normalize(w.strip().lower() if d == "kurmanji" else w.strip(), d)


def verified_set(d: str) -> set:
    ok = set()
    mp = HERE / "sources" / f"meanings_{d}.tsv"
    if mp.exists():
        for line in mp.read_text(encoding="utf-8").splitlines():
            if line.startswith("#"):
                continue
            c = line.split("\t")
            srcs = c[7] if len(c) > 7 else ""
            if any(s.strip() and s.strip() != "wikipedia" for s in srcs.split(",")):
                ok.add(c[0])
    for name in (f"{d}_core.txt", f"approved_{d}.txt"):
        p = HERE / "wordlists" / name
        if p.exists():
            ok |= {_key(w, d) for w in read_list(p)} - {None}
    rp = HERE / "wordlists" / f"reviewed_{d}.tsv"
    if rp.exists():
        for line in rp.read_text(encoding="utf-8").splitlines():
            if line.strip() and not line.startswith("#"):
                k = _key(line.split("\t")[0], d)
                if k:
                    ok.add(k)
    rows = []
    for line in (HERE / "wordlists" / f"{d}_dictionary.tsv").read_text(encoding="utf-8").splitlines():
        if line.startswith("#") or not line.strip():
            continue
        w, _tier, _d, f, _kind, pos = line.split("\t")
        rows.append((int(f), w, pos))
    rows.sort(reverse=True)
    for f, w, pos in rows[:FREQUENT_TOP]:
        if f > 0 and pos != "lex":
            ok.add(w)
    # words flagged while writing meanings (fragments, verb forms, function words...) are not
    # puzzle words, whatever the rules above say; approved/reviewed words win over the flags
    reviewed_ok = set()
    for name in (f"approved_{d}.txt",):
        p = HERE / "wordlists" / name
        if p.exists():
            reviewed_ok |= {_key(w, d) for w in read_list(p)} - {None}
    return (ok - flagged(d)) | reviewed_ok


KEEP_FLAGS = ("dialect form", "loan word", "derived form", "also a name")


def draft_rows(d: str):
    """All draft files for a dialect: wordlists/drafts_<d>.tsv, drafts_<d>_2.tsv, ..."""
    for p in sorted((HERE / "wordlists").glob(f"drafts_{d}*.tsv")):
        for line in p.read_text(encoding="utf-8").splitlines():
            if line.strip() and not line.startswith("#"):
                yield (line.split("\t") + ["", "", "", ""])[:4]


def flagged(d: str) -> set:
    out = set()
    for w, _en, _ku, flag in draft_rows(d):
        f = flag.strip()
        if f and f not in KEEP_FLAGS:
            k = _key(w, d)
            if k:
                out.add(k)
    return out
