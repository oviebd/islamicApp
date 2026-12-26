import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/cities.dart';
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
      'a fourth amol is refused',
      build: settings,
      act: (b) => b.add(const AmolToggled('duha')),
      expect: () => <Settings>[],
    );
    blocTest<SettingsBloc, Settings>(
      'an amol can be swapped',
      build: settings,
      act: (b) => b
        ..add(const AmolToggled('witr'))
        ..add(const AmolToggled('duha')),
      verify: (b) => expect(b.state.three, ['fasting', 'evening', 'duha']),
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
      'reset clears adjustments and jamaah',
      build: settings,
      act: (b) => b
        ..add(const PrayerAdjusted(Prayer.isha, 3))
        ..add(const JamaahAdjusted(Prayer.isha, 5))
        ..add(const TimesReset()),
      verify: (b) {
        expect(b.state.adjust, isEmpty);
        expect(b.state.jamaah, Settings.defaultJamaah);
      },
    );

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
