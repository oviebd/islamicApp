import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/jamaah.dart';
import 'package:sunnah/data/cities.dart';
import 'package:sunnah/data/hijri_date.dart';
import 'package:sunnah/data/own_amol.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/features/settings/settings_bloc.dart';
import 'package:sunnah/features/today/today_bloc.dart';

void main() {
  SettingsBloc settings([Store? s]) =>
      SettingsBloc(SettingsRepository(s ?? MemoryStore()));

  group('SettingsBloc', () {
    blocTest<SettingsBloc, Settings>(
      'Hanafi sets the later Asr, another school sets it back',
      build: settings,
      act: (b) => b
        ..add(const SchoolChosen(School.hanafi))
        ..add(const SchoolChosen(School.maliki)),
      expect: () => [
        isA<Settings>().having((s) => s.laterAsr, 'later Asr', isTrue),
        isA<Settings>().having((s) => s.laterAsr, 'later Asr', isFalse),
      ],
    );
    blocTest<SettingsBloc, Settings>(
      'there is no limit to the list',
      build: settings,
      act: (b) => b
        ..add(const AmolToggled('duha'))
        ..add(const AmolToggled('sleep')),
      verify: (b) => expect(b.state.mine, [
        'fasting', 'evening', 'witr', 'duha', 'sleep', //
      ]),
    );
    blocTest<SettingsBloc, Settings>(
      'a swap keeps the place, and never doubles an amol',
      build: settings,
      act: (b) => b
        ..add(const OnboardingFinished())
        ..add(const AmolSwapped(out: 'evening', add: 'duha'))
        ..add(const AmolSwapped(out: 'fasting', add: 'witr')),
      verify: (b) {
        expect(b.state.mine, ['fasting', 'duha', 'witr']);
        expect(b.state.retired, ['evening']);
      },
    );
    blocTest<SettingsBloc, Settings>(
      'up, down, out, and back where it was',
      build: settings,
      act: (b) => b
        ..add(const OnboardingFinished())
        ..add(const AmolMovedDown('fasting'))
        ..add(const AmolMovedDown('witr'))
        ..add(const AmolMovedUp('witr'))
        ..add(const AmolToggled('evening'))
        ..add(const AmolPutBack('evening', 0)),
      verify: (b) {
        expect(b.state.mine, ['evening', 'witr', 'fasting']);
        expect(b.state.retired, isEmpty);
      },
    );
    blocTest<SettingsBloc, Settings>(
      'trying things out on the first open retires nothing',
      build: settings,
      act: (b) => b.add(const AmolToggled('witr')),
      verify: (b) => expect(b.state.retired, isEmpty),
    );
    test(
      'own amols: write, change, delete, and ids are not used twice',
      () async {
        final store = MemoryStore();
        final a = settings(store)
          ..add(const OnboardingFinished())
          ..add(const OwnAmolSaved(OwnAmol(name: 'Read'), remind: true))
          ..add(
            const OwnAmolSaved(
              OwnAmol(name: 'Call mum', days: {5}, note: 'After Jumuah'),
              remind: false,
              out: 'evening',
            ),
          )
          ..add(
            OwnAmolSaved(
              const OwnAmol(name: 'Read two pages').copyWith(id: 'own-1'),
              remind: true,
            ),
          );
        await a.close();
        expect(a.state.mine, ['fasting', 'own-2', 'witr', 'own-1']);
        expect(a.state.amol('own-1').name, 'Read two pages');
        expect(a.state.amol('own-1').sources, isEmpty);
        expect(a.state.amol('own-2').when, 'Fri');
        expect(a.state.reminders, contains('own-1'));

        final b = settings(store);
        expect(b.state, a.state, reason: 'kept over a restart');
        b
          ..add(const OwnAmolDeleted('own-2'))
          ..add(const OwnAmolSaved(OwnAmol(name: 'Walk'), remind: false));
        await b.close();
        expect(b.state.mine, ['fasting', 'witr', 'own-1', 'own-3']);
        expect(b.state.retired, ['evening']);
        final kept = '${store.read('settings')}';
        expect(kept, contains('own-2'));
        expect(kept, isNot(contains('Call mum')));
        expect(kept, isNot(contains('After Jumuah')));
      },
    );

    test('a list from before, and one with unknown ids, still open', () {
      Settings load(String json) =>
          SettingsRepository(MemoryStore({'settings': json})).load();
      final old = load('{"onboarded":true,"three":["witr","duha"]}');
      expect(old.mine, ['witr', 'duha']);
      expect(old.own, isEmpty);
      expect(old.retired, isEmpty);
      final odd = load(
        '{"onboarded":true,"three":["witr","gone","own-1","own-2"],'
        '"own":[{"id":"own-1","name":"Read","days":[9],"at":-4},'
        '{"id":"own-2","name":"Old","deleted":true},7]}',
      );
      expect(odd.mine, ['witr', 'own-1']);
      expect(odd.ownOf('own-1')!.days, everyDay);
      expect(odd.amol('gone').name, 'An amol');
    });
    blocTest<SettingsBloc, Settings>(
      'an amol can be swapped',
      build: settings,
      act: (b) => b..add(const AmolSwapped(out: 'witr', add: 'duha')),
      verify: (b) => expect(b.state.mine, ['fasting', 'evening', 'duha']),
    );
    blocTest<SettingsBloc, Settings>(
      'an adjustment stops at 30 minutes',
      build: settings,
      act: (b) {
        for (var i = 0; i < 40; i++) {
          b.add(const PrayerAdjusted(Prayer.fajr, 1));
        }
      },
      verify: (b) => expect(b.state.adjustOf(Prayer.fajr), 30),
    );
    blocTest<SettingsBloc, Settings>(
      'reset clears adjustments and keeps the times of the mosque',
      build: settings,
      act: (b) => b
        ..add(const PrayerAdjusted(Prayer.isha, 3))
        ..add(const JamaahSet(Gathering.isha, Jamaah.after(25)))
        ..add(const TimesReset()),
      verify: (b) {
        expect(b.state.adjust, isEmpty);
        expect(b.state.jamaah, {Gathering.isha: const Jamaah.after(25)});
      },
    );
    blocTest<SettingsBloc, Settings>(
      'a first jamaah time turns its reminder on, a change leaves it alone',
      build: settings,
      act: (b) => b
        ..add(const JamaahSet(Gathering.asr, Jamaah.after(15)))
        ..add(const JamaahSet(Gathering.isha, Jamaah.after(15)))
        ..add(const ReminderToggled('jamaah-isha'))
        ..add(const JamaahSet(Gathering.isha, Jamaah.at(1230)))
        ..add(const JamaahSet(Gathering.fajr, Jamaah.after(20)))
        ..add(const JamaahSet(Gathering.fajr, null)),
      verify: (b) {
        expect(b.state.jamaah.keys, {Gathering.asr, Gathering.isha});
        expect(b.state.reminders.where((r) => r.startsWith('jamaah')), [
          'jamaah-asr',
        ]);
      },
    );

    test('jamaah and lead times are kept, and old made-up ones dropped', () {
      const s = Settings(
        earlyLead: 10,
        jamaahLead: 45,
        jamaah: {
          Gathering.jumuah: Jamaah.at(810),
          Gathering.fajr: Jamaah.after(30),
        },
      );
      expect(Settings.fromJson(s.toJson()), s);
      final old = Settings.fromJson({
        'jamaah': {
          'fajr': 20, 'dhuhr': 15, 'asr': 25, 'maghrib': 5, 'isha': 15, //
        },
      });
      expect(old.jamaah, {Gathering.asr: const Jamaah.after(25)});
      expect((old.earlyLead, old.jamaahLead), (20, 20));
      final odd = Settings.fromJson({
        'earlyLead': 7,
        'jamaahLead': 'x',
        'jamaah': {
          'fajr': {'at': 9999},
          'asr': 'x',
          'isha': {'after': -5},
        },
      });
      expect(odd, const Settings());
    });

    test('choices survive a restart', () async {
      final store = MemoryStore();
      final a = settings(store)
        ..add(CityChosen(cities.firstWhere((c) => c.id == 'dhaka')))
        ..add(const PrayerAdjusted(Prayer.asr, -4))
        ..add(const LookChosen(Look.night))
        ..add(const OnboardingFinished());
      await a.close();
      final b = settings(store);
      expect(b.state, a.state);
      expect(b.state.city.name, 'Dhaka');
      expect(b.state.onboarded, isTrue);
      await b.close();
    });

    test('the Hijri date follows the city until the person sets it', () async {
      final store = MemoryStore();
      final dhaka = cities.firstWhere((c) => c.id == 'dhaka');
      final a = settings(store);
      Future<int> after(SettingsEvent e) async {
        a.add(e);
        await pumpEventQueue();
        return a.state.hijriShift;
      }

      expect(a.state.hijriShift, 0);
      expect(await after(CityChosen(dhaka)), -1);
      expect(await after(const CityChosen(london)), 0);
      await after(CityChosen(dhaka));
      expect(await after(const HijriShifted(-2)), -2);
      expect(await after(const HijriShifted(-3)), -2);
      expect(await after(const HijriShifted(0)), 0);
      expect(await after(const HijriShifted(1)), 0);
      await a.close();
      // A chosen 0 is kept, not taken for "never touched".
      expect(SettingsRepository(store).load().hijriShift, 0);
    });

    test('a Hijri correction from an older version', () {
      final dhaka = cities.firstWhere((c) => c.id == 'dhaka').toJson();
      int shift(int old) =>
          Settings.fromJson({'city': dhaka, 'hijriShift': old}).hijriShift;
      expect((shift(0), shift(1), shift(-1)), (-1, 1, -1));
    });

    test('Bangladesh as announced: Rajab and Dhul Hijjah', () {
      final s = usualHijriShift('Dhaka, Bangladesh');
      expect(HijriDate.of(2026, 12, 11, shift: s), const HijriDate(1448, 7, 1));
      expect(
        HijriDate.of(2026, 5, 28, shift: s),
        const HijriDate(1447, 12, 10),
      );
      expect(usualHijriShift('Saudi Arabia'), 0);
    });

    test('broken storage falls back to defaults', () {
      expect(
        SettingsRepository(MemoryStore({'settings': '{oops'})).load(),
        const Settings(),
      );
    });
  });

  group('TodayBloc', () {
    test('ticks are kept per day', () async {
      final store = MemoryStore();
      final a = TodayBloc(store)
        ..add(const DayOpened('2027-01-21'))
        ..add(const AmolTicked('witr'));
      await Future<void>.delayed(Duration.zero);
      expect(a.state.done, {'witr'});
      a.add(const DayOpened('2027-01-22'));
      await Future<void>.delayed(Duration.zero);
      expect(a.state.done, isEmpty);
      await a.close();
      final b = TodayBloc(store)..add(const DayOpened('2027-01-21'));
      await Future<void>.delayed(Duration.zero);
      expect(b.state.done, {'witr'});
      await b.close();
    });
  });
}
