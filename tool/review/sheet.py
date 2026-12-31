"""The scholar's spreadsheet: every religious text and rule, to approve or not.

    flutter test tool/review/sheet_export.dart && python3 tool/review/sheet.py

Writes docs/content/scholar-review.xlsx with the standard library alone. It will
not write over an existing file, which may hold the scholar's answers.
"""
import json
import pathlib
import sys
import zipfile
from xml.sax.saxutils import escape

root = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / 'tool/review'))
from questions import PARTS, QUESTIONS  # noqa: E402

out = root / 'docs/content/scholar-review.xlsx'
d = json.loads((root / 'build/review/sheet.json').read_text())
en = json.loads((root / 'lib/l10n/app_en.arb').read_text())
bn = json.loads((root / 'lib/l10n/app_bn.arb').read_text())

APPROVED, REFUSED = 'Approved', 'Not approved'
ASK = ['Decision', 'Note from reviewer']
MONTHS = ['every month', 'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
          'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', 'Shaban', 'Ramadan',
          'Shawwal', 'Dhul Qadah', 'Dhul Hijjah']
DAYS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
GRADES = {'agreed': 'gradeAgreed', 'sound': 'gradeSound',
          'differ': 'gradeDiffer', 'scholars': 'gradeScholars'}


def join(*parts, sep='\n'):
    return sep.join(p for p in parts if p)


def shown(a):
    """When the app shows an amol by itself."""
    dates = [f'{MONTHS[m]} {f}' + (f'–{t}' if t != f else '')
             for m, f, t in a['dates']]
    return join(', '.join(dates), ', '.join(DAYS[i - 1] for i in a['days']),
                'counted from the night' if a['night'] else '')


# Each sheet: name, headers, widths, rows. The two answer columns come last.
sheets = []


def sheet(name, headers, widths, rows, arabic=()):
    sheets.append((name, headers + ASK, widths + [16, 40],
                   [r + ['', ''] for r in rows], set(arabic)))


# Open questions, in Bangla as they were written for the reviewer.
rows = []
for n, (part, title, now, ask, choices, places) in enumerate(QUESTIONS, 1):
    rows.append([f'Q{n:02}', PARTS[part][0], title, now, ask,
                 '\n'.join(choices), ', '.join(places)])
sheet('Open questions',
      ['ID', 'Priority', 'Topic', 'What the app does now', 'Question',
       'Choices', 'Where in the app'],
      [7, 16, 30, 55, 55, 28, 26], rows)

sheet('Amols',
      ['ID', 'Name', 'Name (Bangla)', 'Group', 'When', 'What to do',
       'What to do (Bangla)', 'Why / reward', 'Why / reward (Bangla)',
       'Sources', 'Strength shown', 'Graders', 'Shown by itself on'],
      [12, 26, 22, 18, 22, 40, 40, 40, 40, 22, 22, 36, 20],
      [[a['id'], *a['name'], a['group'][0], a['when'][0], *a['what'],
        *a['why'], a['source'], en[GRADES[a['grade']]], a['grades'], shown(a)]
       for a in d['amols']])

sheet('Amol words',
      ['ID', 'Amol ID', 'Amol', 'Amol (Bangla)', 'Dua shown (ID in Duas)',
       'Dua', 'Dua (Bangla)', 'Times', 'Source', 'Shown as'],
      [7, 12, 30, 28, 20, 30, 28, 8, 22, 40],
      [[f'A{i:03}', w['amol'], *w['name'], w['dua'], *w['duaName'],
        w['times'], w['source'],
        'Suggestion: the hadith names no fixed words' if w['suggested']
        else 'Words of this amol']
       for i, w in enumerate(d['amolWords'], 1)])

rows = []
for g in d['guides']:
    name = g['name'][0]

    def add(key, kind, text, bangla='', source=''):
        rows.append([f"{g['id']}/{key}", name, kind, text, bangla, source])

    add('about', 'About', *g['about'])
    add('when', 'Time', *g['when'])
    if g['rakahs']:
        add('rakahs', 'Rakahs',
            '\n'.join(f'{n}: {c}' for n, _, c in g['rakahs']),
            '\n'.join(f'{b}: {c}' for _, b, c in g['rakahs']))
    for i, line in enumerate(g['lines'], 1):
        add(f'rule-{i}', 'Rule', *line)
    if g['differ'][0]:
        add('differ', 'Schools differ on', *g['differ'])
    if g['unlike'][0]:
        add('unlike', 'How it differs', *g['unlike'])
sheet('Prayer rules',
      ['ID', 'Prayer', 'Kind', 'Text in the app', 'Bangla', 'Source'],
      [22, 24, 18, 60, 60, 24], rows)

sheet('Prayer steps',
      ['ID', 'Step', 'Step (Bangla)', 'What the app says', 'Bangla', 'Source',
       'Schools differ on', 'Differ (Bangla)', 'Words said (IDs in Duas)',
       'Used in'],
      [7, 24, 22, 55, 55, 24, 30, 30, 18, 32],
      [[f'S{i:02}', *s['name'], *s['act'], s['source'], *s['differ'],
        '\n'.join(s['words']), ', '.join(s['used'])]
       for i, s in enumerate(d['steps'], 1)])

sheet('Ways and schools',
      ['ID', 'Part of the prayer', 'Part (Bangla)', 'Way', 'Way (Bangla)',
       'Source', 'Reported as held by (NOT shown until signed)'],
      [7, 30, 30, 48, 48, 48, 28],
      [[f'W{i:02}', *w['part'], *w['choice'], w['source'],
        ', '.join(w['schools'])] for i, w in enumerate(d['ways'], 1)])

sheet('Duas',
      ['ID', 'Group', 'Name', 'Name (Bangla)', 'When', 'Arabic', 'Meaning',
       'Meaning (Bangla)', 'Source', 'Graders', 'Note'],
      [16, 20, 26, 24, 24, 55, 45, 45, 22, 30, 30],
      [[u['id'], u['group'], *u['name'], u['when'][0], u['arabic'],
        *u['meaning'], u['source'], u['grades'], join(*u['note'])]
       for u in d['duas']], arabic=[5])

sheet('Dhikr counter',
      ['ID', 'Set', 'Set (Bangla)', 'Said as', 'Arabic', 'Times', 'Meaning',
       'Meaning (Bangla)', 'Source'],
      [14, 22, 22, 28, 60, 8, 45, 45, 18],
      [[z['id'], *z['set'], z['said'], z['arabic'], z['times'], *z['meaning'],
        z['source']] for z in d['zikr']], arabic=[4])

# Rules that the code follows and no single sentence shows.
BEHAVIOUR = [
    ('Calendar', 'A new Hijri day begins at Maghrib.'),
    ('Calendar', 'The to-do day turns over at Fajr.'),
    ('Calendar', 'Hijri months are calculated from the new moon; the person can move the date by hand (− / +).'),
    ('Fasting', 'No fasting is offered on either Eid or on 11, 12 and 13 Dhul Hijjah.'),
    ('Fasting', 'Ramadan is a fast for everyone, whether or not fasting is on their list.'),
    ('Fasting', 'A day with several reasons to fast is shown as one fast, and each reason is counted.'),
    ('Pause', 'A pause stops voluntary prayers, voluntary fasts, own amols and their alarms. Ramadan, dhikr, dua and moon dates stay.'),
    ('Prayer times', '"Sunrise" wait: no voluntary prayer for 20 minutes after sunrise (the hadith gives no minutes).'),
    ('Prayer times', '"Highest sun" wait: the 10 minutes before Dhuhr.'),
    ('Prayer times', '"Sunset" wait: the 15 minutes before Maghrib.'),
    ('Prayer times', 'The school chosen sets the Asr time (Hanafi: later Asr; others: earlier).'),
    ('Prayer pages', '"Learn to pray from a scholar or a teacher" is on every prayer page and first step and cannot be switched off.'),
    ('Prayer pages', 'No school is named beside a way of praying until a scholar of that school has signed it.'),
    ('Prayer pages', 'The figures that show the positions were drawn by us; see docs/content/prayer-review.pdf.'),
    ('Amol words', 'An amol page shows at most four texts to say. Long surahs (al-Mulk, al-Kahf, as-Sajdah, al-Insan) are only named.'),
    ('Amol words', 'The dua for entering home (Abu Dawud 5096) is left out because its graders call it weak; the page shows Bismillah.'),
    ('Amol words', 'The Eid and Tashriq takbir is the words of Ibn Masud (Ibn Abi Shaybah 5769). Its vowel marks were put together from other hadith texts, and the grade was taken from a search result, not the book itself.'),
    ('Amols', 'An amol the person writes themselves gets no source, reward or ruling, and is marked "Yours".'),
]

BEHAVIOUR_BN = [
    'মাগরিবে নতুন হিজরি দিন শুরু হয়।',
    'করণীয় কাজের দিন বদলায় ফজরে।',
    'হিজরি মাস নতুন চাঁদের হিসাব থেকে গণনা করা হয়; ব্যবহারকারী হাতে তারিখ এগিয়ে বা পিছিয়ে নিতে পারেন (− / +)।',
    'দুই ঈদে এবং ১১, ১২ ও ১৩ জিলহজে কোনো রোজা দেখানো হয় না।',
    'রমজানের রোজা সবার জন্য, তালিকায় রোজা থাকুক বা না থাকুক।',
    'এক দিনে রোজার একাধিক কারণ থাকলে একটি রোজা দেখানো হয়, আর প্রতিটি কারণ গণনা করা হয়।',
    'বিরতি (pause) দিলে নফল নামাজ, নফল রোজা, নিজের লেখা আমল আর সেগুলোর অ্যালার্ম বন্ধ থাকে। রমজান, যিকির, দুআ ও চাঁদের তারিখ থাকে।',
    'সূর্যোদয়ের পর ২০ মিনিট নফল নামাজ নেই (হাদিসে মিনিটের হিসাব নেই)।',
    'যোহরের আগের ১০ মিনিট (সূর্য যখন মাথার ওপর) নফল নামাজ নেই।',
    'মাগরিবের আগের ১৫ মিনিট (সূর্যাস্তের সময়) নফল নামাজ নেই।',
    'বেছে নেওয়া মাযহাব অনুযায়ী আসরের সময় ঠিক হয় (হানাফি: দেরিতে; অন্যগুলো: আগে)।',
    '"আলেম বা শিক্ষকের কাছ থেকে নামাজ শিখুন" লেখাটি প্রতিটি নামাজের পাতায় ও প্রথম ধাপে থাকে, বন্ধ করা যায় না।',
    'কোনো মাযহাবের একজন আলেম স্বাক্ষর না করা পর্যন্ত নামাজের কোনো ধরনের পাশে সেই মাযহাবের নাম দেখানো হয় না।',
    'ভঙ্গি বোঝানোর ছবিগুলো আমাদের আঁকা; docs/content/prayer-review.pdf দেখুন।',
    'আমলের পাতায় পড়ার জন্য সর্বোচ্চ চারটি লেখা দেখানো হয়। বড় সূরাগুলোর (মুলক, কাহফ, সাজদাহ, ইনসান) শুধু নাম থাকে।',
    'ঘরে ঢোকার দোয়া (আবু দাউদ ৫০৯৬) বাদ দেওয়া হয়েছে, কারণ মূল্যায়নকারীরা একে দুর্বল বলেছেন; পাতায় বিসমিল্লাহ দেখানো হয়।',
    'ঈদ ও তাশরিকের তাকবিরটি ইবনে মাসউদ (রা.)-এর কথা (ইবনে আবি শাইবা ৫৭৬৯)। এর হরকত অন্য হাদিসের লেখা থেকে জোড়া দেওয়া, আর মান নেওয়া হয়েছে সার্চের ফলাফল থেকে, মূল বই থেকে নয়।',
    'ব্যবহারকারীর নিজের লেখা আমলে কোনো উৎস, সওয়াব বা হুকুম দেওয়া হয় না; তাতে "আপনার" লেখা থাকে।',
]
assert len(BEHAVIOUR_BN) == len(BEHAVIOUR)

# Sentences of the app's own that say something religious.
KEYS = {
    'Grades': ['gradeAgreed', 'gradeSound', 'gradeDiffer', 'gradeScholars'],
    'Special days': [
        'planEidFitr', 'planEidAdha', 'planEidSub', 'planTashriq',
        'planTashriqSub', 'planFastHours', 'planLastTen', 'planArafah',
        'planArafahSub', 'planDhulSub', 'planAshuraSub', 'planBothSub',
        'planWhiteSub', 'planWhiteFriSub', 'planWeekSub', 'planFridaySub',
        'oddNight', 'oddNightBody', 'prayWake', 'intendAlarm', 'eidMubarak',
        'eidFollows', 'daysOfEating', 'fastIfNotHajj', 'fastBoth',
        'shabanBody', 'shawwalTitle', 'askForNeed', 'askNeed', 'ghuslEarly',
        'perfumeListen', 'salawatThrough', 'duhaLine'],
    'Fasting': ['fridayAlone', 'thuSatToo', 'noFastingOnDay', 'oneFastBoth',
                'twoReasons', 'oneFastTwo', 'makeUpPeriod', 'makeUpIllness'],
    'Pause': ['pauseTitle', 'pauseKeeps'],
    'Voluntary prayer': [
        'tahajjudWhat', 'tahajjudWhy', 'rawatibTitle', 'rawatibWhy',
        'bestPart', 'witrBody', 'waitRisingSays', 'waitHighestSays',
        'waitSettingSays', 'waitLine', 'waitLineAsr', 'waitFooter'],
    'General': ['amolMeans', 'schoolMeans', 'womenDiffer', 'learnFromTeacher',
                'hijriNote', 'lookAutoHint'],
}

rows = [[f'{topic} (behaviour)', t, b]
        for (topic, t), b in zip(BEHAVIOUR, BEHAVIOUR_BN)]
missing = [k for ks in KEYS.values() for k in ks if k not in en]
if missing:
    print('not in app_en.arb, left out:', missing)
for topic, keys in KEYS.items():
    rows += [[topic, en[k], bn.get(k, '')] for k in keys if k in en]
sheet('App rules',
      ['ID', 'Topic', 'Rule or sentence', 'Bangla'],
      [7, 26, 80, 80],
      [[f'R{i:02}', *r] for i, r in enumerate(rows, 1)])


def col(i):
    s = ''
    i += 1
    while i:
        i, r = divmod(i - 1, 26)
        s = chr(65 + r) + s
    return s


def cell(ref, v, style):
    if isinstance(v, int):
        return f'<c r="{ref}" s="{style}"><v>{v}</v></c>'
    return (f'<c r="{ref}" s="{style}" t="inlineStr"><is>'
            f'<t xml:space="preserve">{escape(str(v))}</t></is></c>')


def formula(ref, f, value, style):
    return f'<c r="{ref}" s="{style}"><f>{escape(f)}</f><v>{value}</v></c>'


NS = ('xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"')
# Styles: 1 header, 2 text, 3 Arabic, 4 to fill in, 5 title.
BODY, HEAD, TEXT, ARAB, FILL, TITLE = range(6)


def worksheet(cols, rows, extra='', pane=''):
    widths = ''.join(
        f'<col min="{i}" max="{i}" width="{w}" customWidth="1"/>'
        for i, w in enumerate(cols, 1))
    data = ''.join(f'<row r="{n}">{"".join(r)}</row>'
                   for n, r in enumerate(rows, 1))
    return (f'<?xml version="1.0" encoding="UTF-8"?><worksheet {NS}>'
            f'<sheetViews><sheetView workbookViewId="0">{pane}</sheetView>'
            f'</sheetViews><sheetFormatPr defaultRowHeight="15"/>'
            f'<cols>{widths}</cols><sheetData>{data}</sheetData>{extra}'
            '</worksheet>')


def review(headers, widths, rows, arabic):
    n, ask = len(rows) + 1, len(headers) - 2
    decision = col(ask)
    xml = [[cell(f'{col(i)}1', h, HEAD) for i, h in enumerate(headers)]]
    for y, r in enumerate(rows, 2):
        xml.append([cell(f'{col(i)}{y}', v,
                         FILL if i >= ask else ARAB if i in arabic else TEXT)
                    for i, v in enumerate(r)])
    span = f'{decision}2:{decision}{n}'
    rule = lambda i, word: (
        f'<cfRule type="cellIs" dxfId="{i}" priority="{i + 1}" operator="equal">'
        f'<formula>"{word}"</formula></cfRule>')
    extra = (
        f'<autoFilter ref="A1:{col(len(headers) - 1)}{n}"/>'
        f'<conditionalFormatting sqref="{span}">{rule(0, APPROVED)}'
        f'{rule(1, REFUSED)}</conditionalFormatting>'
        '<dataValidations count="1"><dataValidation type="list" allowBlank="1" '
        'showErrorMessage="1" errorTitle="Decision" '
        f'error="Choose {APPROVED} or {REFUSED}." sqref="{span}">'
        f'<formula1>"{APPROVED},{REFUSED}"</formula1></dataValidation>'
        '</dataValidations>')
    pane = ('<pane xSplit="1" ySplit="1" topLeftCell="B2" activePane="bottomRight" '
            'state="frozen"/>')
    return worksheet(widths, xml, extra, pane), decision, n


pages = [review(h, w, r, a) for _, h, w, r, a in sheets]

start = [
    [cell('A1', 'Sunnah Amol — scholar review', TITLE)],
    [cell('A2', 'Each sheet lists what the app says or does. In the yellow '
          '"Decision" column choose Approved or Not approved; leave it empty '
          'if not yet reviewed. Write corrections in "Note from reviewer".', BODY)],
    [cell('A3', 'বাংলায়: প্রতিটি সারির হলুদ "Decision" ঘরে Approved (ঠিক আছে) অথবা '
          'Not approved (ঠিক নেই) বেছে নিন। সংশোধন বা মন্তব্য "Note from reviewer" '
          'ঘরে লিখুন। "Open questions" sheet-টি আগে দেখুন।', BODY)],
    [cell('A4', 'Example: Decision = Not approved, Note = "The source number is '
          'wrong; it should be …"', BODY)],
    [cell('A5', 'Nothing here has been reviewed yet.', BODY)],
    [],
    [cell(f'{col(i)}7', h, HEAD) for i, h in enumerate(
        ['Sheet', 'Rows', APPROVED, REFUSED, 'Not yet reviewed'])],
]
for y, ((name, *_), (_, c, n)) in enumerate(zip(sheets, pages), 8):
    span = f"'{name}'!{c}2:{c}{n}"
    start.append([
        cell(f'A{y}', name, TEXT),
        cell(f'B{y}', n - 1, TEXT),
        formula(f'C{y}', f'COUNTIF({span},"{APPROVED}")', 0, TEXT),
        formula(f'D{y}', f'COUNTIF({span},"{REFUSED}")', 0, TEXT),
        formula(f'E{y}', f'B{y}-C{y}-D{y}', n - 1, TEXT),
    ])
last, total = 7 + len(sheets), sum(n - 1 for _, _, n in pages)
y = last + 1
start.append([cell(f'A{y}', 'Total', HEAD)] + [
    formula(f'{c}{y}', f'SUM({c}8:{c}{last})', v, HEAD)
    for c, v in zip('BCDE', [total, 0, 0, total])])
y += 2
start += [[], [cell(f'A{y}', 'Reviewer name:', TEXT), cell(f'B{y}', '', FILL)],
          [cell(f'A{y + 1}', 'School / qualification:', TEXT), cell(f'B{y + 1}', '', FILL)],
          [cell(f'A{y + 2}', 'Date:', TEXT), cell(f'B{y + 2}', '', FILL)]]
merges = ''.join(f'<mergeCell ref="A{i}:E{i}"/>' for i in range(1, 6))
first = worksheet([30, 24, 16, 16, 20], start,
                  f'<mergeCells count="5">{merges}</mergeCells>')
# Merged cells do not grow to fit their text.
for row, height in ((2, 48), (3, 48), (4, 32)):
    first = first.replace(f'<row r="{row}">',
                          f'<row r="{row}" ht="{height}" customHeight="1">')

names = ['Start here'] + [s[0] for s in sheets]
xmls = [first] + [p[0] for p in pages]


def font(size, extra=''):
    return f'<font>{extra}<sz val="{size}"/><name val="Arial"/></font>'


def fill(rgb):
    return (f'<fill><patternFill patternType="solid"><fgColor rgb="{rgb}"/>'
            '</patternFill></fill>')


def xf(f, fl, border, align):
    return (f'<xf numFmtId="0" fontId="{f}" fillId="{fl}" borderId="{border}" '
            'xfId="0" applyFont="1" applyFill="1" applyBorder="1" '
            f'applyAlignment="1"><alignment {align}/></xf>')


top = 'vertical="top" wrapText="1"'
side = ''.join(f'<{s} style="thin"><color rgb="FFD0D0D0"/></{s}>'
               for s in ('left', 'right', 'top', 'bottom'))
styles = (
    f'<?xml version="1.0" encoding="UTF-8"?><styleSheet {NS}>'
    '<fonts count="4">' + font(10) + font(10, '<b/><color rgb="FFFFFFFF"/>')
    + font(16) + font(14, '<b/>') + '</fonts>'
    '<fills count="4"><fill><patternFill patternType="none"/></fill>'
    '<fill><patternFill patternType="gray125"/></fill>'
    + fill('FF1F3A5F') + fill('FFFFF2CC') + '</fills>'
    f'<borders count="2"><border/><border>{side}</border></borders>'
    '<cellStyleXfs count="1"><xf/></cellStyleXfs><cellXfs count="6">'
    + xf(0, 0, 0, top) + xf(1, 2, 1, top) + xf(0, 0, 1, top)
    + xf(2, 0, 1, top + ' horizontal="right" readingOrder="2"')
    + xf(0, 3, 1, top) + xf(3, 0, 0, 'vertical="top"') +
    '</cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" '
    'builtinId="0"/></cellStyles><dxfs count="2">'
    '<dxf><fill><patternFill><bgColor rgb="FFC6EFCE"/></patternFill></fill></dxf>'
    '<dxf><fill><patternFill><bgColor rgb="FFFFC7CE"/></patternFill></fill></dxf>'
    '</dxfs></styleSheet>')

REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'
TYPE = 'application/vnd.openxmlformats-officedocument.spreadsheetml'
head = '<?xml version="1.0" encoding="UTF-8"?>'
files = {
    '[Content_Types].xml': head +
    '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
    '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
    '<Default Extension="xml" ContentType="application/xml"/>'
    f'<Override PartName="/xl/workbook.xml" ContentType="{TYPE}.sheet.main+xml"/>'
    f'<Override PartName="/xl/styles.xml" ContentType="{TYPE}.styles+xml"/>'
    + ''.join(f'<Override PartName="/xl/worksheets/sheet{i}.xml" '
              f'ContentType="{TYPE}.worksheet+xml"/>'
              for i in range(1, len(names) + 1)) + '</Types>',
    '_rels/.rels': head +
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    f'<Relationship Id="rId1" Type="{REL}/officeDocument" Target="xl/workbook.xml"/>'
    '</Relationships>',
    'xl/workbook.xml': head + f'<workbook {NS}><sheets>' + ''.join(
        f'<sheet name="{escape(n)}" sheetId="{i}" r:id="rId{i}"/>'
        for i, n in enumerate(names, 1)) + '</sheets></workbook>',
    'xl/_rels/workbook.xml.rels': head +
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    + ''.join(f'<Relationship Id="rId{i}" Type="{REL}/worksheet" '
              f'Target="worksheets/sheet{i}.xml"/>'
              for i in range(1, len(names) + 1))
    + f'<Relationship Id="rId{len(names) + 1}" Type="{REL}/styles" Target="styles.xml"/>'
    '</Relationships>',
    'xl/styles.xml': styles,
    **{f'xl/worksheets/sheet{i}.xml': x for i, x in enumerate(xmls, 1)},
}
if out.exists():
    sys.exit(f'{out} exists. Move it away first: it may hold answers.')
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for name, text in files.items():
        z.writestr(name, text)
for name, _, _, r, _ in sheets:
    print(f'{name}: {len(r)}')
print(f'total {total} -> {out}')
