import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/cities.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/settings.dart';

/// Reference: adhan-js 4.4.6, 9 January to 7 February 2027, six cities and six
/// methods. Columns: Fajr, sunrise, Dhuhr, Asr, Asr (Hanafi), Maghrib, Isha.
void main() {
  final table = jsonDecode(
    File('test/fixtures/prayer_times.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final repo = PrayerRepository();
  int min(DateTime t) => t.hour * 60 + t.minute;

  for (final city in table.keys) {
    for (final method in Method.values) {
      test('$city, ${method.label}', () {
        final rows = (table[city] as Map)[method.name] as List;
        for (var i = 0; i < 30; i++) {
          final r = (rows[i] as List).cast<int>();
          final s = Settings(
            city: cities.firstWhere((c) => c.id == city),
            method: method,
          );
          final a = repo.day(s, 2027, 1, 9 + i);
          final b = repo.day(s.copyWith(laterAsr: true), 2027, 1, 9 + i);
          expect(
            [
              a.fajr,
              a.sunrise,
              a.dhuhr,
              a.asr,
              b.asr,
              a.maghrib,
              a.isha,
            ].map(min),
            r,
            reason: 'day ${9 + i} January',
          );
        }
      });
    }
  }

  test('an adjustment moves one prayer only', () {
    const s = Settings(adjust: {Prayer.fajr: 2, Prayer.isha: -5});
    final a = repo.day(s, 2027, 1, 21),
        b = repo.day(s, 2027, 1, 21, adjusted: false);
    expect(a.fajr.difference(b.fajr).inMinutes, 2);
    expect(a.isha.difference(b.isha).inMinutes, -5);
    expect(a.maghrib, b.maghrib);
  });

  test('times stay right on both sides of a clock change', () {
    const s = Settings();
    // London moves from GMT to summer time on 28 March 2027.
    final before = repo.day(s, 2027, 3, 27), after = repo.day(s, 2027, 3, 28);
    final jump = min(after.maghrib) - min(before.maghrib);
    expect(jump, inInclusiveRange(60, 63));
    expect(
      after.maghrib.difference(before.maghrib).inMinutes,
      closeTo(1442, 2),
    );
  });
}
