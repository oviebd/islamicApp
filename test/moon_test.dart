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
}
