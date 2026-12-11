"""Builds the Pîşe (careers) assets from onet_core.json, the Kurdish vocabulary and advice
texts, and the translation tables in tr/.

  tr/careers_*.tsv   id <TAB> Sorani title <TAB> Sorani description <TAB> Kurmanji title <TAB> Kurmanji description
  tr/titles_*.tsv    English title <TAB> Sorani <TAB> Kurmanji   (other job titles, shared by every career)

Writes assets/data/pishe/meta.json (categories, vocabulary, advice), index.json (every career
in one compact list, for search, filters and favourites) and c/<category>.json (full careers,
loaded only when the category or a career is opened).

Usage: python3 build_pishe.py
"""
import collections
import csv
import glob
import json
import os
import re

import guides
import vocab
from categories import CATEGORIES

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
OUT = os.path.join(ROOT, 'assets', 'data', 'pishe')
csv.field_size_limit(1 << 24)


def clean(s):
    s = re.sub(r'\s+', ' ', (s or '').strip())
    # one Sorani yeh/kaf everywhere
    return s.replace('ي', 'ی').replace('ك', 'ک')


def read_tsv(pattern, ncol):
    out = []
    for path in sorted(glob.glob(os.path.join(HERE, 'tr', pattern))):
        with open(path, encoding='utf-8') as f:
            for n, line in enumerate(f, 1):
                line = line.rstrip('\n')
                if not line.strip() or line.startswith('#'):
                    continue
                parts = line.split('\t')
                if len(parts) != ncol:
                    raise SystemExit(f'{os.path.basename(path)}:{n}: expected {ncol} columns, got {len(parts)}')
                out.append([clean(p) for p in parts])
    return out


careers = json.load(open(os.path.join(HERE, 'onet_core.json'), encoding='utf-8'))
tr = {r[0]: r[1:] for r in read_tsv('careers_*.tsv', 5)}
titles_tr = {}
for en, ckb, kmr in read_tsv('titles_*.tsv', 3):
    titles_tr[en.lower()] = (ckb, kmr)

unknown = set(tr) - {c['id'] for c in careers}
if unknown:
    raise SystemExit(f'translations for unknown careers: {sorted(unknown)[:10]}')


def table(d):
    keys = list(d)
    return keys, [[k, *d[k]] for k in keys]


tables = {}
for name, d in [('skills', vocab.SKILLS), ('know', vocab.KNOWLEDGE), ('acts', vocab.ACTIVITIES), ('styles', vocab.STYLES), ('interests', vocab.INTERESTS)]:
    keys, rows = table(d)
    tables[name] = (keys, rows)


def band(bls):
    if not bls:
        return 0
    g = bls['growth']
    return 1 if g < 0 else 2 if g < 3 else 3 if g < 6 else 4 if g < 10 else 5


cat_order = [c[0] for c in CATEGORIES]
by_cat = collections.defaultdict(list)
index = []
missing_tr = 0
titles_total = titles_ku = 0
for c in careers:
    k = tr.get(c['id'])
    if not k:
        missing_tr += 1
    b = band(c['bls'])
    tags = list(c['tags'])
    if b >= 4 and c['zone'] >= 3 or ('remote' in tags and b >= 3):
        tags.append('new')
    t_rows = []
    for t in c['reported']:
        ku = titles_tr.get(t.lower(), ('', ''))
        titles_total += 1
        titles_ku += bool(ku[0] and ku[1])
        t_rows.append([t, ku[0], ku[1]])
    rep = {t.lower() for t in c['reported']}
    alts = [a for a in c['alt'] if a.lower() not in rep]
    titles_total += len(alts)
    rec = {
        'id': c['id'],
        'en': c['en'],
        'ckb': k[0] if k else '',
        'kmr': k[2] if k else '',
        'dckb': k[1] if k else '',
        'dkmr': k[3] if k else '',
        'den': c['desc'],
        'z': c['zone'],
        'e': c['edu'],
        'g': c['bls']['growth'] if c['bls'] else None,
        'o': c['bls']['openings'] if c['bls'] else None,
        'b': b,
        'sk': [tables['skills'][0].index(x) for x in c['skills']],
        'kn': [tables['know'][0].index(x) for x in c['know']],
        'ac': [tables['acts'][0].index(x) for x in c['acts']],
        'st': [tables['styles'][0].index(x) for x in c['styles']],
        'in': [tables['interests'][0].index(x) for x in c['interests']],
        'tech': c['tech'],
        'tasks': c['tasks'],
        'tags': tags,
        't': t_rows,
        'a': alts,
    }
    by_cat[c['cat']].append(rec)
    index.append([c['id'], c['cat'], c['en'], rec['ckb'], rec['kmr'], b, tags, len(t_rows) + len(alts)])

os.makedirs(os.path.join(OUT, 'c'), exist_ok=True)
for old in glob.glob(os.path.join(OUT, 'c', '*.json')):
    os.remove(old)


def dump(obj, path):
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(obj, f, ensure_ascii=False, separators=(',', ':'))


# careers inside a category: best future first, then by name
for cat, recs in by_cat.items():
    recs.sort(key=lambda r: (-r['b'], r['en']))
    dump(recs, os.path.join(OUT, 'c', cat + '.json'))
index.sort(key=lambda r: (cat_order.index(r[1]), -r[5], r[2]))
dump(index, os.path.join(OUT, 'index.json'))

meta = {
    'cats': [
        {'id': cid, 'en': en, 'ckb': ckb, 'kmr': kmr, 'icon': icon, 'color': color,
         'n': len(by_cat[cid]), 't': sum(1 + len(r['t']) + len(r['a']) for r in by_cat[cid])}
        for cid, _, en, ckb, kmr, icon, color in CATEGORIES
    ],
    'vocab': {name: rows for name, (_, rows) in tables.items()},
    'edu': {str(k): list(v) for k, v in vocab.EDUCATION.items()},
    'zones': {str(k): list(v) for k, v in vocab.ZONES.items()},
    'guide': {
        'zone': {str(z): {'learn': list(v[0]), 'pro': list(v[1])} for z, v in guides.ZONE_GUIDE.items()},
        'cat': {c: {'learn': list(v[0]), 'find': list(v[1])} for c, v in guides.CAT_GUIDE.items()},
        'findCommon': list(guides.FIND_COMMON),
        'findRemote': list(guides.FIND_REMOTE),
        'english': list(guides.ENGLISH_TIP),
    },
}
dump(meta, os.path.join(OUT, 'meta.json'))

size = sum(os.path.getsize(p) for p in glob.glob(os.path.join(OUT, '**', '*.json'), recursive=True))
print(f'{len(careers)} careers ({len(careers) - missing_tr} translated), {titles_total} other titles '
      f'({titles_ku} with Kurdish names), {len(by_cat)} categories, {size / 1e6:.1f} MB')
