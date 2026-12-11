"""Extracts the English career data the Pîşe section is built from.

Sources (both free to reuse):
  * O*NET 30.x Database, U.S. Department of Labor, Employment and Training
    Administration (USDOL/ETA), CC BY 4.0. https://www.onetcenter.org/database.html
  * U.S. Bureau of Labor Statistics, Employment Projections 2024-34 (public domain).

Usage: python3 extract_onet.py RAW_DIR   (RAW_DIR holds the O*NET .txt files and emp_projections.csv)
Writes tools/pishe/onet_core.json: one record per career, English only. Kurdish text is
added later by build_pishe.py from the translation tables in tools/pishe/tr/.
"""
import collections
import csv
import json
import os
import re
import sys

from categories import category_for

RAW = sys.argv[1]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'onet_core.json')


def rows(name):
    with open(os.path.join(RAW, name + '.txt'), encoding='utf-8', errors='replace') as f:
        return list(csv.DictReader(f, delimiter='\t'))


occ = rows('Occupation Data')
zone = {r['O*NET-SOC Code']: int(r['Job Zone']) for r in rows('Job Zones')}

tasks = collections.defaultdict(list)
for r in rows('Task Statements'):
    tasks[r['O*NET-SOC Code']].append((0 if r['Task Type'] == 'Core' else 1, r['Task']))


def ranked(name, scale, keep, idkey='Element Name'):
    out = collections.defaultdict(list)
    for r in rows(name):
        if r['Scale ID'] != scale or r.get('Recommend Suppress') == 'Y':
            continue
        out[r['O*NET-SOC Code']].append((float(r['Data Value']), r[idkey]))
    return {k: [n for _, n in sorted(v, reverse=True)[:keep]] for k, v in out.items()}


skills = ranked('Skills', 'IM', 6)
know = ranked('Knowledge', 'IM', 5)
styles = ranked('Work Styles', 'DR', 4)
interests = ranked('Interests', 'OI', 2)
acts = ranked('Work Activities', 'IM', 5)


def values(name, scale, ids):
    out = collections.defaultdict(dict)
    for r in rows(name):
        if r['Scale ID'] == scale and r['Element ID'] in ids:
            out[r['O*NET-SOC Code']][r['Element ID']] = float(r['Data Value'])
    return out


# for the "can often be done online" and "outdoors" tags
CTX = {'4.C.2.a.1.c': 'outdoor', '4.C.2.a.3': 'proximity', '4.C.2.d.1.a': 'sitting'}
ctx = values('Work Context', 'CX', set(CTX))
GWA = {'4.A.3.b.1': 'computers', '4.A.3.a.2': 'handling', '4.A.4.c.3': 'caring', '4.A.3.a.3': 'vehicles'}
gwa = values('Work Activities', 'IM', set(GWA))


# work that is mostly done online, but the context rule above misses (or wrongly catches)
REMOTE_ADD = {'27-3091.00', '27-3043.00', '27-3042.00', '27-3031.00', '13-1161.00', '13-1161.01', '15-1255.00',
              '15-1254.00', '15-1255.01', '27-1024.00', '43-4051.00', '15-1211.01', '15-1299.08', '27-3023.00',
              '13-2011.00', '15-1241.00', '15-1244.00', '15-1232.00', '15-2051.00', '15-2051.01', '15-2051.02'}
REMOTE_DROP = {'33-3021.06', '33-9021.00', '43-2021.00', '43-5031.00', '13-2081.00', '29-1141.02', '13-1041.06'}


def tags(code, cat):
    c, g = ctx.get(code, {}), gwa.get(code, {})
    out = []
    remote = (g.get('4.A.3.b.1', 0) >= 4.0 and g.get('4.A.3.a.2', 5) < 2.3 and g.get('4.A.4.c.3', 5) < 3.0
              and c.get('4.C.2.a.3', 5) < 3.2 and c.get('4.C.2.d.1.a', 0) >= 3.8)
    if (remote or code in REMOTE_ADD) and code not in REMOTE_DROP:
        out.append('remote')
    if c.get('4.C.2.a.1.c', 0) >= 3.5:
        out.append('outdoor')
    return out

# most common required education level (1..12), and certification importance
edu_dist = collections.defaultdict(dict)
for r in rows('Education, Training, and Experience'):
    if r['Element ID'] == '2.D.1' and r['Scale ID'] == 'RL':
        edu_dist[r['O*NET-SOC Code']][int(r['Category'])] = float(r['Data Value'])
edu = {k: max(v, key=v.get) for k, v in edu_dist.items() if v}

tech = collections.defaultdict(list)
for r in rows('Technology Skills'):
    if r['Hot Technology'] == 'Y' or r['In Demand'] == 'Y':
        score = (r['In Demand'] == 'Y') * 2 + (r['Hot Technology'] == 'Y')
        tech[r['O*NET-SOC Code']].append((score, r['Example']))

alt = collections.defaultdict(list)
for r in rows('Alternate Titles'):
    alt[r['O*NET-SOC Code']].append(r['Alternate Title'].strip())
rep = collections.defaultdict(list)
for r in rows('Sample of Reported Titles'):
    rep[r['O*NET-SOC Code']].append(r['Reported Job Title'].strip())

bls = {}
with open(os.path.join(RAW, 'emp_projections.csv'), encoding='utf-8') as f:
    for r in csv.DictReader(f):
        code = r['2024 National Employment Matrix code'].strip()
        if r['Occupation type'].strip() != 'Line item':
            continue
        try:
            bls[code] = {
                'growth': float(r['Employment change, percent, 2024–34']),
                'openings': int(float(r['Occupational openings, 2024–34 annual average'].replace(',', '') or 0)),
                'self': float(r['Percent self employed, 2024'] or 0),
            }
        except ValueError:
            pass


def growth_for(code):
    soc = code[:7]
    if soc in bls:
        return bls[soc]
    # broad BLS codes end in 0: 15-1250 covers 15-1251..15-1259
    for k in (soc[:6] + '0', soc[:5] + '00'):
        if k in bls:
            return bls[k]
    return None


# family-friendly rule of the app: no gambling or alcohol work, and no job titles about them
EXCLUDE = {'39-4012.00', '11-9071.00', '33-9031.00', '35-3011.00', '39-1013.00', '39-3011.00', '39-3012.00', '41-2012.00', '43-3041.00'}
BAD_TITLE = re.compile(r'gambl|casino|gaming|bartend|barmaid|barman|bar back|barback|brewer|brewmaster|wine|winery|vintner|sommelier|liquor|distill|tobacco|cigar|bookmaker|bookie|lotter|betting|nightclub|cocktail|beer|tavern|pub manager|saloon|tattoo|lingerie|escort|dancer, exotic|exotic|stripper|erotic|adult entertain|bouncer|weapon|ammunition|firearm|gunsmith|sniper', re.I)

out = []
for r in occ:
    code, title = r['O*NET-SOC Code'], r['Title'].strip()
    if code.startswith('55-') or 'All Other' in title or code in EXCLUDE:
        continue  # military, and catch-all groups with no real description
    cat = category_for(code)
    t = [x for _, x in sorted(tasks.get(code, []), key=lambda p: p[0])][:6]
    seen = {title.lower()}
    alts = []
    for a in rep.get(code, []) + alt.get(code, []):
        a = re.sub(r'\s+', ' ', a)
        if a.lower() not in seen and len(a) <= 80 and not BAD_TITLE.search(a):
            seen.add(a.lower())
            alts.append(a)
    out.append({
        'id': code.replace('-', '').replace('.', ''),
        'code': code,
        'cat': cat,
        'en': title,
        'desc': r['Description'].strip(),
        'zone': zone.get(code, 0),
        'edu': edu.get(code, 0),
        'tasks': t,
        'acts': acts.get(code, []),
        'tags': tags(code, cat),
        'skills': skills.get(code, []),
        'know': know.get(code, []),
        'styles': styles.get(code, []),
        'interests': interests.get(code, []),
        'tech': [n for _, n in sorted(tech.get(code, []), key=lambda p: -p[0])][:8],
        'reported': [a for a in rep.get(code, []) if a.lower() != title.lower() and not BAD_TITLE.search(a)],
        'alt': alts,
        'bls': growth_for(code),
    })

with open(OUT, 'w', encoding='utf-8') as f:
    json.dump(out, f, ensure_ascii=False, indent=0)
print(len(out), 'careers;', sum(len(o['alt']) for o in out), 'other titles;', sum(1 for o in out if o['bls']), 'with growth data')
print(collections.Counter(t for o in out for t in o['tags']))
