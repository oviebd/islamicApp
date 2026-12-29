"""Puts the headline, the sky and the frame around the screens of capture.dart,
and writes the store pictures to docs/store. Needs Chrome on a Mac, and Pillow.

    flutter test tool/store/capture.dart && python3 tool/store/build.py
    python3 tool/store/build.py iphone 2 7      # only these
"""
import html
import json
import random
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from pathlib import Path

from PIL import Image

root = Path(__file__).resolve().parents[2]
shots, out = root / 'build/store', root / 'docs/store'
chrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
icon = root / 'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png'
reminders = json.loads((shots / 'reminders.json').read_text())

# File name, headline, line below, sky, time on the clock.
pictures = [
    ('daily-amols', 'Your daily amols,<br>on time', 'Small good deeds, with gentle reminders', 'day', '3:05'),
    ('special-days', 'Reminded of<br>special days', 'Friday, Ramadan, Arafah, Ashura and more', 'dusk', '8:30'),
    ('prayer-now', 'Know the<br>prayer now', 'How long it lasts, and what comes next', 'day', '3:05'),
    ('plan', 'A plan for<br>special days', 'What to do, and when to do it', 'day', '3:05'),
    ('dhikr', 'The moon fills<br>as you count', 'Dhikr for morning, evening and sleep', 'night', '8:30'),
    ('dua', 'Duas you can<br>understand', 'Arabic, meaning and source together', 'day', '3:05'),
    ('prayer-steps', 'Prayer,<br>step by step', 'What to do and what to say', 'day', '3:05'),
    ('small-deeds', 'Small deeds,<br>with sources', 'Choose from the list, or write your own', 'day', '3:05'),
]

# Canvas, screen size in points, how wide the screen is drawn, where it starts,
# bezel, corners, the letters, and whether a headline stands on one line.
devices = {
    'iphone': dict(folder='iphone-1320x2868', w=1320, h=2868, sw=440, sh=956, draw=1040, top=640,
                   bezel=22, corner=150, title=138, sub=50, head=100, lines=2),
    'ipad': dict(folder='ipad-2752x2064', w=2752, h=2064, sw=1194, sh=834, draw=2140, top=505,
                 bezel=40, corner=58, title=164, sub=66, head=78, lines=1),
}

# Which reminders lie on a picture: the list, which one, then left, top and width
# in pixels of the picture.
notes = {
    ('iphone', 1): [('daily', 0, 60, 796, 1200), ('daily', 2, 60, 1042, 1200), ('daily', 3, 60, 1288, 1200)],
    ('iphone', 2): [('special', 0, 60, 2116, 1200), ('special', 1, 60, 2334, 1200), ('special', 2, 60, 2604, 1200)],
    ('ipad', 1): [('daily', i, 80, 700 + 250 * i, 1180) for i in range(4)],
    ('ipad', 2): [('special', 3, 60, 890, 1040), ('special', 0, 60, 1240, 1040),
                  ('special', 1, 1800, 890, 910), ('special', 2, 1800, 1240, 910)],
}

skies = {
    'day': ('linear-gradient(#a9cdf3, #cfe3f8 45%, #f1f6fc)', '#17204a', '#2f3b68'),
    'dusk': ('linear-gradient(#141b45, #3a3472 32%, #8a5488 58%, #e08f6d 82%, #f6c77f)', '#fff', '#f0e8f4'),
    'night': ('radial-gradient(120% 70% at 60% 20%, #2b3777, #141b40 60%, #0b1026)', '#fff', '#d5d9ec'),
}


def arch(w, h):
    """The arch of the app, as in lib/core/widgets/arch.dart."""
    s = h * .22
    return (f'M0 {h} V{s} C0 {s * .56} {w * .3} {s * .42} {w / 2} 0 '
            f'C{w * .7} {s * .42} {w} {s * .56} {w} {s} V{h} Z')


def sky(kind, w, h):
    if kind == 'day':
        star = 'M60 8 L75 24 H96 V45 L112 60 L96 75 V96 H75 L60 112 L45 96 H24 V75 L8 60 L24 45 V24 H45 Z'
        return (f'<svg class="sky" width="{w}" height="{h}"><defs>'
                '<pattern id="p" width="120" height="120" patternUnits="userSpaceOnUse" patternTransform="scale(1.7)">'
                f'<path d="{star}" fill="none" stroke="#fff" stroke-width="1.6"/></pattern>'
                '<linearGradient id="g" x2="0" y2="1"><stop stop-color="#fff" stop-opacity=".4"/>'
                '<stop offset=".5" stop-color="#fff" stop-opacity="0"/></linearGradient>'
                '<mask id="m"><rect width="100%" height="100%" fill="url(#g)"/></mask></defs>'
                '<rect width="100%" height="100%" fill="url(#p)" mask="url(#m)"/></svg>')
    r = random.Random(7)
    dots = ''.join(
        f'<circle cx="{r.uniform(0, w):.0f}" cy="{r.uniform(0, h * (.35 if kind == "dusk" else .95)):.0f}" '
        f'r="{r.uniform(1.4, 4.4):.1f}" fill="#f3f0e6" opacity="{r.uniform(.35, .95):.2f}"/>' for _ in range(90))
    return f'<svg class="sky" width="{w}" height="{h}">{dots}</svg>'


def status(d, clock, dark):
    k = d['draw'] / d['sw']
    ink = '#fff' if dark else '#17204a'
    battery = (f'<svg width="{27 * k:.0f}" height="{13 * k:.0f}" viewBox="0 0 27 13"><rect x=".5" y=".5" width="23" '
               f'height="12" rx="3.8" fill="none" stroke="{ink}" opacity=".45"/><rect x="2" y="2" width="20" height="9" '
               f'rx="2.4" fill="{ink}"/><path d="M25 4.5v4c.9-.3 1.5-1.1 1.5-2s-.6-1.7-1.5-2" fill="{ink}" opacity=".5"/></svg>')
    wifi = (f'<svg width="{17 * k:.0f}" height="{13 * k:.0f}" viewBox="0 0 17 13" fill="none" stroke="{ink}" '
            'stroke-width="2" stroke-linecap="round"><path d="M1.6 4.6a10 10 0 0 1 13.8 0M4.2 7.5a6.2 6.2 0 0 1 8.6 0"/>'
            f'<circle cx="8.5" cy="10.6" r="1.1" fill="{ink}" stroke="none"/></svg>')
    bars = (f'<svg width="{18 * k:.0f}" height="{12 * k:.0f}" viewBox="0 0 18 12" fill="{ink}"><rect y="8" width="3" '
            'height="4" rx="1"/><rect x="5" y="5.5" width="3" height="6.5" rx="1"/><rect x="10" y="3" width="3" '
            'height="9" rx="1"/><rect x="15" width="3" height="12" rx="1"/></svg>')
    if d['sw'] < 600:
        return (f'<div class="island"></div><div class="bar" style="color:{ink};height:{62 * k}px;padding:{6 * k}px '
                f'{32 * k}px 0 {52 * k}px;font-size:{17 * k}px"><b>{clock}</b><span>{bars}{wifi}{battery}</span></div>')
    return (f'<div class="bar" style="color:{ink};height:{26 * k}px;padding:0 {14 * k}px 0 {18 * k}px;'
            f'font-size:{12 * k}px"><b>{clock} PM</b><span>{wifi}{battery}</span></div>')


def note(kind, i, x, y, width):
    """One reminder, in the app's own words, with the time or the day it comes."""
    r = reminders[kind][i]
    at = datetime.fromisoformat(r['at'])
    when = f'{at:%-I:%M %p}' if kind == 'daily' else f'{at:%-d %B}'
    return (f'<div class="note" style="left:{x}px;top:{y}px;width:{width}px"><img src="{icon.as_uri()}"><div><p>'
            f'<b>{html.escape(r["title"])}</b><i>{when}</i></p><span>{html.escape(r["body"])}</span></div></div>')


def page(device, n):
    d = devices[device]
    name, title, sub, look, clock = pictures[n - 1]
    if d['lines'] == 1:
        title = title.replace('<br>', ' ')
    back, ink, soft = skies[look]
    w, h, k = d['w'], d['h'], d['draw'] / d['sw']
    tall, dark = d['sh'] * k, look != 'day'
    shot = (shots / device / f'{n}.png').as_uri()
    left = (w - d['draw']) / 2
    aw, at = d['draw'] + 2 * d['bezel'] + w * .1, d['head'] + d['title'] * 1.06 * d['lines'] + d['sub'] * 2.3
    line = 'rgba(233,200,119,.75)' if dark else 'rgba(226,170,50,.95)'
    fill = 'rgba(255,255,255,.07)' if dark else 'rgba(255,255,255,.5)'
    return f'''<!doctype html><meta charset="utf-8"><style>
*{{margin:0;box-sizing:border-box}}
body{{width:{w}px;height:{h}px;overflow:hidden;position:relative;background:{back};
  font-family:-apple-system,BlinkMacSystemFont,sans-serif;-webkit-font-smoothing:antialiased}}
.sky{{position:absolute;inset:0}}
header{{position:absolute;top:{d['head']}px;width:100%;text-align:center;color:{ink}}}
h1{{font-size:{d['title']}px;line-height:1.06;font-weight:800;letter-spacing:-.018em;word-spacing:.05em}}
header p{{font-size:{d['sub']}px;line-height:1.3;margin-top:{d['sub'] * .5}px;color:{soft};font-weight:500}}
.arch{{position:absolute;left:{(w - aw) / 2}px;top:{at}px;overflow:visible}}
.device{{position:absolute;left:{left - d['bezel']}px;top:{d['top'] - d['bezel']}px;width:{d['draw'] + 2 * d['bezel']}px;
  height:{tall + 2 * d['bezel']}px;border-radius:{d['corner'] + d['bezel']}px;background:#0b0d16;
  box-shadow:0 0 0 3px #59617f,0 50px 110px rgba(8,14,44,{.6 if dark else .34})}}
.screen{{position:absolute;inset:{d['bezel']}px;border-radius:{d['corner']}px;overflow:hidden;background:url({shot}) 0 0/100% auto}}
.bar{{position:absolute;inset:0 0 auto;display:flex;justify-content:space-between;align-items:center}}
.bar b{{font-weight:600}} .bar span{{display:flex;gap:{6 * k}px;align-items:center}}
.island{{position:absolute;left:50%;top:{14 * k}px;width:{124 * k}px;height:{36 * k}px;margin-left:{-62 * k}px;border-radius:99px;background:#000}}
.note{{position:absolute;display:flex;gap:32px;align-items:center;padding:30px 40px 30px 30px;border-radius:58px;
  color:#17204a;background:#fff;box-shadow:0 24px 70px rgba(5,8,30,.42)}}
.note img{{width:134px;height:134px;border-radius:32px}} .note div{{flex:1}}
.note p{{display:flex;justify-content:space-between;align-items:baseline;gap:20px;font-size:50px;letter-spacing:-.02em;line-height:1.2}}
.note i{{font-style:normal;font-size:36px;color:#5b6689;letter-spacing:0;white-space:nowrap}}
.note span{{display:block;font-size:42px;color:#2f3b68;line-height:1.25;margin-top:6px}}
</style>{sky(look, w, h)}
<svg class="arch" width="{aw}" height="{h}"><path d="{arch(aw, h)}" fill="{fill}" stroke="{line}" stroke-width="5"/></svg>
<header><h1>{title}</h1><p>{sub}</p></header>
<div class="device"><div class="screen">{status(d, clock, dark)}</div></div>
{''.join(note(*x) for x in notes.get((device, n), []))}'''


def draw(job):
    device, n = job
    d, tmp = devices[device], shots / 'html'
    tmp.mkdir(parents=True, exist_ok=True)
    src, raw = tmp / f'{device}-{n}.html', tmp / f'{device}-{n}.png'
    src.write_text(page(device, n))
    raw.unlink(missing_ok=True)
    command = [chrome, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files',
               '--force-device-scale-factor=1', f'--user-data-dir={tmp / f"chrome-{device}-{n}"}',
               f'--window-size={d["w"]},{d["h"]}', f'--screenshot={raw}', src.as_uri()]
    # Chrome sometimes falls over when several start at once.
    if subprocess.run(command, capture_output=True, timeout=60).returncode or not raw.exists():
        subprocess.run(command, check=True, capture_output=True, timeout=60)
    im = Image.open(raw).convert('RGB')  # The store refuses transparency.
    assert im.size == (d['w'], d['h']), im.size
    to = out / d['folder'] / f'{n:02}-{pictures[n - 1][0]}.png'
    to.parent.mkdir(parents=True, exist_ok=True)
    im.save(to, optimize=True)
    return to


if __name__ == '__main__':
    jobs = [(device, n) for device in devices for n in range(1, len(pictures) + 1)
            if (not {*sys.argv} & {*devices} or device in sys.argv)
            and (not any(a.isdigit() for a in sys.argv) or str(n) in sys.argv)]
    with ThreadPoolExecutor(4) as pool:
        for f in pool.map(draw, jobs):
            print(f.relative_to(root))
