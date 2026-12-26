import 'package:adhan/adhan.dart' as adhan;
import 'package:equatable/equatable.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'settings.dart';

/// One day of prayer times, in the time zone of the city.
class PrayerDay extends Equatable {
  const PrayerDay({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    this.borrowed = false,
  });

  /// Midnight at the start of the day.
  final tz.TZDateTime date;
  final tz.TZDateTime fajr, sunrise, dhuhr, asr, maghrib, isha;

  /// In the far north and south the sun may not rise or set. The times then come
  /// from the closest latitude where it does.
  final bool borrowed;

  tz.TZDateTime of(Prayer p) => switch (p) {
    Prayer.fajr => fajr,
    Prayer.dhuhr => dhuhr,
    Prayer.asr => asr,
    Prayer.maghrib => maghrib,
    Prayer.isha => isha,
  };

  @override
  List<Object?> get props => [
    date,
    fajr,
    sunrise,
    dhuhr,
    asr,
    maghrib,
    isha,
    borrowed,
  ];
}

/// Works out prayer times on the phone. No internet is needed.
class PrayerRepository {
  PrayerRepository() {
    if (!_ready) {
      tzdata.initializeTimeZones();
      _ready = true;
    }
  }

  static bool _ready = false;

  tz.Location zone(Settings s) => tz.getLocation(s.city.zone);

  tz.TZDateTime inCity(Settings s, DateTime t) =>
      tz.TZDateTime.from(t, zone(s));

  PrayerDay day(Settings s, int y, int m, int d, {bool adjusted = true}) {
    final loc = zone(s);
    final date = tz.TZDateTime(loc, y, m, d);
    final params = _method(s.method).getParameters()
      ..madhab = s.laterAsr ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
    var lat = s.city.lat;
    adhan.PrayerTimes? on(DateTime day) {
      try {
        final p = adhan.PrayerTimes(
          adhan.Coordinates(lat, s.city.lon),
          adhan.DateComponents(day.year, day.month, day.day),
          params,
          utcOffset: Duration.zero,
        );
        final ordered =
            p.fajr.isBefore(p.sunrise) &&
            p.sunrise.isBefore(p.dhuhr) &&
            p.dhuhr.isBefore(p.asr) &&
            p.asr.isBefore(p.maghrib) &&
            p.maghrib.isBefore(p.isha);
        return ordered ? p : null;
      } on Object {
        // The library cannot work out a sunrise that does not happen.
        return null;
      }
    }

    int daysOff(adhan.PrayerTimes p) {
      final n = tz.TZDateTime.from(_utc(p.dhuhr), loc);
      return DateTime.utc(
        n.year,
        n.month,
        n.day,
      ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    }

    var shift = Duration.zero;
    adhan.PrayerTimes find() {
      final utc = DateTime.utc(y, m, d);
      while (true) {
        final p = on(utc);
        if (p != null) {
          // Beside the date line, noon can fall on the day before or after.
          final off = daysOff(p);
          if (off == 0) return p;
          final q = on(utc.subtract(Duration(days: off)));
          if (q != null && daysOff(q) == 0) return q;
          // Once in a while neither day lands on this date. Noon moves by
          // seconds a day, so a shift of whole days is close enough.
          shift = Duration(days: -off);
          return p;
        }
        lat -= .5 * lat.sign;
      }
    }

    final p = find();
    tz.TZDateTime at(DateTime u, [int minutes = 0]) => tz.TZDateTime.from(
      _utc(u).add(shift + Duration(minutes: minutes)),
      loc,
    );
    int a(Prayer x) => adjusted ? s.adjustOf(x) : 0;
    return PrayerDay(
      date: date,
      fajr: at(p.fajr, a(Prayer.fajr)),
      sunrise: at(p.sunrise),
      dhuhr: at(p.dhuhr, a(Prayer.dhuhr)),
      asr: at(p.asr, a(Prayer.asr)),
      maghrib: at(p.maghrib, a(Prayer.maghrib)),
      isha: at(p.isha, a(Prayer.isha)),
      borrowed: lat != s.city.lat,
    );
  }

  static DateTime _utc(DateTime u) =>
      DateTime.utc(u.year, u.month, u.day, u.hour, u.minute);

  static adhan.CalculationMethod _method(Method m) => switch (m) {
    Method.moonsighting => adhan.CalculationMethod.moon_sighting_committee,
    Method.worldLeague => adhan.CalculationMethod.muslim_world_league,
    Method.northAmerica => adhan.CalculationMethod.north_america,
    Method.egypt => adhan.CalculationMethod.egyptian,
    Method.karachi => adhan.CalculationMethod.karachi,
    Method.ummAlQura => adhan.CalculationMethod.umm_al_qura,
  };
}
