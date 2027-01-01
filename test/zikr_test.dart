import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/data/zikr.dart';
import 'package:sunnah/features/zikr/zikr_bloc.dart';

void main() {
  test('every letter equals the source', () {
    final j =
        jsonDecode(File('test/fixtures/zikr.json').readAsStringSync()) as Map;
    final sets = j['sets'] as Map;
    expect([for (final s in zikrSets) s.id], sets.keys);
    for (final s in zikrSets) {
      final src = ((sets[s.id] as Map)['s'] as List).cast<Map>();
      expect(s.duas.length, src.length);
      for (final (i, d) in s.duas.indexed) {
        expect(d.arabic, src[i]['a']);
        expect(d.said, src[i]['t']);
        expect(d.meaning, src[i]['e']);
        expect(d.source, src[i]['r']);
        expect(d.times, src[i]['x']);
        expect(
          d.source,
          matches(RegExp(r'\d')),
          reason: 'a source with a number',
        );
      }
    }
    expect([
      for (final f in freePhrases) [f.$1, f.$2, f.$3],
    ], j['free']);
  });

  group('ZikrBloc', () {
    Future<ZikrBloc> open(Store s, [String day = '2027-01-21']) async {
      final b = ZikrBloc(s)..add(ZikrDayOpened(day));
      await pumpEventQueue();
      return b;
    }

    test('counts to the target and no further, and can go back one', () async {
      final b = await open(MemoryStore());
      // The first dua after prayer is said three times.
      for (var i = 0; i < 5; i++) {
        b.add(const Counted('after-asr'));
      }
      await pumpEventQueue();
      expect(b.state.of('after-asr'), const ZikrCount(0, 3));
      b.add(const CountUndone('after-asr'));
      await pumpEventQueue();
      expect(b.state.of('after-asr'), const ZikrCount(0, 2));
      b.add(const DuaPassed('after-asr'));
      await pumpEventQueue();
      expect(b.state.of('after-asr'), const ZikrCount(1, 0, {0: 2}));
      expect(b.state.of('after-maghrib'), const ZikrCount());
      expect(b.state.part('after-asr'), closeTo(1 / 6, 1e-9));
    });

    test('a count survives a restart, and a new day starts empty', () async {
      final store = MemoryStore();
      final a = await open(store);
      a
        ..add(const DuaPassed('evening'))
        ..add(const Counted('evening'))
        ..add(const PhraseChosen(4))
        ..add(const TargetChosen(0))
        ..add(const FreeCounted())
        ..add(const FreeCounted());
      await pumpEventQueue();
      await a.close();
      final b = await open(store);
      expect(b.state, a.state);
      expect(b.state.of('evening'), const ZikrCount(1, 1));
      expect(b.state.free, 2);
      b.add(const ZikrDayOpened('2027-01-22'));
      await pumpEventQueue();
      expect(b.state.sets, isEmpty);
      expect(b.state.free, 0);
      expect((b.state.phrase, b.state.target), (4, 0));
      b.add(const ZikrDayOpened('2027-01-21'));
      await pumpEventQueue();
      expect(b.state.free, 2);
    });

    test('going back and forth loses no count, also when closed', () async {
      final store = MemoryStore();
      final a = await open(store);
      a
        ..add(const DuaBack('evening'))
        ..add(const Counted('evening'))
        ..add(const DuaPassed('evening'))
        ..add(const DuaPassed('evening'))
        ..add(const Counted('evening'))
        ..add(const DuaBack('evening'))
        ..add(const DuaBack('evening'));
      await pumpEventQueue();
      expect(a.state.of('evening'), const ZikrCount(0, 1, {2: 1}));
      await a.close();
      final b = await open(store);
      expect(b.state, a.state);
      b
        ..add(const DuaPassed('evening'))
        ..add(const DuaPassed('evening'));
      await pumpEventQueue();
      expect(b.state.of('evening'), const ZikrCount(2, 1, {0: 1}));
    });

    test('a finished set starts again, a half-said one goes on', () async {
      final b = await open(MemoryStore());
      b
        ..add(const DuaPassed('evening'))
        ..add(const SetOpened('evening'));
      await pumpEventQueue();
      expect(b.state.of('evening').dua, 1);
      for (var i = 0; i < 9; i++) {
        b.add(const DuaPassed('evening'));
      }
      await pumpEventQueue();
      expect(b.state.of('evening').dua, 8);
      expect(b.state.part('evening'), 1);
      b.add(const SetOpened('evening'));
      await pumpEventQueue();
      expect(b.state.of('evening'), const ZikrCount());
    });

    test(
      'free counter: stops at the target, keeps the total of the day',
      () async {
        final b = await open(MemoryStore());
        for (var i = 0; i < 40; i++) {
          b.add(const FreeCounted());
        }
        b
          ..add(const FreeReset())
          ..add(const FreeCounted());
        await pumpEventQueue();
        expect(b.state.free, 1);
        expect(b.state.totals, {0: 34});
      },
    );

    test('broken storage opens empty', () async {
      final s = MemoryStore();
      await s.write('zikr:2027-01-21', '{"sets": 3');
      expect((await open(s)).state.sets, isEmpty);
    });
  });

  test('the set for the hour, and a new set after each prayer', () {
    final repo = PrayerRepository();
    DayView at(int h, int m) =>
        DayView.at(DateTime.utc(2027, 1, 21, h, m), const Settings(), repo);
    expect(at(3, 0).zikrNow, 'sleep');
    expect(at(7, 0).zikrNow, 'morning');
    expect(at(14, 30).zikrNow, 'evening');
    expect(at(18, 30).zikrNow, 'sleep');
    expect(at(13, 0).slotOf('after'), 'after-dhuhr');
    expect(at(14, 30).slotOf('after'), 'after-asr');
    expect(at(3, 0).slotOf('after'), 'after-isha');
    expect(at(3, 0).slotOf('evening'), 'evening');
  });
}
