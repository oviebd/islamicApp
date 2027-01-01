import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:timezone/timezone.dart' as tz;

import 'amols.dart';
import 'clock_text.dart';
import 'hijri_date.dart';
import 'moon.dart';
import 'prayer_repository.dart';
import 'settings.dart';
import 'waits.dart';
import '../l10n/l10n.dart';

List<String> get weekdays => [
  tr.monday,
  tr.tuesday,
  tr.wednesday,
  tr.thursday,
  tr.friday,
  tr.saturday,
  tr.sunday,
];
List<String> get monthNames => [
  tr.january,
  tr.february,
  tr.march,
  tr.april,
  tr.may,
  tr.june,
  tr.july,
  tr.august,
  tr.september,
  tr.october,
  tr.november,
  tr.december,
];

/// "4:33 PM". Every time the app writes goes through here.
String hm(DateTime t) => clock12(t.hour, t.minute);

/// "1h 28m" or "43 min". A started minute counts as a whole one.
String countdown(Duration d) {
  final m = d.isNegative ? 0 : (d.inSeconds / 60).ceil();
  if (m < 60) return tr.minutes(digits(m));
  return tr.hoursMinutes(
    digits(m ~/ 60),
    digits((m % 60).toString().padLeft(2, '0')),
  );
}

String dayKeyOf(DateTime d) => d.toIso8601String().substring(0, 10);

/// What is special about one day of daylight.
class DayFacts extends Equatable {
  const DayFacts(
    this.weekday,
    this.hijri, {
    this.fasts = const {},
    this.own = const {},
    this.tonight,
    this.resting = false,
    this.why = '',
  });

  factory DayFacts.of(DateTime date, Settings s) => DayFacts(
    date.weekday,
    HijriDate.of(date.year, date.month, date.day, shift: s.hijriShift),
    fasts: {
      for (final id in s.mine)
        if (s.amol(id).kind == AmolKind.fast) id,
    },
    own: {for (final o in s.own) o.id: o.days},
    tonight: HijriDate.of(
      date.year,
      date.month,
      date.day + 1,
      shift: s.hijriShift,
    ),
    resting: s.pause?.covers(dayKeyOf(date)) ?? false,
    why: s.pause?.covers(dayKeyOf(date)) ?? false ? s.pause!.why : '',
  );

  /// 1 is Monday.
  final int weekday;
  final HijriDate hijri;

  /// The Hijri day that begins at Maghrib of this day.
  final HijriDate? tonight;

  /// The fasting amols this person has chosen.
  final Set<String> fasts;

  /// The weekdays of each amol the person wrote.
  final Map<String, Set<int>> own;

  /// Inside a pause: voluntary deeds step back. Ramadan stays, except for a
  /// period, when there is no fasting.
  final bool resting;

  /// The reason given for the pause, or nothing.
  final String why;

  bool get _noRamadanFast => why == 'Period';

  /// Whether this amol steps back on this day.
  bool rests(Amol a) =>
      resting && !a.staysInPause && !(a.id == 'ramadan' && !_noRamadanFast);

  /// What to say about missed days, in a pause during Ramadan.
  String? get makeUp => resting && hijri.isRamadan ? Pause.makeUp(why) : null;

  bool get isWhiteDay => hijri.isWhiteDay;
  bool get isMondayOrThursday => weekday == 1 || weekday == 4;
  bool get isFriday => weekday == 5;

  // Someone who fasts through the year is told of the great days as well.
  // Anyone else sees them, and no fast is planned for them.
  bool get _regular => fasts.contains('fasting');

  /// Why this person would fast on this day, by amol. Sha’ban and the six of
  /// Shawwal have no fixed days, so they never decide it.
  List<String> get fastReasons => [
    if (!hijri.noFasting)
      if (hijri.isRamadan) ...[
        if (!_noRamadanFast) 'ramadan',
      ] else if (!resting) ...[
        if (_regular && isMondayOrThursday) 'fasting',
        if (_regular && isWhiteDay) 'white-days',
        if (_regular && hijri.isAshura) 'ashura',
        if (_regular && hijri.isArafah) 'arafah',
      ],
  ];

  /// A day this person is likely to fast.
  bool get isFastDay => fastReasons.isNotEmpty;

  /// "Thursday and White Day", or nothing when no fast is planned.
  String? get fastName {
    final why = fastReasons;
    if (why.isEmpty) return null;
    if (why.length == 1 && why.first == 'white-days') {
      return '$whiteDayName ${tr.whiteDay}';
    }
    return [
      for (final id in why)
        switch (id) {
          'ramadan' => tr.ramadanDay(digits(hijri.day)),
          'fasting' => weekdays[weekday - 1],
          'white-days' => tr.whiteDay,
          'ashura' => hijri.day == 10 ? tr.ashura : tr.ninthMuharram,
          _ => tr.dayOfArafahLower,
        },
    ].reduce(tr.andJoin);
  }

  String get whiteDayName =>
      {13: tr.first, 14: tr.second, 15: tr.third}[hijri.day] ?? '';

  /// Whether an amol belongs to this day.
  bool has(String id) {
    if (own[id] case final d?) return d.contains(weekday);
    final a = findAmol(id);
    if (a == null) return true;
    if (a.dates.isNotEmpty) {
      return a.fallsOn(a.night ? tonight ?? hijri : hijri);
    }
    if (a.kind == AmolKind.fast && (hijri.noFasting || hijri.isRamadan)) {
      return false;
    }
    return a.days.isEmpty || a.days.contains(weekday);
  }

  /// What shows by itself on this day, the rarest first. One fast is shown
  /// once: a fixed day of fasting hides the months of fasting, and [mine]
  /// already has it when Monday or Thursday is on the list.
  List<Amol> byItself(List<String> mine) {
    final all = [
      for (final a in amolsOn(hijri))
        if (!a.night) a,
      if (tonight case final n?)
        for (final a in amolsOn(n))
          if (a.night) a,
      for (final a in amols)
        if (a.byItself && a.days.contains(weekday)) a,
    ];
    final weekly = mine.contains('fasting') && has('fasting');
    final fast = weekly
        ? null
        : all.where((a) => a.kind == AmolKind.fast).firstOrNull;
    return [
      for (final a in all)
        if (a.kind != AmolKind.note &&
            (a.kind != AmolKind.fast || a == fast) &&
            !rests(a))
          a,
    ]..sort((a, b) => max(a.span, 1).compareTo(max(b.span, 1)));
  }

  @override
  List<Object?> get props => [
    weekday,
    hijri,
    tonight,
    fasts,
    own,
    resting,
    why,
  ];
}

final _nextDays = <String, DateTime?>{};

/// The next day after [from] that an amol belongs to, within thirteen months.
DateTime? nextDayOf(String id, DateTime from, Settings s) =>
    _nextDays.putIfAbsent(
      '$id ${s.ownOf(id)?.days} ${dayKeyOf(from)} ${s.hijriShift}',
      () {
        for (var n = 1; n < 390; n++) {
          final d = DateTime.utc(from.year, from.month, from.day + n);
          if (DayFacts.of(d, s).has(id)) return d;
        }
        return null;
      },
    );

/// "Thursday 21 January".
String longDate(DateTime d) => tr.longDate(
  weekdays[d.weekday - 1],
  digits(d.day),
  monthNames[d.month - 1],
);

/// "Thursday 21 January 2027", where a date stands alone.
String fullDate(DateTime d) => tr.fullDate(longDate(d), digits(d.year));

enum EventKind { fajr, sunrise, dhuhr, asr, maghrib, isha }

class NextEvent extends Equatable {
  const NextEvent(this.kind, this.at, this.lead);

  final EventKind kind;
  final tz.TZDateTime at;

  /// "Iftar in", "Suhoor ends in" or "Asr in".
  final String lead;

  String get name => switch (kind) {
    EventKind.fajr => tr.fajr,
    EventKind.sunrise => tr.sunrise,
    EventKind.dhuhr => tr.dhuhr,
    EventKind.asr => tr.asr,
    EventKind.maghrib => tr.maghrib,
    EventKind.isha => tr.isha,
  };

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
        (EventKind.sunrise, today.sunrise, tr.sunriseIn),
        (EventKind.dhuhr, today.dhuhr, tr.dhuhrIn),
        (EventKind.asr, today.asr, tr.asrIn),
        (
          EventKind.maghrib,
          today.maghrib,
          facts.isFastDay ? tr.iftarIn : tr.maghribIn,
        ),
        (EventKind.isha, today.isha, tr.ishaIn),
        (
          EventKind.fajr,
          tomorrow.fajr,
          next.isFastDay ? tr.suhoorEndsIn : tr.fajrIn,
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
      isDaylight: !now.isBefore(today.sunrise) && now.isBefore(today.maghrib),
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

  /// The day whose suhoor and iftar matter now: this one until Maghrib, then
  /// the next.
  PrayerDay get fastDay => now.isBefore(today.maghrib) ? today : tomorrow;
  DayFacts get fastFacts => now.isBefore(today.maghrib) ? facts : tomorrowFacts;

  Duration get left => next.at.difference(now);

  /// The prayer whose time it is, or null between sunrise and Dhuhr.
  Prayer? get current =>
      latest == Prayer.fajr && !now.isBefore(today.sunrise) ? null : latest;

  /// The moment of waiting this minute is in, or null.
  Wait? get wait => waitAt(today, now);

  /// Duha is open from shortly after sunrise until shortly before noon.
  bool get isDuha =>
      !now.isBefore(today.sunrise.add(afterSunrise)) &&
      now.isBefore(today.dhuhr.subtract(beforeNoon));

  /// What to say while voluntary prayer waits, or null.
  String? get waitLine => switch (wait) {
    null => null,
    final w =>
      tr.waitLine(w.kind.says, hm(w.to)) +
          (w.kind == WaitKind.setting ? ' ${tr.waitLineAsr}' : ''),
  };

  /// Where the time of [p] ends on this to-do day. The schools differ on the
  /// end of Isha, so it has none here.
  tz.TZDateTime? endOf(Prayer p) => switch (p) {
    Prayer.fajr => today.sunrise,
    Prayer.dhuhr => today.asr,
    Prayer.asr => today.maghrib,
    Prayer.maghrib => today.isha,
    Prayer.isha => null,
  };

  /// On Friday, Jumuah is prayed in the time of Dhuhr.
  String nameOf(Prayer p) =>
      p == Prayer.dhuhr && facts.isFriday ? tr.jumuah : p.label;

  /// "Asr until 4:33 PM", "Isha time now" or, before noon, what Duha and the
  /// waiting moments leave to say.
  String get currentLine => switch (current) {
    null when isDuha => tr.duhaUntil(hm(today.dhuhr.subtract(beforeNoon))),
    null when wait != null => tr.voluntaryWaits,
    null => tr.noPrayerNow,
    final p => switch (endOf(p)) {
      null => tr.prayerTimeNow(nameOf(p)),
      final end => tr.prayerUntil(nameOf(p), hm(end)),
    },
  };

  /// The prayer whose time began last. It answers Fajr all morning, which is
  /// right for the dhikr after prayer. For the time of a prayer use [current].
  Prayer get latest => Prayer.values.lastWhere(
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
    String d(tz.TZDateTime t, [bool night = false]) {
      final day = weekdays[t.weekday - 1];
      return tr.dateLine(
        night ? tr.dayNight(day) : day,
        digits(t.day),
        monthNames[t.month - 1],
        digits(t.year),
      );
    }

    if (now.isBefore(today.maghrib)) return d(today.date);
    if (now.day == today.date.day) return d(today.date, true);
    return tr.beforeFajr(d(tomorrow.date));
  }

  String get moonLine {
    if (moonAltitude > .5) return tr.moonUp(digits(moonAltitude.round()));
    final r = moonrise;
    if (r != null && now.isBefore(r)) return tr.moonrise(hm(r));
    if (r != null && now.difference(r).inMinutes < 30) return tr.moonRising;
    return tr.moonSet;
  }

  @override
  List<Object?> get props => [now, today, tomorrow, facts, tomorrowFacts];
}
