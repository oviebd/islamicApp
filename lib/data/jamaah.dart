import 'package:equatable/equatable.dart';
import 'package:timezone/timezone.dart' as tz;

import 'prayer_repository.dart';
import 'settings.dart';
import '../l10n/l10n.dart';

/// The congregations of a mosque. Jumuah has a time of its own.
enum Gathering {
  fajr(Prayer.fajr),
  dhuhr(Prayer.dhuhr),
  jumuah(Prayer.dhuhr),
  asr(Prayer.asr),
  maghrib(Prayer.maghrib),
  isha(Prayer.isha);

  const Gathering(this.prayer);

  String get label => this == jumuah ? tr.jumuah : prayer.label;

  /// The prayer in whose time it is held.
  final Prayer prayer;

  /// The name of its switch in [Settings.reminders].
  String get reminder => 'jamaah-$name';

  /// On Friday Jumuah takes the place of Dhuhr.
  bool isOn(int weekday) => switch (this) {
    dhuhr => weekday != DateTime.friday,
    jumuah => weekday == DateTime.friday,
    _ => true,
  };
}

/// When a mosque starts: some minutes after the adhan, or at a fixed time.
class Jamaah extends Equatable {
  const Jamaah.after(this.minutes) : fixed = false;

  /// [minutes] from midnight.
  const Jamaah.at(this.minutes) : fixed = true;

  final int minutes;
  final bool fixed;

  static const step = 5, longest = 60;

  /// A place to start from, never shown as the time of a real mosque.
  static Jamaah suggest(Gathering g, DateTime adhan, {required bool fixed}) {
    final after = switch (g) {
      Gathering.fajr => 20,
      Gathering.maghrib => 5,
      _ => 15,
    };
    if (!fixed) return Jamaah.after(after);
    final m = adhan.hour * 60 + adhan.minute + after;
    return Jamaah.at((m / step).ceil() * step % (24 * 60));
  }

  Jamaah moved(int by) => fixed
      ? Jamaah.at((minutes + by) % (24 * 60))
      : Jamaah.after((minutes + by).clamp(0, longest));

  /// The start on day [d], or null when a fixed time falls outside the time of
  /// the prayer, which moves with the seasons. [nextFajr] ends the night.
  tz.TZDateTime? on(PrayerDay d, Prayer p, tz.TZDateTime nextFajr) {
    final adhan = d.of(p);
    if (!fixed) return adhan.add(Duration(minutes: minutes));
    tz.TZDateTime clock(int day) => tz.TZDateTime(
      d.date.location,
      d.date.year,
      d.date.month,
      d.date.day + day,
      minutes ~/ 60,
      minutes % 60,
    );
    var at = clock(0);
    // In summer Isha can be prayed after midnight.
    if (p == Prayer.isha && at.isBefore(adhan)) at = clock(1);
    final end = switch (p) {
      Prayer.fajr => d.sunrise,
      Prayer.dhuhr => d.asr,
      Prayer.asr => d.maghrib,
      Prayer.maghrib => d.isha,
      Prayer.isha => nextFajr,
    };
    return at.isBefore(adhan) || !at.isBefore(end) ? null : at;
  }

  Map<String, int> toJson() => {fixed ? 'at' : 'after': minutes};

  static Jamaah? _fromJson(Object? j) => switch (j) {
    {'after': final int m} when m >= 0 && m <= longest => Jamaah.after(m),
    {'at': final int m} when m >= 0 && m < 24 * 60 => Jamaah.at(m),
    _ => null,
  };

  /// Before a time could be left unset, every prayer had a number that the app
  /// had made up. Only a number the person changed is kept.
  static const _madeUp = {
    'fajr': 20,
    'dhuhr': 15,
    'asr': 15,
    'maghrib': 5,
    'isha': 15,
  };

  static Map<Gathering, Jamaah> mapFromJson(Object? j) => {
    if (j is Map)
      for (final g in Gathering.values)
        if (j[g.name] case final v?)
          g: ?(v is int
              ? (v == _madeUp[g.name] ? null : _fromJson({'after': v}))
              : _fromJson(v)),
  };

  @override
  List<Object?> get props => [minutes, fixed];
}
