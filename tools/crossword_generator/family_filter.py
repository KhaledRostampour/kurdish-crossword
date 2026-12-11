"""Keep the game family-friendly.

1. BLOCK: words whose main meaning is sexual, obscene, an insult or a slur. They are added to
   wordlists/<dialect>_block.txt so they never appear in puzzles or as bonus words.
2. clean_entry(): drops crude senses from meanings of the remaining words
   (e.g. NAN keeps "bread; food" but not its slang sense).

Run directly to apply both to the current block lists and glossary.json files:
    python3 tools/crossword_generator/family_filter.py
"""
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent

BLOCK = {
    "kurmanji": """AVIK BERVE BERZIK BINZIKÎ BÎJÎ CINSÎ DESTPERK EROTÎK FAHÎŞE FELTE FIHÛŞ FIS FORQ GAN GANDERÎ
        INSEST KIRÛNG KUŞ KÎR LEZBIYEN LOTÎ MÊBAZ MITANDIN NÊRBAZÎ ORGAZM ORISPÎ PERÎN PIND PIV QEHBE QEWAD
        QUZ QÛN RÎTIN SEKSÎ TIRR VIRQ ZOTIK ZÎLIK
        SEKS GAYÎN GILIK ORJÎ PERANDIN XIN METRES XETENE XETNE BICINSIYET LAQÛN""".split(),
    "sorani": "زۆڵ قوز قوون کوز کۆم کێر گون گوندێن گوو گەواد قەحبە".split(),
}

EN_BAD = re.compile(
    r"\b(fuck\w*|copulat\w*|sexual\w*|sexy|sex|penis|dick|vagina|vulva|clitoris|sperm|semen|cum|testicl\w*|scrotum|"
    r"anus|arse|ass(hole)?|butt|bum|bitch|whore|prostitut\w*|prostutition|doxy|tart|bastard|cunt|cock|pussy|shit\w*|"
    r"crap|piss\w*|fart\w*|flatulen\w*|orgasm|masturbat\w*|wank\w*|genital\w*|intercourse|coitus|make love|mated?|"
    r"pimp|procurer|slut|manwhore|pubic|pubes|faggot|pansy|homosexual\w*|lesbian|incest|sodomy|porn\w*|erotic|"
    r"virgin\w*|rectal|feces|defecat\w*|erection|menstrua\w*|menorrh\w*|kahpe|libertine|lustful)\b",
    re.I,
)
KU_BAD = {
    "kurmanji": re.compile(r"\b(kîr\w*|qûn\w*|gan(an|ê)?|ganîn|qehbe\w*|fahîşe\w*|orispî|s[eê]ks\w*|cinsî|organên cinsî|avis\w*)\b", re.I),
    # word-start only, so harmless words that merely contain these letters (گووند, گوونی, گووشراو) keep their meaning
    "sorani": re.compile(r"(?<![\u0600-\u06FF])(سپێرم|کێر|قوون|گوو(?![نشڵر])|قەحبە|سێکس|جووتبوون|زۆڵ|گەواد|قوز|کوز|سەرەتان)"),
}
# Plain replacements after the crude senses are gone.
EN_FIX = {"she-ass": "female donkey", "cock, rooster": "rooster", "bitch (all senses)": "female dog"}


def _senses(text: str, sep: str):
    return [s.strip() for s in text.split(sep) if s.strip()]


def clean_entry(dialect: str, e: dict) -> dict:
    e = dict(e)
    en = e.get("en")
    if en:
        for a, b in EN_FIX.items():
            en = en.replace(a, b)
        keep = []
        for s in _senses(en, ";"):
            if not EN_BAD.search(s) and s.lower() not in (k.lower() for k in keep):
                keep.append(s)
        if keep:
            e["en"] = "; ".join(keep)
        else:
            e.pop("en", None)
    ku = e.get("ku")
    if ku:
        keep = [s for s in _senses(ku, " / ") if not KU_BAD[dialect].search(s)]
        if keep:
            e["ku"] = " / ".join(keep)
        else:
            e.pop("ku", None)
    return e


def clean_glossary(dialect: str, g: dict) -> dict:
    block = set(BLOCK[dialect])
    return {w: clean_entry(dialect, e) for w, e in g.items() if w not in block}


def update_block_lists():
    for d, words in BLOCK.items():
        p = HERE / "wordlists" / f"{d}_block.txt"
        lines = p.read_text(encoding="utf-8").splitlines()
        have = {l.strip() for l in lines}
        add = [w for w in words if w not in have]
        if add:
            p.write_text("\n".join(lines + ["# family-friendly (family_filter.py)"] + add) + "\n", encoding="utf-8")
        print(f"{d}: +{len(add)} blocked words")


def main():
    update_block_lists()
    for d in ("sorani", "kurmanji"):
        p = ROOT / "assets" / "data" / d / "glossary.json"
        g = json.loads(p.read_text(encoding="utf-8"))
        c = clean_glossary(d, g)
        changed = sum(1 for w in c if c[w] != g[w]) + (len(g) - len(c))
        p.write_text(json.dumps(c, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        print(f"{d}: glossary {len(g)} -> {len(c)} words, {changed} changed")


if __name__ == "__main__":
    main()
