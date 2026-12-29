import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/amol_duas.dart';
import 'package:sunnah/data/amols.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/prayers.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/data/zikr.dart';

void main() {
  final repo = PrayerRepository();
  const s = Settings();
  DayView at(DateTime t, [Settings set = s]) => DayView.at(t, set, repo);

  test('every letter equals the source', () {
    const path = 'test/fixtures/duas.json';
    final text = File(path).readAsStringSync();
    expect(text, File('docs/content/duas.json').readAsStringSync());
    final j = jsonDecode(text) as Map;
    void same(List<DailyDua> ours, List<Object?> theirs) {
      expect(ours.length, theirs.length);
      for (final (i, d) in ours.indexed) {
        final x = theirs[i]! as Map;
        expect(
          [d.id, d.name, d.arabic, d.meaning, d.source, d.note],
          [
            for (final k in [
              'id', 'name', 'arabic', 'meaning', 'source', 'note', //
            ])
              x[k],
          ],
        );
        expect(d.when, x['when'] ?? '');
        expect(d.grades, x['grades'] ?? '');
        expect(d.source, matches(RegExp(r'\d')));
      }
    }

    final groups = j['groups'] as List;
    expect(duaGroups.length, groups.length);
    for (final (i, g) in duaGroups.indexed) {
      expect(g.name, (groups[i] as Map)['name']);
      same(g.duas, (groups[i] as Map)['duas'] as List);
    }
    same(prayerWords, j['prayer'] as List);
  });

  test('ids are used once', () {
    final ids = [
      for (final g in duaGroups) ...g.duas.map((d) => d.id),
      ...prayerWords.map((d) => d.id),
    ];
    expect(ids.toSet().length, ids.length);
    final guides = prayerGuides.map((g) => g.id);
    expect(guides.toSet().length, guides.length);
  });

  test('every amol of words shows its words, four at most', () {
    for (final a in amols) {
      if (a.kind == AmolKind.words) {
        expect(amolDuas, contains(a.id), reason: a.name);
      }
    }
    for (final MapEntry(key: id, value: duas) in amolDuas.entries) {
      expect(findAmol(id), isNotNull, reason: id);
      expect(duas.length, inInclusiveRange(1, 4), reason: id);
      for (final d in duas) {
        expect(findDua(d.id), isNotNull, reason: '$id: ${d.id}');
        expect(d.times, greaterThan(0));
      }
    }
    expect(amolDuas.keys, containsAll(noFixedWords));
  });

  test('words that are also in the counter have the same letters', () {
    // Each surah of the three stands alone here.
    final counted = {
      for (final s in zikrSets)
        for (final d in s.duas) ...d.arabic.split('\n'),
    };
    for (final id in [
      'sayyid', 'evening-open', 'morning-open', 'la-yadurru', 'kalimat', //
      'astaghfir', 'antas-salam', 'sleep', 'subhan', 'hamd', 'akbar', //
      'tahlil', 'bihamdihi', 'kursi', 'baqarah-end', 'ikhlas', 'falaq', 'nas',
    ]) {
      expect(counted, contains(findDua(id)!.arabic), reason: id);
    }
  });

  test('search finds by moment, meaning and source', () {
    List<String> ids(String t) => [for (final d in searchDuas(t)) d.id];
    expect(ids('travel'), containsAll(['travel', 'travel-back', 'farewell']));
    expect(ids('Bukhari 1032'), ['rain']);
    expect(ids('  '), isEmpty);
    expect(ids('zzz'), isEmpty);
  });

  test('duas for this hour', () {
    List<String> now(DateTime t, [Settings set = s]) => [
      for (final d in duasNow(at(t, set))) d.id,
    ];
    // Maghrib is at 16:33 on 21 January 2027, a day of fasting.
    expect(now(DateTime.utc(2027, 1, 21, 16, 20)), ['iftar']);
    expect(now(DateTime.utc(2027, 1, 21, 15, 5)), isEmpty);
    expect(
      now(DateTime.utc(2027, 1, 21, 16, 20), const Settings(mine: ['witr'])),
      isEmpty,
    );
    expect(now(DateTime.utc(2027, 1, 22, 4)), ['night-wake']);
    expect(now(DateTime.utc(2027, 1, 22, 7)), ['wake']);
    // Ramadan begins at Maghrib of 7 February.
    expect(now(DateTime.utc(2027, 2, 7, 17, 30)), ['crescent']);
    // The 20th of Ramadan is 27 February, and its evening begins the 21st.
    expect(now(DateTime.utc(2027, 2, 26, 20)), isEmpty);
    expect(now(DateTime.utc(2027, 2, 27, 20)), ['qadr']);
  });

  test('the dua of the day changes with the day and not before', () {
    final a = duaOfDay(at(DateTime.utc(2027, 1, 21, 9)));
    expect(duaOfDay(at(DateTime.utc(2027, 1, 21, 22))), a);
    expect(duaOfDay(at(DateTime.utc(2027, 1, 22, 2))), a);
    expect(duaOfDay(at(DateTime.utc(2027, 1, 22, 9))), isNot(a));
    expect(a.when, 'Any time');
  });

  group('prayers', () {
    // Every step of every prayer that has a walk.
    final walks = [for (final g in prayerGuides) ...?g.form?.steps];

    // Every number a text names, as "Bukhari 12".
    Set<String> numbers(String text) => {
      for (final m in RegExp(
        r'(Bukhari|Muslim|Abu Dawud|Tirmidhi|Nasa.i|Ibn Majah|Quran) '
        r'(\d+(?::\d+)?(?:, \d+(?::\d+)?)*)',
      ).allMatches(text))
        for (final n in m[2]!.split(', ')) '${m[1]!.replaceAll('’', "'")} $n',
    };

    test('every line and step has a source from the review document', () {
      final known = numbers(File('docs/content/prayers.md').readAsStringSync());
      final said = [
        for (final g in prayerGuides) ...[
          g.when.source,
          for (final l in g.lines) l.source,
        ],
        for (final p in walks) p.source,
      ];
      for (final t in said) {
        final n = numbers(t);
        expect(n, isNotEmpty, reason: t);
        expect(known.containsAll(n), isTrue, reason: '$t is not in the text');
      }
    });

    test('every word they name exists', () {
      for (final id in [
        for (final g in prayerGuides) ...g.words,
        for (final p in walks) ...p.words,
      ]) {
        expect(findDua(id), isNotNull, reason: id);
      }
    });

    test('no school is named before a scholar has signed', () {
      final school = RegExp(
        'hanafi|shafi|maliki|hanbali',
        caseSensitive: false,
      );
      for (final g in prayerGuides) {
        final all = [
          g.name, g.about, g.unlike, g.differ, g.when.text, //
          for (final l in g.lines) l.text,
        ];
        expect(all.join(' '), isNot(matches(school)));
      }
      for (final p in walks) {
        expect('${p.name} ${p.act} ${p.differ}', isNot(matches(school)));
      }
    });

    test('the first six walks are as they were, word for word', () {
      // Taken from the app before the central form.
      final was = jsonDecode(
        File('test/fixtures/walks.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      expect({
        for (final id in was.keys)
          id: [
            for (final p in findGuide(id)!.form!.steps)
              {
                'name': p.name,
                'act': p.act,
                'source': p.source,
                'words': p.words,
                'differ': p.differ,
              },
          ],
      }, was);
    });

    test('the form fits the number of rakahs', () {
      expect(
        {
          for (final g in prayerGuides)
            if (g.form case final f?) g.id: f.count,
        },
        {
          'fajr': 2, 'dhuhr': 4, 'asr': 4, 'maghrib': 3, 'isha': 4, //
          'jumuah': 2, 'eid': 2, 'janazah': 0, 'istikhara': 2, //
          'repentance': 2, 'eclipse': 2, 'rain': 2, 'travel': 2, 'sajdah': 0,
          // Of witr, the walk is the last rakah.
          'witr': 1, 'tahajjud': 2, 'tarawih': 2, 'duha': 2, 'ishraq': 2, //
          'mosque': 2, 'after-wudu': 2, 'between': 2, //
          'absent': 0, 'ill': 0, 'forgetting': 0,
        },
      );
    });

    test('each occasional prayer has the moves of its own', () {
      List<PrayerStep> walk(String id) => findGuide(id)!.form!.steps;
      List<String> only(String id) => [
        for (final p in walk(id))
          if (p.only) p.name,
      ];
      expect(only('eid'), [
        'Extra takbirs', 'Extra takbirs again', 'The khutbah', //
      ]);
      final eid = findGuide('eid')!.form!;
      expect([for (final r in eid.rakahs) r.first.only], [true, true]);

      final bows = [
        for (final p in PrayerForm.eclipse.rakahs.first)
          if (p.words.contains('p-ruku')) p.name,
      ];
      expect(bows, ['A long bowing', 'Bow a second time']);
      expect(
        [for (final p in PrayerForm.eclipse.rakahs.first) p.name]
            .where((n) => n.startsWith('Prostrat')),
        ['Prostration', 'Prostrate again'],
      );

      // A janazah has neither, and this page must never say so by mistake.
      for (final p in walk('janazah')) {
        expect({...p.words, p.name}, isNot(contains(matches('ruku|sujud'))));
      }
      expect(only('janazah'), ['Three more takbirs', 'A short pause']);

      // The dua for rain comes first, the others after the salam.
      expect(walk('rain').indexWhere((p) => p.words.contains('p-rain')), 1);
      expect(walk('istikhara').last.words, ['p-istikhara']);
      for (final g in prayerGuides) {
        expect(
          g.unlike.isEmpty,
          g.form == null || g.group == GuideGroup.five || g.id == 'jumuah',
          reason: g.id,
        );
      }
    });

    test('every prayer has a walk, and only three pages have none', () {
      expect(
        [
          for (final g in prayerGuides)
            if (g.form == null) g.id,
        ],
        ['wudu', 'mistakes', 'waits'],
      );
    });

    test('the walks of witr, the absent, the ill and the forgetful', () {
      final witr = PrayerForm.witr.steps;
      int at(String id) => witr.indexWhere((p) => p.words.contains(id));
      expect(at('q-fatiha') < at('p-qunut'), isTrue);
      expect(at('p-qunut') < at('p-ruku'), isTrue);
      expect(witr.last.words, ['p-witr-after']);
      expect(PrayerForm.witr.twoSittings, isNull);

      // The same prayer but for where the people stand.
      final here = PrayerForm.janazah.steps, away = PrayerForm.absent.steps;
      expect(away.skip(1), here.skip(1));
      expect(away.first.act, isNot(contains('head of a man')));

      expect(
        PrayerForm.forgetting.steps.where((p) => p.play == Play.prostrateAgain),
        hasLength(2),
      );
      expect(
        [for (final p in PrayerForm.ill.steps) p.name],
        [
          'Stand, if you can',
          'Sit, if you cannot stand',
          'Bend as far as you can',
          'Lie on your side',
        ],
      );
    });

    test('search finds a prayer by any of its names', () {
      List<String> ids(String t) => [for (final g in searchGuides(t)) g.id];
      expect(ids('Witr').first, 'witr');
      expect(ids('funeral'), ['janazah', 'absent']);
      expect(ids('taraweeh'), ['tarawih']);
      expect(ids('sujud sahw'), ['forgetting']);
      expect(ids("tahiyyat al-masjid"), ['mosque']);
      expect(ids('zuhr'), ['dhuhr']);
      expect(ids('chair'), ['ill']);
      expect(ids('  '), isEmpty);
      expect(ids('zzz'), isEmpty);
      for (final g in prayerGuides) {
        expect(ids(g.name), contains(g.id));
        expect(g.also, isNot(matches('hanafi|shafi|maliki|hanbali')));
      }
    });

    test('a page knows its rakah', () {
      final f = PrayerForm.four;
      expect(
        [for (var i = 0; i < f.steps.length; i++) f.rakahAt(i)],
        [null, null, null, 1, 1, 1, 1, 1, 1, 2, 2, 3, null, null],
      );
      expect(PrayerForm.janazah.rakahAt(2), isNull);
    });

    test('times, and what belongs to today', () {
      final v = at(DateTime.utc(2027, 1, 21, 15, 5));
      expect(guideTime('asr', v), '2:10\u00A0PM to 4:33\u00A0PM');
      expect(guideTime('isha', v), 'From 6:02\u00A0PM');
      expect(guideTime('jumuah', v), isNull);
      List<String> today(DateTime t) => [
        for (final g in guidesOfToday(at(t))) g.id,
      ];
      expect(today(DateTime.utc(2027, 1, 21, 15)), isEmpty);
      expect(today(DateTime.utc(2027, 1, 22, 10)), ['jumuah']);
      expect(today(DateTime.utc(2027, 1, 22, 20)), isEmpty);
      expect(today(DateTime.utc(2027, 2, 7, 20)), ['tarawih']);
      expect(today(DateTime.utc(2027, 5, 16, 6)), ['eid']);
      final friday = at(DateTime.utc(2027, 1, 22, 13));
      expect(guideIdOf(Prayer.dhuhr, friday), 'jumuah');
      expect(guideIdOf(Prayer.dhuhr, v), 'dhuhr');
      for (final g in prayerGuides) {
        guideTime(g.id, v);
        expect(g.sources, isNotEmpty);
      }
    });
  });
}
