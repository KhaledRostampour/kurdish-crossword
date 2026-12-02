"""Kurdish text normalization shared by the offline tools.

Must stay in exact parity with lib/core/l10n/kurdish_normalizer.dart.
"""
from __future__ import annotations

import re
import unicodedata
from typing import Optional

KURMANJI_LETTERS = list("ABCÇDEÊFGHIÎJKLMNOPQRSŞTUÛVWXYZ")
_KMR_LOWER = "abcçdeêfghiîjklmnopqrsştuûvwxyz"
KURMANJI_UPPER_MAP = {l: u for l, u in zip(_KMR_LOWER, KURMANJI_LETTERS)}
KURMANJI_UPPER_MAP.update({u: u for u in KURMANJI_LETTERS})

SORANI_LETTERS = [
    "ئ", "ا", "ب", "پ", "ت", "ج", "چ", "ح", "خ", "د", "ر", "ڕ", "ز", "ژ",
    "س", "ش", "ع", "غ", "ف", "ڤ", "ق", "ک", "گ", "ل", "ڵ", "م", "ن", "ھ",
    "ە", "و", "ۆ", "ی", "ێ",
]
SORANI_SET = set(SORANI_LETTERS)
_AR_STRIP = re.compile(r"[ـً-ٰٟ‌‍‎‏]")


def normalize(word: str, dialect: str) -> Optional[str]:
    """Canonical form used on tiles and for matching, or None if invalid."""
    w = word.strip()
    if not w:
        return None
    if dialect == "kurmanji":
        w = unicodedata.normalize("NFC", w)
        out = []
        for ch in w:
            m = KURMANJI_UPPER_MAP.get(ch)
            if m is None:
                return None
            out.append(m)
        return "".join(out)
    if dialect == "sorani":
        w = _AR_STRIP.sub("", w)
        w = (w.replace("ك", "ک").replace("ي", "ی").replace("ى", "ی")
             .replace("ة", "ە").replace("ه", "ھ").replace("أ", "ئ")
             .replace("إ", "ئ").replace("ؤ", "ۆ"))
        for ch in w:
            if ch not in SORANI_SET:
                return None
        return w
    raise ValueError(dialect)


def to_display(word: str, dialect: str) -> str:
    """Natural reading form (lowercase Kurmanji / connected Sorani)."""
    if dialect == "kurmanji":
        inv = {u: l for l, u in zip(_KMR_LOWER, KURMANJI_LETTERS)}
        return "".join(inv.get(c, c) for c in word)
    return word


def read_list(path) -> list[str]:
    out = []
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        out.append(line)
    return out


def load_lexicon(path, dialect: str) -> dict[str, str]:
    """Returns {normalized_word: pos} for non-proper-noun lemmas."""
    lex: dict[str, str] = {}
    lines = open(path, encoding="utf-8").read().splitlines()[1:]
    for line in lines:
        if not line.strip():
            continue
        head = line.split()[0]
        word = head.split("/")[0]
        m = re.search(r"po:(\w+)", line)
        pos = m.group(1) if m else "?"
        if pos == "propn":
            continue
        n = normalize(word, dialect)
        if n:
            lex.setdefault(n, pos)
    return lex
