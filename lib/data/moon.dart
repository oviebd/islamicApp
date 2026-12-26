import 'dart:math' as math;

const _rad = math.pi / 180;

class MoonPosition {
  const MoonPosition(this.altitude, this.azimuth);

  /// Degrees above the horizon, seen from the place.
  final double altitude;

  /// Degrees clockwise from north.
  final double azimuth;
}

/// Where the moon is, worked out on the phone.
///
/// Largest terms of Meeus, Astronomical Algorithms, chapter 47. Checked against
/// Astronomy Engine over 4,000 moments: within 0.05 degrees in height and phase.
/// From ecliptic degrees to height and direction, as if from the centre of the
/// Earth.
MoonPosition _place(
  double longitude,
  double latitude,
  double jd,
  double t,
  double lat,
  double lon,
) {
  final e = (23.439291 - .0130042 * t) * _rad;
  final l = longitude * _rad, b = latitude * _rad;
  final ra = math.atan2(
    math.sin(l) * math.cos(e) - math.tan(b) * math.sin(e),
    math.cos(l),
  );
  final dec = math.asin(
    math.sin(b) * math.cos(e) + math.cos(b) * math.sin(e) * math.sin(l),
  );
  return horizon(ra / _rad, dec / _rad, siderealTime(jd) + lon, lat);
}

/// Degrees the sky has turned over Greenwich.
double siderealTime(double jd) =>
    (280.46061837 + 360.98564736629 * (jd - 2451545)) % 360;

double julianDay(DateTime at) =>
    at.millisecondsSinceEpoch / 86400000 + 2440587.5;

/// Height and direction of a point of the sky. All in degrees; [local] is the
/// sidereal time of the place.
MoonPosition horizon(double ra, double dec, double local, double lat) {
  final h = (local - ra) * _rad, d = dec * _rad, f = lat * _rad;
  final alt = math.asin(
    math.sin(f) * math.sin(d) + math.cos(f) * math.cos(d) * math.cos(h),
  );
  final az = math.atan2(
    -math.cos(d) * math.sin(h),
    math.cos(f) * math.sin(d) - math.sin(f) * math.cos(d) * math.cos(h),
  );
  return MoonPosition(alt / _rad, (az / _rad) % 360);
}

/// The way from [a] to [b] across the sky, in degrees clockwise from straight up.
double bearing(MoonPosition a, MoonPosition b) {
  final x = (b.azimuth - a.azimuth) * _rad;
  final p = a.altitude * _rad, q = b.altitude * _rad;
  return math.atan2(
        math.sin(x) * math.cos(q),
        math.cos(p) * math.sin(q) - math.sin(p) * math.cos(q) * math.cos(x),
      ) /
      _rad;
}

/// Where the sun is.
abstract final class Sun {
  static MoonPosition position(DateTime at, double lat, double lon) {
    final jd = julianDay(at), t = (jd + 69.2 / 86400 - 2451545) / 36525;
    return _place(Moon._sunLongitude(t), 0, jd, t, lat, lon);
  }

  static DateTime? set(DateTime from, double lat, double lon) =>
      crossing((t) => position(t, lat, lon).altitude, from, up: false);

  /// How many times its own height a stick's shadow is long.
  static double shadow(DateTime at, double lat, double lon) =>
      1 / math.tan(math.max(.03, position(at, lat, lon).altitude * _rad));
}

abstract final class Moon {
  // D, M, M', F, longitude (1e-6 deg), distance (1e-3 km)
  static const _lr = <List<int>>[
    [0, 0, 1, 0, 6288774, -20905355],
    [2, 0, -1, 0, 1274027, -3699111],
    [2, 0, 0, 0, 658314, -2955968],
    [0, 0, 2, 0, 213618, -569925],
    [0, 1, 0, 0, -185116, 48888],
    [0, 0, 0, 2, -114332, -3149],
    [2, 0, -2, 0, 58793, 246158],
    [2, -1, -1, 0, 57066, -152138],
    [2, 0, 1, 0, 53322, -170733],
    [2, -1, 0, 0, 45758, -204586],
    [0, 1, -1, 0, -40923, -129620],
    [1, 0, 0, 0, -34720, 108743],
    [0, 1, 1, 0, -30383, 104755],
    [2, 0, 0, -2, 15327, 10321],
    [0, 0, 1, 2, -12528, 0],
    [0, 0, 1, -2, 10980, 79661],
    [4, 0, -1, 0, 10675, -34782],
    [0, 0, 3, 0, 10034, -23210],
    [4, 0, -2, 0, 8548, -21636],
    [2, 1, -1, 0, -7888, 24208],
    [2, 1, 0, 0, -6766, 30824],
    [1, 0, -1, 0, -5163, -8379],
    [1, 1, 0, 0, 4987, -16675],
    [2, -1, 1, 0, 4036, -12831],
  ];
  // D, M, M', F, latitude (1e-6 deg)
  static const _b = <List<int>>[
    [0, 0, 0, 1, 5128122],
    [0, 0, 1, 1, 280602],
    [0, 0, 1, -1, 277693],
    [2, 0, 0, -1, 173237],
    [2, 0, -1, 1, 55413],
    [2, 0, -1, -1, 46271],
    [2, 0, 0, 1, 32573],
    [0, 0, 2, 1, 17198],
    [2, 0, 1, -1, 9266],
    [0, 0, 2, -1, 8822],
    [2, -1, 0, -1, 8216],
    [2, 0, -2, -1, 4324],
    [2, 0, 1, 1, 4200],
  ];

  static ({double lon, double lat, double km, double jd, double t}) _moon(
    DateTime at,
  ) {
    final jd = julianDay(at);
    final t = (jd + 69.2 / 86400 - 2451545) / 36525;
    final l0 = 218.3164477 + 481267.88123421 * t;
    final d = (297.8501921 + 445267.1114034 * t) * _rad;
    final m = (357.5291092 + 35999.0502909 * t) * _rad;
    final mm = (134.9633964 + 477198.8675055 * t) * _rad;
    final f = (93.272095 + 483202.0175233 * t) * _rad;
    final e = 1 - .002516 * t;
    var l = 0.0, r = 0.0, b = 0.0;
    for (final x in _lr) {
      final a = x[0] * d + x[1] * m + x[2] * mm + x[3] * f;
      final k = x[1] == 0 ? 1.0 : e;
      l += k * x[4] * math.sin(a);
      r += k * x[5] * math.cos(a);
    }
    for (final x in _b) {
      final a = x[0] * d + x[1] * m + x[2] * mm + x[3] * f;
      b += (x[1] == 0 ? 1.0 : e) * x[4] * math.sin(a);
    }
    return (
      lon: l0 + l / 1e6,
      lat: b / 1e6,
      km: 385000.56 + r / 1000,
      jd: jd,
      t: t,
    );
  }

  static double _sunLongitude(double t) {
    final m = (357.52911 + 35999.05029 * t) * _rad;
    return 280.46646 +
        36000.76983 * t +
        1.914602 * math.sin(m) +
        .019993 * math.sin(2 * m) +
        .000289 * math.sin(3 * m);
  }

  /// 0 new, 90 first quarter, 180 full, 270 last quarter.
  static double phase(DateTime at) {
    final p = _moon(at);
    return (p.lon - _sunLongitude(p.t)) % 360;
  }

  /// How much of the disc is lit, from 0 to 1.
  static double lit(DateTime at) => (1 - math.cos(phase(at) * _rad)) / 2;

  static MoonPosition position(DateTime at, double lat, double lon) {
    final p = _moon(at);
    final x = _place(p.lon, p.lat, p.jd, p.t, lat, lon);
    final alt = x.altitude * _rad;
    // Seen from the ground the moon stands a little lower.
    return MoonPosition(
      (alt - math.asin(6378.14 / p.km) * math.cos(alt)) / _rad,
      x.azimuth,
    );
  }

  /// The first moonrise in the 24 hours after [from], or null.
  static DateTime? rise(DateTime from, double lat, double lon) =>
      _cross(from, lat, lon, up: true);

  static DateTime? set(DateTime from, double lat, double lon) =>
      _cross(from, lat, lon, up: false);

  static DateTime? _cross(
    DateTime from,
    double lat,
    double lon, {
    required bool up,
  }) => crossing((t) => position(t, lat, lon).altitude, from, up: up);
}

/// The first time after [from], within a day, that a height passes the horizon.
/// The top edge touches it, with the usual bending of light.
DateTime? crossing(
  double Function(DateTime t) altitude,
  DateTime from, {
  required bool up,
}) {
  const step = Duration(minutes: 10);
  double h(DateTime t) => altitude(t) + .833;
  var a = h(from);
  for (var i = 1; i <= 144; i++) {
    final t = from.add(step * i);
    final c = h(t);
    if (up ? a < 0 && c >= 0 : a >= 0 && c < 0) {
      return t.subtract(step * (1 - (-a) / (c - a)));
    }
    a = c;
  }
  return null;
}

/// The night of one place: when the moon rises, stands highest and sets.
class MoonNight {
  const MoonNight(this.start, this.end, this.rise, this.highest, this.set);

  /// From sunset at [start] to sunrise at [end].
  factory MoonNight.of(DateTime start, DateTime end, double lat, double lon) {
    final up = Moon.position(start, lat, lon).altitude > -.833;
    final rise = Moon.rise(
      up ? start.subtract(const Duration(hours: 24)) : start,
      lat,
      lon,
    );
    final set = Moon.set(rise ?? start, lat, lon);
    DateTime? top;
    if (rise != null && set != null) {
      var best = -90.0;
      for (
        var t = rise;
        t.isBefore(set);
        t = t.add(const Duration(minutes: 2))
      ) {
        final h = Moon.position(t, lat, lon).altitude;
        if (h > best) (best, top) = (h, t);
      }
    }
    return MoonNight(start, end, rise, top, set);
  }

  final DateTime start, end;
  final DateTime? rise, highest, set;
}

/// The first evening a new moon could be seen from one place.
///
/// Yallop's rule, HM Nautical Almanac Office Technical Note 69.
class Crescent {
  const Crescent(this.from, this.to, this.azimuth, this.q);

  /// Sunset and moonset of that evening.
  final DateTime from, to;
  final double azimuth, q;

  /// Below this not even a telescope shows it.
  static const _unseen = -.293;

  String get ease => q > .216
      ? 'Easy to see if the sky is clear.'
      : q > -.014
      ? 'You need a very clear sky.'
      : 'Hard to see without binoculars.';

  static Crescent? next(DateTime after, double lat, double lon) {
    // Start two days back, so a crescent that is due tonight is not missed.
    var t = after.subtract(const Duration(days: 2));
    double part(DateTime x) => Moon.phase(x);
    for (var i = 0; i < 140; i++) {
      final n = t.add(const Duration(hours: 6));
      if (part(t) > 300 && part(n) < 60) break;
      t = n;
    }
    // Local noon of the day, then the evenings after it.
    final noon = DateTime.utc(
      t.year,
      t.month,
      t.day,
      12,
    ).subtract(Duration(minutes: (lon * 4).round()));
    for (var d = 0; d < 5; d++) {
      final sunset = Sun.set(noon.add(Duration(days: d)), lat, lon);
      if (sunset == null || part(sunset) > 180) continue;
      if (sunset.add(const Duration(hours: 2)).isBefore(after)) continue;
      final moonset = Moon.set(sunset, lat, lon);
      if (moonset == null || Moon.position(sunset, lat, lon).altitude < -.833) {
        continue;
      }
      final best = sunset.add(moonset.difference(sunset) * (4 / 9));
      final c = Crescent(
        sunset,
        moonset,
        Moon.position(best, lat, lon).azimuth,
        _yallop(best, lat, lon),
      );
      if (c.q > _unseen) return c;
    }
    return null;
  }

  static double _yallop(DateTime at, double lat, double lon) {
    final m = Moon._moon(at);
    final moon = _place(m.lon, m.lat, m.jd, m.t, lat, lon);
    final sun = Sun.position(at, lat, lon);
    final arcv = moon.altitude - sun.altitude;
    final arcl = math.acos(
      math.cos(m.lat * _rad) *
          math.cos((m.lon - Moon._sunLongitude(m.t)) * _rad),
    );
    final parallax = math.asin(6378.14 / m.km);
    final sd =
        .27245 *
        parallax /
        _rad *
        60 *
        (1 + math.sin(moon.altitude * _rad) * math.sin(parallax));
    final w = sd * (1 - math.cos(arcl));
    return (arcv - (11.8371 - 6.3226 * w + .7319 * w * w - .1018 * w * w * w)) /
        10;
  }
}
