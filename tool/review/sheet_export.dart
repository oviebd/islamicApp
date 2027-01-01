// Writes every religious text and rule of the app to build/review/sheet.json,
// in English and Bangla. tool/review/sheet.py makes the scholar's spreadsheet.
//
//   flutter test tool/review/sheet_export.dart && python3 tool/review/sheet.py
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/amol_duas.dart';
import 'package:sunnah/data/amols.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/prayer_way.dart';
import 'package:sunnah/data/prayers.dart';
import 'package:sunnah/data/zikr.dart';
import 'package:sunnah/l10n/content.dart';
import 'package:sunnah/l10n/l10n.dart';

void main() {
  test('export', () {
    useLocale(const Locale('bn'));
    // A text of the content beside its Bangla.
    List<String> two(String s) => [s, s.isEmpty ? '' : s.tx];

    final steps = <PrayerStep, List<String>>{};
    for (final g in prayerGuides) {
      for (final s in g.form?.steps ?? const <PrayerStep>[]) {
        final used = steps[s] ??= [];
        if (!used.contains(g.name)) used.add(g.name);
      }
    }

    Map<String, Object> dua(DailyDua d, String group) => {
      'id': d.id,
      'group': group,
      'name': two(d.name),
      'when': two(d.when),
      'arabic': d.arabic,
      'meaning': two(d.meaning),
      'source': d.source,
      'grades': d.grades,
      'note': two(d.note),
    };

    final data = {
      'amols': [
        for (final a in amols)
          {
            'id': a.id,
            'name': [a.name, a.bangla],
            'group': two(a.group),
            'kind': a.kind.name,
            'season': a.season.name,
            'when': two(a.when),
            'what': two(a.what),
            'why': two(a.why),
            'source': a.sources.join(', '),
            'grade': a.grade.name,
            'grades': a.grades,
            'dates': [
              for (final d in a.dates) [d.month, d.from, d.to],
            ],
            'days': a.days.toList(),
            'night': a.night,
          },
      ],
      'amolWords': [
        for (final e in amolDuas.entries)
          for (final d in e.value)
            {
              'amol': e.key,
              'name': [amolById(e.key).name, amolById(e.key).bangla],
              'dua': d.id,
              'duaName': two(d.dua.name),
              'times': d.times,
              'source': d.dua.source,
              'suggested': noFixedWords.contains(e.key),
            },
      ],
      'guides': [
        for (final g in prayerGuides)
          {
            'id': g.id,
            'name': two(g.name),
            'about': two(g.about),
            'when': [...two(g.when.text), g.when.source],
            'rakahs': [
              for (final r in g.rakahs) [...two(r.name), r.count],
            ],
            'lines': [
              for (final l in g.lines) [...two(l.text), l.source],
            ],
            'differ': two(g.differ),
            'unlike': two(g.unlike),
          },
      ],
      'steps': [
        for (final e in steps.entries)
          {
            'name': two(e.key.name),
            'act': two(e.key.act),
            'source': e.key.source,
            'differ': two(e.key.differ),
            'words': e.key.words,
            'used': e.value,
          },
      ],
      'ways': [
        for (final p in WayPart.values)
          for (final c in p.choices)
            {
              'part': two(p.title),
              'choice': two(c.title),
              'source': c.source,
              'schools': [
                for (final e in schoolWays.entries)
                  if (e.value.chosen[p] == c) e.key.name,
              ],
            },
      ],
      'duas': [
        for (final g in duaGroups)
          for (final d in g.duas) dua(d, g.name),
        for (final d in prayerWords) dua(d, 'Said in prayer'),
      ],
      'zikr': [
        for (final (i, (name, arabic, source)) in freePhrases.indexed)
          {
            'id': 'free-${i + 1}',
            'set': two('Free counter'),
            'said': name,
            'arabic': arabic,
            'meaning': ['', ''],
            'source': source,
            'times': '',
          },
        for (final s in zikrSets)
          for (final (i, d) in s.duas.indexed)
            {
              'id': '${s.id}-${i + 1}',
              'set': two(s.name),
              'said': d.said,
              'arabic': d.arabic,
              'meaning': two(d.meaning),
              'source': d.source,
              'times': d.times,
            },
      ],
    };
    Directory('build/review').createSync(recursive: true);
    File('build/review/sheet.json').writeAsStringSync(jsonEncode(data));
  });
}
