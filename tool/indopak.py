"""Puts the Indo-Pak text of the Quran into the app's Quran texts, as read in
South Asia. Nobody types Arabic: the words are cut out of the text file of
DigitalKhatt (MIT), made for the DigitalKhatt IndoPak font.

  curl -O https://raw.githubusercontent.com/DigitalKhatt/digitalkhatt.org/HEAD/ClientApp/src/app/services/quran_text_indopak_15.ts
  curl -o uthmani.json https://api.quran.com/api/v4/quran/verses/uthmani
  python3 tool/indopak.py quran_text_indopak_15.ts uthmani.json

Which words a text holds is found on the Uthmani text, word by word. It was run
once, on 1 January 2027; run it again only on the texts from before that.
"""

import ast
import json
import re
import sys

source, uthmani = sys.argv[1], sys.argv[2]
raw = open(source, encoding='utf-8').read()
suras = ast.literal_eval(raw[raw.index('['):raw.rindex(']') + 1].replace('\n  ]', ']'))
full = {v['verse_key']: v['text_uthmani']
        for v in json.load(open(uthmani, encoding='utf-8'))['verses']}

# The file is pages of lines. Put the lines of each sura together.
pages, suras = suras, []
for line in (l for page in pages for l in page):
    if line.startswith('سُورَةُ '):
        suras.append([line])
    else:
        suras[-1].append(line)
assert len(suras) == 114

LETTER = re.compile('[\u0621-\u064a\u066e-\u06d3]')
END = re.compile('\u06dd([\u0660-\u0669]+)')
# A small number where another way of counting ends an ayah.
OTHER = re.compile('\u202e?([\u0660-\u0669]+)\u08e2')
RUKU = '\u08d6'


def words(text):
    out = []
    joined = ''
    for w in text.split():
        if not LETTER.search(w):
            # A stop mark standing alone stays with the word before it.
            if out:
                out[-1] += w
            continue
        # "And" is sometimes set apart from its word.
        if w == 'وَ':
            joined = w
            continue
        out.append(joined + w)
        joined = ''
    return out


def ayat(number):
    lines = [l for l in suras[number - 1][1:] if not (l.startswith('بِسْمِ') and l.endswith('\u06dd'))]
    text = ' '.join(lines).replace(RUKU, '').replace('\u200f', '')
    if number == 1:
        # Al-Fatiha's sixth ayah ends at the small number, as printed here.
        text = OTHER.sub(lambda m: '\u06dd' + m[1], text)
    else:
        text = OTHER.sub('', text)
    parts = END.split(text)
    out = []
    for i in range(0, len(parts) - 1, 2):
        body = parts[i]
        # Marks written after a number belong to the ayah before it.
        after = re.match(r'^[^\s\u0621-\u064a]*', parts[i + 2]) if i + 2 < len(parts) else None
        if after:
            body += after[0]
            parts[i + 2] = parts[i + 2][after.end():]
        assert int(parts[i + 1]) == i // 2 + 1, (number, parts[i + 1])
        out.append(words(body))
    return out


def skel(w):
    return re.sub('[^\u0628\u062a-\u063a\u0641-\u0646]', '', w)


def cut(arabic, sura, first, last):
    """The Indo-Pak words for [arabic], and how many in each ayah."""
    indo = ayat(sura)
    have = [skel(w) for w in arabic.split()]
    uth = []  # (ayah, place in it, letters)
    for a in range(first, last + 1):
        # Al-Fatiha's basmala is not counted in this text, and is added above.
        if sura == 1 and a == 1:
            continue
        ws = words(full[f'{sura}:{a}'])
        if sura == 1 and a == 7:
            uth += [(6, i, skel(w)) for i, w in enumerate(ws[:4])]
            uth += [(7, i, skel(w)) for i, w in enumerate(ws[4:])]
        else:
            n = a - 1 if sura == 1 else a
            uth += [(n, i, skel(w)) for i, w in enumerate(ws)]
    if sura == 1:
        have = have[4:]
    letters = [u[2] for u in uth]
    at = next(i for i in range(len(uth)) if letters[i:i + len(have)] == have)
    picked = uth[at:at + len(have)]
    out, counts = [], []
    for n in dict.fromkeys(p[0] for p in picked):
        places = [p[1] for p in picked if p[0] == n]
        total = sum(1 for u in uth if u[0] == n)
        assert len(indo[n - 1]) == total, (sura, n, indo[n - 1], total)
        got = indo[n - 1][places[0]:places[-1] + 1]
        out += got
        counts.append(len(got))
    if sura == 1:
        basmala = suras[0][1].replace('\u06dd', '').split()
        out, counts = basmala + out, [len(basmala)] + counts
    return ' '.join(out), counts


path = 'docs/content/duas.json'
doc = open(path, encoding='utf-8').read()
data = json.loads(doc)
new = {}
for d in [d for g in data['groups'] for d in g['duas']] + data['prayer']:
    m = re.match(r'Quran (\d+):(\d+)(?:-(\d+))?', d['source'])
    if not m:
        continue
    sura, first, last = int(m[1]), int(m[2]), int(m[3] or m[2])
    text, counts = cut(d['arabic'], sura, first, last)
    new[d['arabic']] = text
    print(d['id'], counts, text, sep='  ')

for p in (path, 'docs/content/duas.md', 'docs/content/prayers.md',
          'lib/data/zikr.dart', 'test/fixtures/zikr.json'):
    s = open(p, encoding='utf-8').read()
    n = 0
    for old, now in sorted(new.items(), key=lambda x: -len(x[0])):
        n += s.count(old)
        s = s.replace(old, now)
    open(p, 'w', encoding='utf-8').write(s)
    print(p, n)
