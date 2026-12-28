import 'package:equatable/equatable.dart';
import 'package:timezone/timezone.dart' as tz;

import 'day_view.dart';
import 'own_amol.dart';
import 'prayer_repository.dart';
import 'settings.dart';
import 'zikr.dart';

enum ReminderKind { prayer, quiet, suhoor }

class Reminder extends Equatable {
  const Reminder(this.kind, this.at, this.title, this.body, this.opens);

  final ReminderKind kind;
  final tz.TZDateTime at;
  final String title, body;

  /// The screen a tap opens.
  final String opens;

  @override
  List<Object?> get props => [kind, at, title, body, opens];
}

/// The next reminders from [now], soonest first. A phone keeps at most 64 for
/// one app, so the list stops at [limit]; opening the app fills it up again.
List<Reminder> planReminders(
  DateTime now,
  Settings s,
  PrayerRepository repo, {
  int limit = 60,
}) {
  final out = <Reminder>[];
  final start = repo.inCity(s, now);
  PrayerDay day(int n) => repo.day(s, start.year, start.month, start.day + n);
  bool on(String id) => s.reminders.contains(id);

  // One day back, because a night belongs to the day before it.
  for (var n = -1; n < 45 && out.length < limit + 24; n++) {
    final d = day(n), next = day(n + 1);
    final facts = DayFacts.of(d.date, s), after = DayFacts.of(next.date, s);
    void add(
      ReminderKind k,
      tz.TZDateTime at,
      String title,
      String body,
      String opens,
    ) {
      if (at.isAfter(now)) out.add(Reminder(k, at, title, body, opens));
    }

    for (final p in Prayer.values) {
      if (!on(p.name)) continue;
      add(
        ReminderKind.prayer,
        d.of(p),
        '${p.label}, ${hm(d.of(p))}',
        p == Prayer.maghrib && facts.isFastDay
            ? 'Time to break your fast'
            : 'Prayer time in ${s.city.name}',
        '/today',
      );
    }
    for (final (id, at) in [
      ('morning', d.fajr.add(const Duration(minutes: 20))),
      ('evening', d.asr.add(const Duration(minutes: 20))),
      ('sleep', d.isha.add(const Duration(hours: 1))),
    ]) {
      if (!on(id)) continue;
      final set = zikrSet(id);
      add(
        ReminderKind.quiet,
        at,
        set.name,
        '${set.duas.length} short duas',
        '/count/$id',
      );
    }
    if (on('evening-before')) {
      if (eveningBefore(after, next, s) case final e?) {
        add(
          ReminderKind.quiet,
          d.maghrib.add(const Duration(minutes: 30)),
          e.title,
          e.body,
          e.opens,
        );
      }
    }
    if (facts.isFriday) {
      if (on('friday')) {
        add(
          ReminderKind.quiet,
          d.dhuhr.subtract(const Duration(hours: 2)),
          'Friday ghusl (full bath)',
          'Take a full bath (ghusl), wear perfume and go early. Dhuhr is at ${hm(d.dhuhr)}.',
          '/amol/friday',
        );
      }
      if (on('salawat')) {
        add(
          ReminderKind.quiet,
          d.sunrise.add(const Duration(minutes: 40)),
          'It is Friday',
          'Send more salawat today.',
          '/free',
        );
      }
      if (on('hour')) {
        add(
          ReminderKind.quiet,
          d.maghrib.subtract(const Duration(hours: 1)),
          'The hour of accepted dua',
          'Until Maghrib at ${hm(d.maghrib)}. Ask for what you need.',
          '/amol/hour',
        );
      }
    }
    if (!facts.resting) {
      final night = next.fajr.difference(d.maghrib);
      if (on('duha')) {
        add(
          ReminderKind.quiet,
          d.sunrise.add(const Duration(hours: 2)),
          'Duha',
          'Two rakahs, any time before Dhuhr at ${hm(d.dhuhr)}',
          '/voluntary',
        );
      }
      if (on('witr')) {
        add(
          ReminderKind.quiet,
          d.isha.add(const Duration(minutes: 30)),
          'Witr',
          'Before you sleep, or before Fajr at ${hm(next.fajr)}',
          '/voluntary',
        );
      }
      if (on('tahajjud')) {
        add(
          ReminderKind.quiet,
          d.maghrib.add(night * (2 / 3)),
          'The last third of the night',
          'Until Fajr at ${hm(next.fajr)}',
          '/voluntary',
        );
      }
    }
    // Their own words stay off the lock screen, apart from the name.
    if (!facts.resting) {
      for (final o in s.own) {
        if (!on(o.id) || !s.mine.contains(o.id) || !facts.has(o.id)) continue;
        final p = o.after;
        add(
          ReminderKind.quiet,
          p == null
              ? tz.TZDateTime(
                  d.date.location,
                  d.date.year,
                  d.date.month,
                  d.date.day,
                  o.at ~/ 60,
                  o.at % 60,
                )
              : d.of(p).add(const Duration(minutes: OwnAmol.afterMinutes)),
          o.name,
          'One of your own amols',
          '/today',
        );
      }
    }
    if (s.suhoorAlarm && after.isFastDay) {
      add(
        ReminderKind.suhoor,
        next.fajr.subtract(Duration(minutes: s.suhoorLead)),
        'Suhoor',
        'Fajr is at ${hm(next.fajr)}',
        '/fasting',
      );
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(limit).toList();
}

/// What to say the evening before [d], or nothing on an ordinary day.
({String title, String body, String opens})? eveningBefore(
  DayFacts d,
  PrayerDay p,
  Settings s,
) {
  final asked = s.days[dayKeyOf(p.date)];
  if (asked == false) return null;
  bool on(String id) => s.reminders.contains(id);
  final h = d.hijri;
  final suhoor = d.isFastDay ? 'Suhoor ends at ${hm(p.fajr)}.' : null;
  final opens = d.isFastDay ? '/fasting' : '/today';
  const sighting = 'By the calendar. Follow the sighting where you live.';

  if (h.isEid) {
    return (title: 'Tomorrow is Eid', body: sighting, opens: '/today');
  }
  if (h.isRamadan && h.day == 1) {
    return (
      title: 'Ramadan starts tomorrow',
      body: sighting,
      opens: '/fasting',
    );
  }
  if (h.isRamadan) {
    if (h.day < 21 || h.day.isEven || !on('ten')) return null;
    return (
      title:
          'Tonight is the night of the ${h.day}${h.day == 21
              ? 'st'
              : h.day == 23
              ? 'rd'
              : 'th'}',
      body: 'An odd night of the last ten. Pray, and ask Allah to forgive you.',
      opens: '/amol/ten',
    );
  }
  if (h.month == 12 && on('arafah')) {
    if (h.day == 8) {
      return (
        title: 'The Day of Arafah is in two days',
        body: 'Fast it, if you are not on Hajj.',
        opens: '/amol/arafah',
      );
    }
    if (h.isArafah) {
      return (
        title: 'Tomorrow is the Day of Arafah',
        body: suhoor ?? 'Fast it, if you are not on Hajj.',
        opens: '/amol/arafah',
      );
    }
  }
  if (h.month == 12 && h.day == 1 && on('dhul')) {
    return (
      title: 'The first ten days of Dhul Hijjah start tomorrow',
      body: 'Good deeds on these days are better than on any others.',
      opens: '/amol/dhul',
    );
  }
  if (h.isAshura && on('ashura')) {
    return (
      title: h.day == 10
          ? 'Tomorrow is Ashura'
          : 'Tomorrow is the day before Ashura',
      body: suhoor ?? 'Fast both days, the 9th and the 10th.',
      opens: '/amol/ashura',
    );
  }
  if (h.month == 8 && h.day == 1 && on('shaban')) {
    return (
      title: 'Sha’ban starts tomorrow',
      body: 'Fast often in the month before Ramadan.',
      opens: '/amol/shaban',
    );
  }
  if (h.month == 10 && h.day == 2 && on('shawwal')) {
    return (
      title: 'Six fasts of Shawwal',
      body: 'From tomorrow, any six days of the month.',
      opens: '/amol/shawwal',
    );
  }
  if (d.isFastDay && d.fastReasons.any(on)) {
    return (
      title: h.day == 13 && d.isWhiteDay
          ? 'White Days start tomorrow'
          : 'Tomorrow: ${d.fastName} fast',
      body: suhoor!,
      opens: opens,
    );
  }
  // Nobody picks the White Days, so everyone hears of them, once.
  if (h.day == 13 && d.isWhiteDay && !d.resting && on('white-days')) {
    return (
      title: 'White Days start tomorrow',
      body: 'The 13th, 14th and 15th of ${h.monthName}.',
      opens: '/amol/white-days',
    );
  }
  if (d.isFriday && (on('friday') || asked == true)) {
    return (
      title: 'Tomorrow is Friday',
      body: 'Take ghusl, go early and send more salawat.',
      opens: opens,
    );
  }
  if (asked == true) {
    return (
      title: 'Tomorrow is ${longDate(p.date)}',
      body:
          suhoor ??
          'You asked to hear about this day. ${h.day} ${h.monthName}.',
      opens: '/day/${dayKeyOf(p.date)}',
    );
  }
  return null;
}
