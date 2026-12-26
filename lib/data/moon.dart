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
    final jd = at.millisecondsSinceEpoch / 86400000 + 2440587.5;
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
    return (lon: l0 + l / 1e6, lat: b / 1e6, km: 385000.56 + r / 1000, jd: jd, t: t);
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
    final e = (23.439291 - .0130042 * p.t) * _rad;
    final l = p.lon * _rad, b = p.lat * _rad, f = lat * _rad;
    final ra = math.atan2(
      math.sin(l) * math.cos(e) - math.tan(b) * math.sin(e),
      math.cos(l),
    );
    final dec = math.asin(
      math.sin(b) * math.cos(e) + math.cos(b) * math.sin(e) * math.sin(l),
    );
    final sidereal = 280.46061837 + 360.98564736629 * (p.jd - 2451545);
    final h = (sidereal + lon) * _rad - ra;
    var alt = math.asin(
      math.sin(f) * math.sin(dec) + math.cos(f) * math.cos(dec) * math.cos(h),
    );
    final az = math.atan2(
      -math.cos(dec) * math.sin(h),
      math.cos(f) * math.sin(dec) - math.sin(f) * math.cos(dec) * math.cos(h),
    );
    alt -= math.asin(6378.14 / p.km) * math.cos(alt);
    return MoonPosition(alt / _rad, (az / _rad) % 360);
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
  }) {
    const step = Duration(minutes: 10);
    // The top edge touches the horizon, with the usual bending of light.
    double h(DateTime t) => position(t, lat, lon).altitude + .833;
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
}
