"""Builds assets/data/cities.txt from GeoNames (CC BY 4.0), places with 5000 people or more.

pip download geonamescache==3.0.2 --no-deps, unzip it, then:
python3 tool/cities.py <folder>/geonamescache/data
"""
import json, re, sys
from fontTools.ttLib import TTFont
from unidecode import unidecode

HAS = set(TTFont('assets/fonts/Figtree-400.ttf').getBestCmap())

src = sys.argv[1]
load = lambda n: json.load(open(f'{src}/{n}.json', encoding='utf8'))
cities, countries, states = load('cities5000'), load('countries'), load('us_states')

COUNTRY = {'TR': 'Türkiye', 'PS': 'Palestine', 'CD': 'DR Congo', 'CG': 'Congo', 'MM': 'Myanmar', 'TL': 'Timor-Leste', 'CI': 'Côte d’Ivoire'}
NAME = {'Mecca': 'Makkah', 'Medina': 'Madinah'}
# The six of the first list keep their ids and the coordinates that the tests use.
FIRST = {
    ('London', 'GB'): ('london', 51.5074, -0.1278), ('New York City', 'US'): ('new-york', 40.7128, -74.006),
    ('Istanbul', 'TR'): ('istanbul', 41.0082, 28.9784), ('Dhaka', 'BD'): ('dhaka', 23.8103, 90.4125),
    ('Kuala Lumpur', 'MY'): ('kuala-lumpur', 3.139, 101.6869), ('Cape Town', 'ZA'): ('cape-town', -33.9249, 18.4241),
}
clean = lambda s: re.sub(r'[|,\n]', ' ', s).strip()
zones, ccs, lines, seen = [], [], [], set()
for c in sorted(cities.values(), key=lambda c: -c['population']):
    cc, name = c['countrycode'], clean(c['name'])
    if not c['timezone'] or cc not in countries: continue
    first = FIRST.get((name, cc)) if (name, cc) not in seen and c['population'] > 400000 else None
    seen.add((name, cc))
    if first and name == 'New York City': name = 'New York'
    old, name = name, NAME.get(name, name) if cc == 'SA' else name
    # A letter that the app's font lacks would show as another font.
    if any(ord(x) not in HAS for x in name): old, name = name.lower(), unidecode(name)
    region = states[c['admin1code']]['name'] if cc == 'US' and c['admin1code'] in states else ''
    if first: region = ''
    # Jerusalem's country is disputed. The app names the city and leaves it there.
    if name in ('Jerusalem', 'East Jerusalem', 'West Jerusalem'): cc, region = '', 'Al-Quds'
    low, keys = name.lower(), []
    for a in [unidecode(name), old] + (c['alternatenames'] if c['population'] >= 200000 else []):
        a = clean(a).lower()
        if a and a != low and a not in keys and len(a) < 30 and not re.search(r'[\u3040-\uffff]', a): keys.append(a)
    latin = [a for a in keys if a.isascii() or ord(max(a)) < 0x250][:24]
    other = [a for a in keys if re.search(r'[\u0600-\u06ff\u0980-\u09ff]', a)][:8]
    keys = latin + other
    zone = c['timezone']
    if zone not in zones: zones.append(zone)
    if cc not in ccs: ccs.append(cc)
    i, lat, lon = first or (c['geonameid'], round(c['latitude'], 4), round(c['longitude'], 4))
    lines.append(f"{i}|{name}|{region}|{ccs.index(cc)}|{lat}|{lon}|{zones.index(zone)}|{','.join(keys)}")
names = [COUNTRY.get(c, countries[c]['name']) if c else '' for c in ccs]
out = 'assets/data/cities.txt'
open(out, 'w', encoding='utf8').write('\n'.join(['|'.join(zones), '|'.join(names), *lines]) + '\n')
print(len(lines), 'places', len(zones), 'zones', len(names), 'countries')
