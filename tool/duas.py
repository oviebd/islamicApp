"""Writes lib/data/dua_list.dart and test/fixtures/duas.json from the content
document docs/content/duas.json, so nobody types Arabic by hand.

Run it from the root of the project: python3 tool/duas.py
"""

import json
import shutil
import subprocess

SRC = 'docs/content/duas.json'
OUT = 'lib/data/dua_list.dart'
FIELDS = ['id', 'name', 'when', 'arabic', 'meaning', 'source', 'grades', 'note']


def text(s):
    s = s.replace('\\', '\\\\').replace("'", '’').replace('$', '\\$')
    return f"'{s}'"


def dua(d):
    named = {k: d.get(k) or '' for k in FIELDS}
    return 'DailyDua(' + ', '.join(
        f'{k}: {text(v)}' for k, v in named.items() if v
    ) + ',)'


with open(SRC, encoding='utf-8') as f:
    data = json.load(f)

lines = [
    '// Written by tool/duas.py from docs/content/duas.json. Do not edit it by hand:',
    '// a test compares every letter with test/fixtures/duas.json.',
    '',
    "import 'duas.dart';",
    '',
    'const duaGroups = [',
]
for g in data['groups']:
    slug = g['name'].lower().replace(' ', '-')
    lines.append(f"DuaGroup({text(slug)}, {text(g['name'])}, [")
    lines += [dua(d) + ',' for d in g['duas']]
    lines.append(']),')
lines += ['];', '', '/// The words said in prayer.', 'const prayerWords = [']
lines += [dua(d) + ',' for d in data['prayer']]
lines.append('];')

with open(OUT, 'w', encoding='utf-8') as f:
    f.write('\n'.join(lines) + '\n')
shutil.copy(SRC, 'test/fixtures/duas.json')
subprocess.run(['dart', 'format', OUT], check=True)
