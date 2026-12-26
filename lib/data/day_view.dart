import 'package:equatable/equatable.dart';
import 'package:timezone/timezone.dart' as tz;

import 'amols.dart';
import 'hijri_date.dart';
import 'moon.dart';
import 'prayer_repository.dart';
import 'settings.dart';

const weekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday', //
];
const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', //
  'September', 'October', 'November', 'December',
];

String hm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// "1h 28m" or "43 min". A started minute counts as a whole one.
String countdown(Duration d) {
  final m = d.isNegative ? 0 : (d.inSeconds / 60).ceil();
  if (m < 60) return '$m min';
  return '${m ~/ 60}h ${(m % 60).toString().padLeft(2, '0')}m';
}

String dayKeyOf(DateTime d) => d.toIso8601String().substring(0, 10);

/// What is special about one day of daylight.
class DayFacts extends Equatable {
  const DayFacts(
    this.weekday,
    this.hijri, {
    required this.wantsFasts,
    this.resting = false,
  });

  factory DayFacts.of(DateTime date, Settings s) => DayFacts(
    date.weekday,
    HijriDate.of(date.year, date.month, date.day, shift: s.hijriShift),
    wantsFasts: s.three.any((id) => amolById(id).kind == AmolKind.fast),
    resting: s.pause?.covers(dayKeyOf(date)) ?? false,
  );

  /// 1 is Monday.
  final int weekday;
  final HijriDate hijri;

  /// The person has chosen a fasting amol.
  final bool wantsFasts;

  /// Inside a pause: nothing to fast and nothing to miss.
  final bool resting;

  bool get isWhiteDay => hijri.isWhiteDay;
  bool get isMondayOrThursday => weekday == 1 || weekday == 4;
  bool get isFriday => weekday == 5;

  /// A day this person is likely to fast.
  bool get isFastDay =>
      !resting &&
      !hijri.noFasting &&
      (hijri.isRamadan || (wantsFasts && (isWhiteDay || isMondayOrThursday)));

  /// "Thursday and White Day", or nothing when no fast is planned.
  String? get fastName {
    if (!isFastDay) return null;
    if (hijri.isRamadan) return 'Ramadan, day ${hijri.day}';
    final day = weekdays[weekday - 1];
    if (isWhiteDay) {
      return isMondayOrThursday ? '$day and White Day' : '$whiteDayName White Day';
    }
    return day;
  }

  String get whiteDayName =>
      const {13: 'First', 14: 'Second', 15: 'Third'}[hijri.day] ?? '';

  @override
  List<Object?> get props => [weekday, hijri, wantsFasts, resting];
}

enum EventKind { fajr, sunrise, dhuhr, asr, maghrib, isha }

class NextEvent extends Equatable {
  const NextEvent(this.kind, this.at, this.lead);

  final EventKind kind;
  final tz.TZDateTime at;

  /// "Iftar in", "Suhoor ends in" or "Asr in".
  final String lead;

  String get name =>
      kind.name[0].toUpperCase() + kind.name.substring(1);

  @override
  List<Object?> get props => [kind, at, lead];
}

/// Everything the screens need to know about this minute. Pure, so each rule can
/// be tested without a phone.
class DayView extends Equatable {
  const DayView._({
    required this.now,
    required this.today,
    required this.tomorrow,
    required this.facts,
    required this.tomorrowFacts,
    required this.hijri,
    required this.next,
    required this.isDaylight,
    required this.moonAltitude,
    required this.moonLit,
    required this.moonPhase,
    required this.moonrise,
  });

  factory DayView.at(DateTime instant, Settings s, PrayerRepository repo) {
    final now = repo.inCity(s, instant);
    PrayerDay dayOf(tz.TZDateTime d) => repo.day(s, d.year, d.month, d.day);
    tz.TZDateTime plus(tz.TZDateTime d, int n) =>
        tz.TZDateTime(d.location, d.year, d.month, d.day + n);

    // The to-do day turns at Fajr, so witr after midnight is still for tonight.
    var today = dayOf(now);
    if (now.isBefore(today.fajr)) today = dayOf(plus(today.date, -1));
    var tomorrow = dayOf(plus(today.date, 1));
    // On the shortest nights Fajr can come before midnight.
    if (!now.isBefore(tomorrow.fajr)) {
      today = tomorrow;
      tomorrow = dayOf(plus(today.date, 1));
    }

    final facts = DayFacts.of(today.date, s);
    final next = DayFacts.of(tomorrow.date, s);

    NextEvent event() {
      final e = [
        (EventKind.sunrise, today.sunrise, 'Sunrise in'),
        (EventKind.dhuhr, today.dhuhr, 'Dhuhr in'),
        (EventKind.asr, today.asr, 'Asr in'),
        (
          EventKind.maghrib,
          today.maghrib,
          facts.isFastDay ? 'Iftar in' : 'Maghrib in',
        ),
        (EventKind.isha, today.isha, 'Isha in'),
        (
          EventKind.fajr,
          tomorrow.fajr,
          next.isFastDay ? 'Suhoor ends in' : 'Fajr in',
        ),
      ].firstWhere((e) => now.isBefore(e.$2));
      return NextEvent(e.$1, e.$2, e.$3);
    }

    final moon = Moon.position(instant, s.city.lat, s.city.lon);
    final rise = Moon.rise(today.date, s.city.lat, s.city.lon);
    return DayView._(
      now: now,
      today: today,
      tomorrow: tomorrow,
      facts: facts,
      tomorrowFacts: next,
      // The Hijri day turns at Maghrib.
      hijri: now.isBefore(today.maghrib) ? facts.hijri : next.hijri,
      next: event(),
      isDaylight:
          !now.isBefore(today.sunrise) && now.isBefore(today.maghrib),
      moonAltitude: moon.altitude,
      moonLit: Moon.lit(instant),
      moonPhase: Moon.phase(instant),
      moonrise: rise == null ? null : repo.inCity(s, rise),
    );
  }

  final tz.TZDateTime now;
  final PrayerDay today, tomorrow;
  final DayFacts facts, tomorrowFacts;
  final HijriDate hijri;
  final NextEvent next;
  final bool isDaylight;
  final double moonAltitude, moonLit, moonPhase;
  final tz.TZDateTime? moonrise;

  Duration get left => next.at.difference(now);

  /// The prayer whose time began last.
  Prayer get latest =>
      Prayer.values.lastWhere(
        (p) => !now.isBefore(today.of(p)),
        orElse: () => Prayer.isha,
      );

  /// The zikr set for this hour.
  String get zikrNow => now.isBefore(today.asr)
      ? 'morning'
      : now.isBefore(today.isha)
      ? 'evening'
      : 'sleep';

  /// The name a set is counted and marked under. The set after prayer is new
  /// after each prayer, the others are once a day.
  String slotOf(String setId) =>
      setId == 'after' ? 'after-${latest.name}' : setId;

  /// Start of the last third of the night.
  tz.TZDateTime get lastThird {
    final night = tomorrow.fajr.difference(today.maghrib);
    return today.maghrib.add(night * (2 / 3));
  }

  /// A key for this to-do day, for example 2027-01-21.
  String get dayKey => dayKeyOf(today.date);

  String get dateLine {
    String d(tz.TZDateTime t, [String night = '']) =>
        '${weekdays[t.weekday - 1]}$night ${t.day} ${monthNames[t.month - 1]}';
    if (now.isBefore(today.maghrib)) return d(today.date);
    if (now.day == today.date.day) return d(today.date, ' night,');
    return 'Before Fajr, ${d(tomorrow.date)}';
  }

  String get moonLine {
    if (moonAltitude > .5) return 'Moon ${moonAltitude.round()}° up';
    final r = moonrise;
    if (r != null && now.isBefore(r)) return 'Moonrise ${hm(r)}';
    if (r != null && now.difference(r).inMinutes < 30) return 'Moon rising';
    return 'Moon has set';
  }

  @override
  List<Object?> get props => [now, today, tomorrow, facts, tomorrowFacts];
}
