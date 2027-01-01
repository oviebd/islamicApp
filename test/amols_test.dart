import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/amol_list.dart';
import 'package:sunnah/data/amols.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/hijri_date.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/data/zikr.dart';

void main() {
  test('the app says what the review document says, row by row', () {
    final rows = (jsonDecode(
      File('test/fixtures/amols.json').readAsStringSync(),
    ) as List).cast<Map<String, dynamic>>();
    expect(rows, hasLength(102));
    expect(documentAmols, hasLength(102));
    const strength = {
      'Bukhari or Muslim': Grade.agreed,
      'Sound (graders agree)': Grade.sound,
      'Graders differ': Grade.differ,
      'Scholars differ': Grade.scholars,
    };
    for (final (i, r) in rows.indexed) {
      final a = documentAmols[i];
      expect(
        [a.id, a.name, a.bangla, a.group, a.when, a.what, a.grades],
        [
          for (final k in [
            'id', 'name', 'bangla', 'group', 'when', 'what', 'grades', //
          ])
            r[k],
        ],
        reason: r['doc'] as String,
      );
      final forMakers = (r['rule'] as String).startsWith('guard');
      expect(a.why, forMakers ? '' : r['why'], reason: a.id);
      expect(a.sources, r['sources'], reason: a.id);
      expect(a.grade, strength[r['strength']], reason: a.id);
      expect([
        for (final d in a.dates) [d.month, d.from, d.to],
      ], r['dates']);
      expect(a.days.toList(), r['days']);
    }
  });

  test('every amol has a reference, and every id is its own', () {
    expect({for (final a in amols) a.id}, hasLength(amols.length));
    for (final a in amols) {
      expect(a.sources, isNotEmpty, reason: a.id);
      expect(a.name.trim(), isNotEmpty);
      expect(a.group, isNotEmpty, reason: a.id);
      if (a.kind == AmolKind.zikr) expect(zikrSet(a.id).duas, isNotEmpty);
    }
  });

  test('only what is done every day can be picked, and the weekly fast', () {
    expect(amolById('white-days').canPick, isFalse);
    expect(amolById('arafah').canPick, isFalse);
    // Friday comes by itself.
    expect(amolById('friday').canPick, isFalse);
    expect(amolById('friday').byItself, isTrue);
    expect(amolById('fasting').canPick, isTrue);
    expect(amolById('witr').canPick, isTrue);
    // With no day to show them on, and not for every day.
    expect(amolById('a058').canPick, isFalse);
    expect(amolById('a091').canPick, isFalse);
    expect(firstAmols, hasLength(6));
    expect(firstAmols.every((a) => a.canPick), isTrue);
    expect(const Settings().mine.every((id) => amolById(id).canPick), isTrue);
  });

  List<String> on(int m, int d) => [
    for (final a in amolsOn(HijriDate(1448, m, d))) a.id,
  ];
  test('what a Hijri day shows', () {
    expect(on(7, 20), isEmpty);
    expect(on(7, 1), ['a059']);
    expect(on(7, 14), ['white-days']);
    expect(on(8, 14), ['white-days', 'shaban']);
    expect(on(1, 10), ['ashura', 'a061']);
    expect(on(12, 9), ['arafah', 'a081', 'dhul', 'a082']);
    // No fast on an Eid or on the 13th of Dhul Hijjah.
    expect(on(12, 13), ['a085']);
    expect(on(12, 14), ['white-days']);
    expect(on(12, 10), ['a083', 'a084', 'a077', 'a086', 'dhul', 'a082']);
    expect(on(10, 1), containsAll(['a076', 'a077', 'a086']));
    expect(on(10, 1), isNot(contains('shawwal')));
    expect(on(10, 2), ['shawwal']);
    // Ramadan is the only fast of its month.
    expect(on(9, 14), isNot(contains('white-days')));
    expect(on(9, 14), contains('ramadan'));
    expect(on(9, 21).take(3), ['ten', 'qdua', 'a074']);
  });

  DayFacts facts(int m, int d, {List<String> mine = const ['witr']}) =>
      DayFacts.of(DateTime.utc(2027, m, d), Settings(mine: mine));
  List<String> shown(int m, int d, {List<String> mine = const ['witr']}) => [
    for (final a in facts(m, d, mine: mine).byItself(mine)) a.id,
  ];
  test('Today shows a date to everyone, and one fast once', () {
    // Thursday 21 January is 13 Sha’ban.
    expect(shown(1, 21), ['white-days']);
    expect(shown(1, 21, mine: ['fasting']), isEmpty);
    // Friday is not on the Monday and Thursday list.
    expect(shown(1, 22, mine: ['fasting']), [
      'friday', 'salawat', 'hour', 'a053', 'a054', 'a055', 'white-days', //
    ]);
    expect(shown(1, 26), ['shaban']);
    expect(facts(1, 21).isFastDay, isFalse);
    expect(facts(1, 22, mine: ['fasting']).fastReasons, ['white-days']);
  });

  test('a night amol comes in the evening that begins its Hijri day', () {
    // Ramadan begins on Monday 8 February, so its first night is on Sunday.
    expect(shown(2, 7), containsAll(['a059', 'a065']));
    expect(shown(2, 7), isNot(contains('ramadan')));
    expect(shown(2, 8), contains('ramadan'));
    // The night of the 21st is the evening of 20 Ramadan.
    expect(facts(2, 27).hijri.day, 20);
    expect(facts(2, 27).has('ten'), isTrue);
    expect(facts(2, 26).has('ten'), isFalse);
    final last = DateTime.utc(2027, 3, 9);
    final eve = [
      for (var n = -2; n < 3; n++)
        DayFacts.of(last.add(Duration(days: n)), const Settings()),
    ].firstWhere((f) => f.tonight!.isEid);
    expect(eve.has('a065'), isFalse, reason: 'no tarawih on the night of Eid');
  });

  test('a pause leaves remembrance and Ramadan', () {
    DayFacts at(String why) => DayFacts.of(
      DateTime.utc(2027, 2, 8),
      Settings(
        mine: const ['witr'],
        pause: Pause(from: '2027-01-01', why: why),
      ),
    );
    List<String> shown(DayFacts f) => [
      for (final a in f.byItself(const ['witr'])) a.id,
    ];
    for (final why in ['', 'A hard week', 'Illness', 'Travel']) {
      expect(at(why).resting, isTrue);
      expect(shown(at(why)), containsAll(['ramadan', 'a068']), reason: why);
      expect(at(why).fastReasons, ['ramadan'], reason: why);
    }
    expect(shown(at('Period')), ['a068']);
    expect(at('Period').fastReasons, isEmpty);
    expect(at('Period').makeUp, contains('made up later'));
    expect(at('Travel').makeUp, contains('Quran 2:185'));
    expect(at('A hard week').makeUp, isNull);
  });

  test('an older list lets go of dated amols and keeps the rest', () {
    final s = Settings.fromJson(const {
      'onboarded': true,
      'three': ['white-days', 'witr', 'evening', 'a004'],
      'retired': ['arafah', 'duha'],
    });
    expect(s.mine, ['witr', 'evening', 'a004']);
    expect(s.retired, ['duha']);
  });
}
