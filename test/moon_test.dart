import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/cities.dart';
import 'package:sunnah/data/moon.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/settings.dart';
import 'package:timezone/timezone.dart' as tz;

/// Reference: Astronomy Engine 2.1.19, evening of 21 January 2027.
void main() {
  final table =
      jsonDecode(File('test/fixtures/moon.json').readAsStringSync()) as Map;
  PrayerRepository();

  for (final c in cities) {
    test('${c.name}: height, direction and moonrise', () {
      final loc = tz.getLocation(c.zone);
      final rows = (table[c.id] as Map)['tab'] as List;
      for (final (i, r) in rows.indexed) {
        final alt = ((r as List)[0] as num).toDouble();
        final az = (r[1] as num).toDouble();
        // Below the horizon the reference ignores bent light. Skip the edge.
        if (alt < 3) continue;
        final t = tz.TZDateTime(loc, 2027, 1, 21, 17, 30 * i);
        final p = Moon.position(t, c.lat, c.lon);
        expect(p.altitude, closeTo(alt, .4), reason: 'height at $t');
        if (alt < 75) {
          final d = ((p.azimuth - az + 540) % 360) - 180;
          expect(d.abs(), lessThan(.4), reason: 'direction at $t');
        }
      }
      final rises = ((table[c.id] as Map)['rises'] as List).cast<int>();
      for (var d = 0; d < 30; d++) {
        final from = tz.TZDateTime(loc, 2027, 1, 9 + d);
        final r = Moon.rise(from, c.lat, c.lon);
        if (rises[d] < 0 || r == null) continue;
        final x = tz.TZDateTime.from(r, loc);
        expect(x.hour * 60 + x.minute, closeTo(rises[d], 1), reason: 'day $d');
      }
    });
  }

  test('new and full moon of January 2027', () {
    double off(DateTime t, double want) =>
        (((Moon.phase(t) - want + 540) % 360) - 180).abs();
    expect(off(DateTime.utc(2027, 1, 7, 20, 25), 0), lessThan(.1));
    expect(off(DateTime.utc(2027, 1, 22, 12, 17), 180), lessThan(.1));
    expect(Moon.lit(DateTime.utc(2027, 1, 22, 12, 17)), greaterThan(.998));
  });

  for (final c in cities) {
    test('${c.name}: the night, and the crescent of Ramadan', () {
      final loc = tz.getLocation(c.zone);
      final t = table[c.id] as Map;
      final repo = PrayerRepository();
      final s = Settings(city: c);
      final day = repo.day(s, 2027, 1, 21), next = repo.day(s, 2027, 1, 22);
      final n = MoonNight.of(day.maghrib, next.sunrise, c.lat, c.lon);
      int m(DateTime? x) {
        final y = tz.TZDateTime.from(x!, loc);
        return y.hour * 60 + y.minute;
      }

      int min(Object? x) {
        final p = (x! as String).split(':');
        return int.parse(p[0]) * 60 + int.parse(p[1]);
      }

      final r = t['r'] as List;
      expect(m(n.rise), closeTo(min(r[0]), 2));
      // Near the top the moon hardly climbs, so the minute is less sharp.
      expect(m(n.highest), closeTo(min(r[1]), 8));
      expect(m(n.set), closeTo(min(r[2]), 2));

      final rows = t['cr'] as List;
      final first = ((rows[0] as List)[4] as num) > -.293;
      final want = (first ? rows[0] : rows[1]) as List;
      final x = Crescent.next(day.maghrib, c.lat, c.lon)!;
      final from = tz.TZDateTime.from(x.from, loc);
      expect((from.month, from.day), (2, first ? 7 : 8));
      expect(m(x.from), closeTo(min(want[0]), 2));
      expect(m(x.to), closeTo(min(want[1]), 3));
      expect(x.azimuth, closeTo((want[2] as num).toDouble(), 2));
      expect(x.q, closeTo((want[4] as num).toDouble(), .06));
    });
  }

  test('the shadow at Asr is one, and two, sticks longer than at noon', () {
    final repo = PrayerRepository();
    for (final c in cities) {
      final s = Settings(city: c);
      final d = repo.day(s, 2027, 1, 21);
      final late = repo.day(s.copyWith(laterAsr: true), 2027, 1, 21);
      double at(DateTime t) => Sun.shadow(t, c.lat, c.lon);
      final noon = [
        for (var i = -20; i < 20; i++) at(d.dhuhr.add(Duration(minutes: i))),
      ].reduce((a, b) => a < b ? a : b);
      expect(at(d.asr) - noon, closeTo(1, .05), reason: c.name);
      expect(at(late.asr) - noon, closeTo(2, .08), reason: c.name);
    }
  });
}
