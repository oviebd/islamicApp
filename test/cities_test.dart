import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/cities.dart';
import 'package:sunnah/data/city_repository.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/location_repository.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/core/app_clock.dart';
import 'package:sunnah/features/onboarding/place_bloc.dart';
import 'package:timezone/timezone.dart' as tz;

import 'support.dart';

void main() {
  final repo = PrayerRepository();
  final all = cityIndex.all;

  test('every place has a time zone that the app knows', () {
    expect(all.length, greaterThan(60000));
    for (final z in {for (final c in all) c.zone}) {
      expect(() => tz.getLocation(z), returnsNormally, reason: z);
    }
    expect({for (final c in all) c.id}.length, all.length);
  });

  test('the first six are the same places in the list', () {
    for (final c in cities) {
      final x = all.firstWhere((x) => x.id == c.id);
      expect(x, c);
      expect(x.zone, c.zone);
      expect(x.country, c.country);
    }
  });

  group('search', () {
    String first(String q) => cityIndex.search(q).first.name;
    test('by name, other spelling, own script, and without accents', () {
      expect(first('dhaka'), 'Dhaka');
      expect(first('dacca'), 'Dhaka');
      expect(first('ঢাকা'), 'Dhaka');
      expect(first('mecca'), 'Makkah');
      expect(first('makkah'), 'Makkah');
      expect(first('medina'), 'Madinah');
      expect(first('muenchen'), 'Munich');
      expect(first('köln'), 'Köln');
      expect(first('koln'), 'Köln');
      expect(first('sao paulo'), 'São Paulo');
    });
    test('a comma narrows it', () {
      final r = cityIndex.search('birmingham, ala');
      expect(r.first.country, 'Alabama, United States');
      expect(cityIndex.search('birmingham').first.country, 'United Kingdom');
    });
    test('nothing for nonsense, and never more than twenty', () {
      expect(cityIndex.search('qqqzzz'), isEmpty);
      expect(cityIndex.search('   '), isEmpty);
      expect(cityIndex.search('a').length, 20);
    });
  });

  group('nearest', () {
    test('keeps the exact position', () {
      final c = cityIndex.nearest(23.7461, 90.3742);
      expect(c.country, 'Bangladesh');
      expect((c.lat, c.lon), (23.7461, 90.3742));
      expect(c.zone, 'Asia/Dhaka');
    });
    test('beside a border, the clock of the phone decides', () {
      // Basel's three-country corner is one zone; Tornio and Haparanda are not.
      const lat = 65.842, lon = 24.146;
      final now = DateTime.utc(2027, 1, 21, 12);
      final fi = cityIndex.nearest(
        lat,
        lon,
        now: now,
        offset: const Duration(hours: 2),
      );
      final se = cityIndex.nearest(
        lat,
        lon,
        now: now,
        offset: const Duration(hours: 1),
      );
      expect(fi.zone, 'Europe/Helsinki');
      expect(se.zone, 'Europe/Stockholm');
    });
  });

  test('times come in order, on the right date, all over the world', () {
    final some = [
      for (final (i, c) in all.indexed)
        if (i % 150 == 0 || c.lat.abs() > 62 || c.lon.abs() > 171) c,
    ];
    for (final c in some) {
      for (final m in [
        Method.moonsighting,
        Method.worldLeague,
        Method.ummAlQura,
      ]) {
        final s = Settings(city: c, method: m);
        for (final (mo, d) in [
          (1, 1),
          (3, 21),
          (6, 21),
          (9, 22),
          (11, 3),
          (12, 21),
        ]) {
          final p = repo.day(s, 2027, mo, d);
          final why = '${c.name}, ${c.country}, ${m.name}, $d/$mo: ${p.props}';
          final t = [p.fajr, p.sunrise, p.dhuhr, p.asr, p.maghrib, p.isha];
          for (var i = 1; i < t.length; i++) {
            expect(t[i].isAfter(t[i - 1]), isTrue, reason: why);
          }
          expect((p.dhuhr.month, p.dhuhr.day), (mo, d), reason: why);
        }
      }
    }
  });

  test('Today can always say what comes next', () {
    for (final name in [
      'Tromsø',
      'Murmansk',
      'Reykjavík',
      'Edinburgh',
      'Ushuaia',
      'Apia',
    ]) {
      final c = cityIndex.search(name).first;
      for (final m in Method.values) {
        final s = Settings(city: c, method: m);
        for (final start in [
          DateTime.utc(2027, 6, 20),
          DateTime.utc(2027, 12, 20),
        ]) {
          for (var i = 0; i < 96; i++) {
            final now = start.add(Duration(minutes: 31 * i));
            final v = DayView.at(now, s, repo);
            expect(
              v.next.at.isAfter(now),
              isTrue,
              reason: '$name ${m.name} $now',
            );
            expect(
              v.left.inHours,
              lessThan(24),
              reason: '$name ${m.name} $now',
            );
          }
        }
      }
    }
  });

  test('a city is saved whole, and a damaged one falls back', () {
    final c = cityIndex.nearest(23.7461, 90.3742);
    expect(Settings.fromJson(Settings(city: c).toJson()).city, c);
    expect(Settings.fromJson({'city': 'dhaka'}).city, london);
  });

  group('PlaceBloc', () {
    PlaceBloc make(Place p) => PlaceBloc(
      CityRepository.ready(cityIndex),
      FakeLocation(p),
      AppClock(afternoon),
    );
    Future<PlaceState> ask(PlaceBloc b) {
      final done = b.stream.firstWhere((s) => s.finding != Finding.looking);
      b.add(const LocationAsked());
      return done;
    }

    test('found', () async {
      final s = await ask(make(const PlaceFound(51.52, -0.07)));
      expect(s.finding, Finding.found);
      expect(s.here!.zone, 'Europe/London');
    });
    test('refused, refused for good, and not known', () async {
      expect((await ask(make(const PlaceRefused()))).finding, Finding.refused);
      expect(
        (await ask(make(const PlaceRefused(forGood: true)))).finding,
        Finding.refusedForGood,
      );
      expect((await ask(make(const PlaceUnknown()))).finding, Finding.failed);
    });
    test('the last letters typed win', () async {
      final b = make(const PlaceUnknown());
      for (final q in ['l', 'lo', 'leeds']) {
        b.add(CitySearched(q));
      }
      final s = await b.stream.firstWhere((s) => s.query == 'leeds');
      expect(s.found.first.name, 'Leeds');
    });
  });
}
