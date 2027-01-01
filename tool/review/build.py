"""Makes docs/content/prayer-review.pdf, the document a scholar signs.

Everything the app says comes from build/review/data.json (see export.dart).
The Bangla beside it is only there so that it can be read, and is in bangla.json.
"""
import hashlib
import html
import json
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from questions import PARTS, QUESTIONS  # noqa: E402
from texts import texts  # noqa: E402

DATE = '১ জানুয়ারি ২০২৭'
root = pathlib.Path(__file__).resolve().parents[2]
out = root / 'build/review'
raw = (out / 'data.json').read_bytes()
d = json.loads(raw)
bn = json.loads((root / 'tool/review/bangla.json').read_text())
missing = [x for x in texts(d) if x not in bn]
if missing:
    sys.exit('No Bangla for:\n' + '\n'.join(missing))
# The figures count too, so that a signature stands for what was seen.
mark = hashlib.sha1(raw + b''.join(p.read_bytes() for p in sorted(out.glob('p*.png')))).hexdigest()[:8]

e = html.escape
B = lambda s: e(bn[s])  # noqa: E731
num = lambda n: str(n).translate(str.maketrans('0123456789', '০১২৩৪৫৬৭৮৯'))  # noqa: E731
steps, guides = d['steps'], d['guides']

# A code for every step: S for the shared ones, then the prayer it is first in.
code = {i: f'S{i + 1}' for i in range(d['shared'])}
own = {}
for n, g in enumerate(guides, 1):
    g['code'] = f'P{n}'
    k = 0
    for i, _ in g['steps']:
        if i not in code:
            k += 1
            code[i] = f'P{n}.{k}'
            own.setdefault(g['id'], []).append(i)
assert len(code) == len(steps)
dua = {x['id']: f'D{i}' for i, x in enumerate(d['duas'], 1)}

# Which question belongs to which step or page.
of_step, of_guide, by_id = {}, {}, {g['id']: g for g in guides}
places = []
for q, (*_, at) in enumerate(QUESTIONS, 1):
    row = []
    for place in at:
        gid, _, name = place.partition(':')
        g = by_id[gid]
        if name:
            i = next(i for i, _ in g['steps'] if steps[i]['name'] == name)
            of_step.setdefault(i, []).append(q)
            row.append(code[i])
        else:
            of_guide.setdefault(gid, []).append(q)
            row.append(g['code'])
    places.append(row)

chip = lambda s, c='': f'<span class="chip {c}">{s}</span>'  # noqa: E731
qs = lambda l: ' '.join(chip(f'Q{q}', 'q') for q in l)  # noqa: E731
TICK = ('<div class="tick"><span>☐ ঠিক আছে</span><span>☐ বদলাতে হবে</span>'
        '<span>☐ বাদ দিন</span><i></i></div>')


def pic(p):
    imgs = ''.join(f'<img src="{f}">' for f in p['files'])
    t = p['title']
    names = {'Hands raised': 'হাত তোলা', 'Not raised here': 'এখানে হাত না তোলা',
             'On the left foot': 'বাম পায়ের ওপর', 'On the left hip': 'বাম নিতম্বের ওপর',
             'The head, from above': 'মাথা, ওপর থেকে'}
    src = {'The tip shows where the face points': 'সূচালো দিকটি মুখের দিক',
           'A reviewer still has to give its source': 'উৎস দেওয়া বাকি'}
    b = names.get(t) or bn.get(t, '')
    view = {'Body': 'শরীর: ', 'Feet': 'পা, পেছন থেকে: '}.get(p['view'], '')
    cap = f'<b>{view}{e(b)}</b> <span>{e(src.get(p["source"], p["source"]))}</span>' if b else ''
    big = ' class="big"' if p['frames'] > 3 else ''
    return f'<figure{big}><div>{imgs}</div><figcaption>{cap}</figcaption></figure>'


def step(i):
    s = steps[i]
    pics = ''.join(pic(p) for p in s['pics'])
    side = len(s['pics']) == 1
    extra = ''
    if s['words']:
        extra += '<p class="say">যা পড়া হয়: ' + ' '.join(chip(dua[w], 'd') for w in s['words']) + '</p>'
    if s['differ']:
        extra += f'<p class="dif"><b>মতভেদ:</b> {B(s["differ"])}<br><span class="en">The schools differ: {e(s["differ"])}</span></p>'
    if s['note']:
        extra += f'<p class="note">ছবির নিচে লেখা: {B(s["note"])}</p>'
    if s['women']:
        extra += '<p class="note">ছবির নিচে লেখা: কিছু আলেম নারীদের জন্য এটি অন্যভাবে বর্ণনা করেন।</p>'
    if not s['pics']:
        extra += '<p class="note">এই ধাপে ছবি নেই।</p>'
    text = (f'<h4>{chip(code[i])} {B(s["name"])} <span class="en">{e(s["name"])}</span> {qs(of_step.get(i, []))}</h4>'
            f'<p class="bn">{B(s["act"])}</p><p class="en">{e(s["act"])}</p>'
            f'<p class="src">{e(s["source"])}</p>{extra}')
    cls = 'side' if side else ''
    grid = f'<div class="pics n{len(s["pics"])}">{pics}</div>' if pics else ''
    return f'<section class="step {cls}"><div class="row"><div class="txt">{text}</div>{grid}</div>{TICK}</section>'


def order(g):
    if not g['steps']:
        return ''
    parts, last = [], object()
    for i, r in g['steps']:
        if r != last:
            parts.append([r, []])
            last = r
        parts[-1][1].append(i)
    h = ''
    for r, l in parts:
        name = ('শেষ রাকাত' if g['id'] == 'witr' else 'রাকাত ৩ ও ৪' if r == 3 and g['count'] == 4 else f'রাকাত {num(r)}') if r else ''
        h += '<div class="ord">' + (f'<b>{name}</b>' if name else '') + ' → '.join(
            f'<span class="{"own" if code[i][0] == "P" else ""}">{code[i]} {B(steps[i]["name"])}</span>' for i in l) + '</div>'
    return f'<div class="order"><h5>ধাপের ক্রম</h5>{h}<p class="ordtick">☐ ক্রম ঠিক আছে &nbsp; ☐ বদলাতে হবে:</p></div>'


def guide(g):
    rows = [('কখন', *g['when'])] + [('', *l) for l in g['lines']]
    table = ''.join(
        f'<tr><td class="c">{g["code"]}{"abcdefghij"[k]}</td><td>{"<b>কখন:</b> " if w else ""}{B(t)}<br><span class="en">{e(t)}</span></td>'
        f'<td class="src">{e(s)}</td><td class="bx">☐ ঠিক ☐ বদলান</td></tr>' for k, (w, t, s) in enumerate(rows))
    rak = ''
    if g['rakahs']:
        names = {'Sunnah': 'সুন্নত', 'Fard': 'ফরজ', 'If you wish': 'চাইলে', 'Witr': 'বিতর', 'Odd': 'বেজোড়',
                 'In pairs': 'জোড়ায়', 'Voluntary': 'নফল', 'After': 'পরে', 'Eid': 'ঈদ', 'Takbirs': 'তাকবির', 'Long': 'দীর্ঘ',
                 'Aloud': 'জোরে', 'Dhuhr, Asr, Isha': 'যোহর, আসর, এশা', 'Maghrib': 'মাগরিব', 'Fajr': 'ফজর',
                 'Prostration': 'সিজদা', 'Prostrations': 'সিজদা'}
        cnt = {'4 or 2': '৪ বা ২', 'odd': 'বেজোড়', '1, 3, 5 or more': '১, ৩, ৫ বা বেশি', '2 by 2': '২ করে', '2, 4 or more': '২, ৪ বা বেশি'}
        rak = '<p class="rak">' + ' · '.join(f'{names[n]} <b>{cnt.get(c) or num(c)}</b>' for n, c, _ in g['rakahs']) + '</p>'
    unlike = f'<p class="bn un">{B(g["unlike"])}<br><span class="en">{e(g["unlike"])}</span></p>' if g['unlike'] else ''
    dif = f'<p class="dif"><b>মতভেদ:</b> {B(g["differ"])}<br><span class="en">The schools differ: {e(g["differ"])}</span></p>' if g['differ'] else ''
    mine = own.get(g['id'], [])
    body = ''.join(step(i) for i in mine)
    head = '<h5 class="ownh">শুধু এই নামাজের ধাপ</h5>' if mine else ''
    return (f'<article><h3>{chip(g["code"])} {B(g["name"])} <span class="en">{e(g["name"])}</span> {qs(of_guide.get(g["id"], []))}</h3>'
            f'{rak}{unlike}<table class="lines">{table}</table>{dif}{order(g)}{head}{body}</article>')


def question(n, q):
    _, title, now, ask, choices, _ = q
    ch = '<p class="ch">' + ' &nbsp; '.join(f'☐ {c}' for c in choices) + '</p>' if choices else ''
    where = ' '.join(chip(c) for c in dict.fromkeys(places[n - 1]))
    return (f'<section class="qs"><h4>{chip(f"Q{n}", "q")} {title} {where}</h4><p><b>এখন app-এ:</b> {now}</p>'
            f'<p class="ask">{ask}</p>{ch}<div class="ans"><i></i><i></i></div></section>')


def ways():
    h = ''
    for n, w in enumerate(d['ways'], 1):
        row = ''
        for k, c in enumerate(w['choices']):
            src = 'উৎস দেওয়া বাকি' if c['source'].startswith('A reviewer') else e(c['source'])
            if w['id'] == 'finger':
                labels = ['“আল্লাহ”', '“ইলাহা”', '“ইল্লাল্লাহ”', 'শেষে']
                img = ''.join(f'<span class="fr"><img src="{f}"><small>{l}</small></span>' for f, l in zip(c['files'], labels))
            else:
                img = ''.join(f'<img src="{f}">' for f in c['files'])
            row += (f'<section class="way {w["id"]}"><div class="wi">{img}</div><div><b>{"abcd"[k]}. {B(c["title"])}</b><br>'
                    f'<span class="en">{e(c["title"])}</span><br><span class="src">{src}</span></div>'
                    '<div class="bx">☐ ঠিক<br>☐ বদলান<br>☐ বাদ</div></section>')
        h += f'<h4 class="wh">{chip(f"W{n}")} {B(w["title"])} <span class="en">{e(w["title"])}</span></h4>{row}'
    names = {'hanafi': 'হানাফি', 'maliki': 'মালিকি', 'shafii': 'শাফিঈ', 'hanbali': 'হাম্বলি'}
    head = ''.join(f'<th>W{n} {B(w["title"])}</th>' for n, w in enumerate(d['ways'], 1))
    body = ''
    for s, way in d['schools'].items():
        cells = ''
        for w in d['ways']:
            c = next(c for c in w['choices'] if c['id'] == way[w['id']])
            cells += f'<td>{B(c["title"])}<div class="bx">☐ ঠিক<br>☐ বদলান:</div></td>'
        body += f'<tr><th>{names[s]}</th>{cells}</tr>'
    return h, f'<table class="schools"><tr><th></th>{head}</tr>{body}</table>'


def duas():
    h = ''
    for x in d['duas']:
        g = f'<br>মান: {e(x["grades"])}' if x['grades'] else ''
        note = f'<p class="note">{e(x["note"])}</p>' if x['note'] else ''
        h += (f'<section class="dua"><h4>{chip(dua[x["id"]], "d")} <span class="en">{e(x["name"])}</span></h4>'
              f'<p class="ar" dir="rtl" lang="ar">{e(x["arabic"])}</p><p class="en">{e(x["meaning"])}</p>{note}'
              f'<p class="src">{e(x["source"])}{g}</p>'
              '<div class="tick"><span>☐ আরবি ঠিক</span><span>☐ অর্থ ঠিক</span><span>☐ বদলাতে হবে</span><i></i></div></section>')
    return h


groups = [('five', 'পাঁচ ওয়াক্ত'), ('night', 'রাত ও দিনের নামাজ'), ('friday', 'জুমুআ ও ঈদ'),
          ('occasion', 'বিশেষ সময়ের নামাজ'), ('learn', 'শেখা')]
assert {g['group'] for g in guides} == {k for k, _ in groups}
w1, w2 = ways()
part = lambda n, t, s: f'<h2><small>ভাগ {num(n)}</small>{t}</h2><p class="lead">{s}</p>'  # noqa: E731
questions = ''
for k, (t, s) in PARTS.items():
    questions += f'<h3 class="qp">{t}</h3><p class="lead">{s}</p>' + ''.join(
        question(n, q) for n, q in enumerate(QUESTIONS, 1) if q[0] == k)

page = f'''<!doctype html><html lang="bn"><meta charset="utf-8"><title>নামাজের নির্দেশনা: আলেমের পর্যালোচনার জন্য</title>
<style>
@font-face{{font-family:IndoPak;src:url({(root / "assets/fonts/DigitalKhattIndoPak.otf").as_uri()})}}
@page{{size:A4;margin:16mm 15mm 17mm;@bottom-left{{content:"সংস্করণ {mark}";font:8pt "Kohinoor Bangla";color:#667}}@bottom-right{{content:counter(page) " / " counter(pages);font:8pt "Helvetica Neue";color:#667}}}}
*{{box-sizing:border-box}}
body{{font:10.5pt/1.55 "Helvetica Neue","Kohinoor Bangla",sans-serif;color:#17203f;margin:0;padding-right:.4mm;-webkit-print-color-adjust:exact}}
h1{{font-size:27pt;line-height:1.3;margin:22mm 0 3mm}}
h2{{font-size:20pt;line-height:1.3;margin:0 0 2mm;break-before:page}} h2 small{{display:block;font-size:10pt;color:#8a5a00;font-weight:600}}
h3{{font-size:15pt;margin:0 0 1.5mm;break-after:avoid}} h4{{font-size:11.5pt;margin:0 0 1mm;break-after:avoid}} h5{{font-size:10pt;margin:0 0 1mm;color:#8a5a00;break-after:avoid}}
p{{margin:0 0 1.2mm}} .lead{{color:#4a5374;margin-bottom:5mm;break-after:avoid}}
.en{{color:#5b6486;font-size:9pt;font-weight:400}} .src{{color:#8a5a00;font-size:9pt}} .note{{color:#4a5374;font-size:9pt}}
.chip{{display:inline-block;background:#e6ecf8;border-radius:4px;padding:0 5px;font:600 8.5pt/1.6 "Helvetica Neue"}} .chip.q{{background:#17203f;color:#fff}} .chip.d{{background:#fdeec6}}
.step,.dua,.qs{{border:1px solid #cfd6e8;border-radius:8px;padding:3.5mm 4mm 2.5mm;margin:0 0 3.5mm;break-inside:avoid}}
.side .row{{display:grid;grid-template-columns:1fr 62mm;gap:4mm}}
.pics{{display:grid;gap:2mm 4mm;margin-top:2mm}} .n1{{grid-template-columns:1fr;margin:0}} .n2,.n4{{grid-template-columns:1fr 1fr}}
.n2 img,.n4 img{{max-height:27mm}}
figure{{margin:0}} figure div{{display:flex}} figure img{{max-width:100%;max-height:36mm;min-width:0;object-fit:contain;flex:0 1 auto}} figcaption{{font-size:8.5pt;line-height:1.4}} figcaption span{{color:#8a5a00}}
.dif{{background:#f4f6fb;border-radius:5px;padding:1.5mm 2.5mm;font-size:9.5pt;margin-top:1.5mm;break-inside:avoid}}
.tick{{display:flex;gap:5mm;align-items:end;border-top:1px dashed #cfd6e8;margin-top:2mm;padding-top:2mm;font-size:9pt;white-space:nowrap}} .tick i{{flex:1;border-bottom:1px solid #9aa4c0;height:5mm}}
article{{margin:0 0 9mm}} article h3{{border-top:2px solid #17203f;padding-top:3mm}}
table{{border-collapse:collapse;width:100%}} .lines{{margin:1mm 0 2.5mm}} .lines td{{border-top:1px solid #dfe4f0;padding:1.3mm 2mm 1.3mm 0;vertical-align:top;line-height:1.4}} .lines tr{{break-inside:avoid}}
.lines .c{{width:13mm;font:600 8.5pt/1.9 "Helvetica Neue"}} .lines .src{{width:37mm}} .bx{{font-size:8.5pt;white-space:nowrap}} .lines .bx{{width:27mm}}
.order{{background:#f4f6fb;border-radius:8px;padding:3mm 4mm;margin:2mm 0 4mm;break-inside:avoid;font-size:9.2pt}} .ord{{margin-bottom:1.2mm}} .ord b{{margin-right:2mm}} .own{{font-weight:600;background:#fdeec6;border-radius:3px;padding:0 3px}} .ordtick{{font-size:9pt;margin:2mm 0 0}}
.rak,.un{{break-after:avoid}} figure.big img{{max-height:none;width:100%}} .ask{{font-weight:600}} .ch{{font-size:10pt}} .ans i{{display:block;height:7.5mm;border-bottom:1px solid #9aa4c0}} .qp{{margin-top:7mm}}
.way{{display:grid;grid-template-columns:66mm 1fr 20mm;gap:4mm;align-items:center;border-top:1px solid #dfe4f0;padding:2mm 0;break-inside:avoid}} .way.finger{{grid-template-columns:86mm 1fr 20mm}}
.wi{{display:flex}} .wi>img{{max-width:100%;max-height:26mm}} .fr{{flex:1;text-align:center;min-width:0}} .fr img{{width:100%}} .fr small{{display:block;font-size:7.5pt}} .wh{{margin-top:5mm;font-size:13pt}}
.schools{{margin-top:3mm;font-size:9pt;line-height:1.4}} .schools th,.schools td{{border:1px solid #cfd6e8;padding:2mm;text-align:left;vertical-align:top;width:18%}} .schools th:first-child{{width:10%}} .schools .bx{{margin-top:2mm;height:16mm}} .schools tr{{break-inside:avoid}}
.ar{{font:17pt/1.9 IndoPak}} .box{{border:1.5px solid #17203f;border-radius:10px;padding:4mm 5mm;margin:5mm 0}} .box li{{margin-bottom:1.5mm}} ol,ul{{margin:0;padding-left:6mm}}
.sign td,.sign th{{border:1px solid #9aa4c0;padding:2mm 3mm;height:14mm;text-align:left;font-size:9.5pt}} .toc td{{padding:1.2mm 0;border-top:1px solid #dfe4f0}}
</style>
<h1>নামাজের নির্দেশনা<br>আলেমের পর্যালোচনার জন্য</h1>
<p class="lead">একটি মোবাইল app নামাজ ধাপে ধাপে দেখায়। কোনো আলেম এখনো এটি দেখেননি। আপনার অনুমোদনের আগে এই অংশ প্রকাশ করা উচিত নয়।</p>
<div class="box"><h5>কীভাবে দেখবেন</h5><ol>
<li>প্রতিটি জিনিসের পাশে একটি code আছে, যেমন <b>S5</b> বা <b>Q1</b>। ঘরে টিক দিন, দরকার হলে পাশে লিখুন।</li>
<li>লিখতে না চাইলে code বলে voice message দিলেও চলবে: “S5 ঠিক আছে, P16.3 বদলাতে হবে”।</li>
<li>সময় কম থাকলে শুধু <b>ভাগ ১-এর প্রথম ১০টি প্রশ্ন</b> দেখুন।</li></ol></div>
<table class="toc">
<tr><td>ভাগ ১</td><td>খোলা প্রশ্ন ({num(len(QUESTIONS))}টি)</td><td>Q1–Q{len(QUESTIONS)}</td></tr>
<tr><td>ভাগ ২</td><td>যে ধাপগুলো প্রায় সব নামাজে একই ({num(d["shared"])}টি)</td><td>S1–S{d["shared"]}</td></tr>
<tr><td>ভাগ ৩</td><td>একে একে সব নামাজ ও শেখার page ({num(len(guides))}টি)</td><td>P1–P{len(guides)}</td></tr>
<tr><td>ভাগ ৪</td><td>নামাজ পড়ার ভিন্ন ভিন্ন ধরন, আর মাযহাব</td><td>W1–W{len(d["ways"])}</td></tr>
<tr><td>ভাগ ৫</td><td>আরবি দুআ ও যা পড়া হয় ({num(len(d["duas"]))}টি)</td><td>D1–D{len(d["duas"])}</td></tr>
<tr><td>ভাগ ৬</td><td>স্বাক্ষর</td><td></td></tr></table>
<div class="box"><h5>জেনে রাখা ভালো</h5><ul>
<li>app-এ লেখা ইংরেজিতে। ছোট ধূসর ইংরেজি লাইনটিই app-এর আসল লেখা, <b>অনুমোদন সেটির জন্যই</b>। বাংলাটি শুধু পড়ার সুবিধার জন্য, আমাদের করা।</li>
<li>হাদিসের নম্বর sunnah.com-এর। “graders differ” মানে হাদিসের মান নিয়ে মুহাদ্দিসদের মতভেদ আছে, “graded weak” মানে দুর্বল বলা হয়েছে।</li>
<li>app কোথাও কোনো মাযহাবের নাম লেখে না, শুধু বলে “এখানে মতভেদ আছে”। আপনার স্বাক্ষরের পরেই নাম দেখানো যাবে।</li></ul></div>
<p class="note">তৈরি: {DATE} · সংস্করণ {mark}। app-এর লেখা বা ছবি বদলালে এই সংস্করণ নম্বরও বদলাবে।</p>
{part(1, "খোলা প্রশ্ন", "এগুলো আমরা নিজেরা ঠিক করতে পারিনি। পাশের code দেখায় প্রশ্নটি কোন ধাপের।")}{questions}
{part(2, "সব নামাজের একই ধাপ", "এগুলো একবারই লেখা। এখানে একটি সংশোধন করলে যত নামাজে ধাপটি আছে, সবখানে ঠিক হয়ে যাবে। একাধিক ধরন থাকলে app সব পাশাপাশি দেখায়।")}{"".join(step(i) for i in range(d["shared"]))}
{part(3, "একে একে সব নামাজ", "“ধাপের ক্রম”-এ S মানে ভাগ ২-এর ধাপ। হলুদগুলো শুধু সেই নামাজের, আর তা নিচেই দেওয়া আছে।")}{"".join(f'<h5 style="font-size:12pt;margin-bottom:3mm">{t}</h5>' + "".join(guide(g) for g in guides if g["group"] == k) for k, t in groups)}
{part(4, "ভিন্ন ভিন্ন ধরন", "app-এ মানুষ ছবি দেখে নিজের ধরন বেছে নিতে পারে। কোনো মাযহাবের নাম সেখানে নেই।")}{w1}
<h3 style="break-before:page">কোন মাযহাব কোন ধরন</h3><p class="lead">এটি fatwa website পড়ে সাজানো, <b>যাচাই করা নয়</b>, আর app-এ দেখানো হয় না। যে মাযহাবে আপনি অভিজ্ঞ, শুধু সেই সারিটি দেখুন।</p>{w2}
{part(5, "আরবি দুআ ও যা পড়া হয়", "আরবি হাদিসের লেখা থেকে script দিয়ে কাটা, হাতে লেখা নয়। ইংরেজি অর্থ আমাদের নিজের।")}{duas()}
{part(6, "স্বাক্ষর", "স্বাক্ষর শুধু এই সংস্করণের জন্য: " + mark + "। একজন আলেম সব মাযহাবের জন্য স্বাক্ষর না করলেও চলবে।")}
<table class="sign"><tr><th style="width:44%">কী অনুমোদন করছেন</th><th>সিদ্ধান্ত</th><th>নাম ও স্বাক্ষর</th><th>তারিখ</th></tr>
{"".join(f"<tr><td>{x}</td><td>☐ অনুমোদিত<br>☐ সংশোধনসহ</td><td></td><td></td></tr>" for x in ["সব নামাজের একই ধাপ (S)", "একে একে সব নামাজ (P)", "ছবিগুলো", "আরবি দুআ ও অর্থ (D)", "হানাফি মাযহাবের সারি (W)", "মালিকি মাযহাবের সারি (W)", "শাফিঈ মাযহাবের সারি (W)", "হাম্বলি মাযহাবের সারি (W)"])}</table>
<p style="margin-top:6mm">app-এ আপনার নাম পর্যালোচক হিসেবে লেখা যাবে কি? &nbsp; ☐ হ্যাঁ &nbsp; ☐ না</p>
<p>প্রতিষ্ঠান ও যোগাযোগ:</p><div class="ans"><i></i><i></i></div><p style="margin-top:5mm">আর কিছু বলার থাকলে:</p><div class="ans"><i></i><i></i></div><div class="ans"><i></i><i></i></div>
</html>'''
(out / 'review.html').write_text(page)
pdf = root / 'docs/content/prayer-review.pdf'
subprocess.run(['/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '--headless=new', '--disable-gpu',
                '--no-pdf-header-footer', f'--user-data-dir={out / "chrome"}', f'--print-to-pdf={pdf}', (out / 'review.html').as_uri()],
               check=True, stderr=subprocess.DEVNULL, timeout=90)
print(pdf, pdf.stat().st_size // 1024, 'KB', mark, len(steps), 'steps', len(QUESTIONS), 'questions')
