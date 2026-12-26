"""Prints the id of a Pro iPhone on the newest iOS that this Mac has."""
import json, subprocess
raw = subprocess.check_output(['xcrun', 'simctl', 'list', 'devices', 'available', '-j'])
found = []
for runtime, phones in json.loads(raw)['devices'].items():
    if 'iOS-' not in runtime:
        continue
    version = [int(n) for n in runtime.split('iOS-')[1].split('-')]
    found += [(version, p) for p in phones if p['name'].startswith('iPhone')]
newest = max(v for v, _ in found)
top = [p for v, p in found if v == newest]
pro = [p for p in top if 'Pro' in p['name'] and 'Max' not in p['name']] or top
print(pro[0]['udid'])
