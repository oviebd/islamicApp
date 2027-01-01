import 'package:equatable/equatable.dart';
import 'package:timezone/timezone.dart' as tz;

import 'amols.dart';
import 'day_view.dart';
import 'jamaah.dart';
import 'now.dart' show shortDhikr;
import 'own_amol.dart';
import 'prayer_repository.dart';
import 'settings.dart';
import 'waits.dart';
import 'zikr.dart';
import '../l10n/l10n.dart';
import '../l10n/content.dart';

/// [early] comes before a prayer, a sunrise or a congregation. [dhikr] is a
/// short one at no set hour, the first to go when the list is full.
enum ReminderKind { prayer, early, quiet, suhoor, dhikr }

/// The switch of the early reminder before a prayer, or before sunrise.
String earlyId(Prayer? p) => 'before-${p?.name ?? 'sunrise'}';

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

/// The next reminders from [now], soonest first. A phone keeps only so many for
/// one app, so the list stops at [limit]. The last one then asks to open the
/// app, which fills the list up again.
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

    final early = Duration(minutes: s.earlyLead);
    if (on(earlyId(null))) {
      add(
        ReminderKind.early,
        d.sunrise.subtract(early),
        tr.earlyTitle(tr.sunrise, digits(s.earlyLead)),
        tr.fajrEndsAt(hm(d.sunrise)),
        '/today',
      );
    }
    for (final p in Prayer.values) {
      final at = d.of(p);
      final g = Gathering.values.firstWhere(
        (g) => g.prayer == p && g.isOn(d.date.weekday),
      );
      final start = on(g.reminder) ? s.jamaah[g]?.on(d, p, next.fajr) : null;
      final call = start?.subtract(Duration(minutes: s.jamaahLead));
      final jamaah = g == Gathering.jumuah ? tr.jumuah : tr.gatheringJamaah;
      // Two reminders for one prayer within ten minutes are said as one.
      final joined =
          on(earlyId(p)) &&
          call != null &&
          call.difference(at.subtract(early)).inMinutes.abs() <= 10;
      // The same minute as the prayer itself: one line more, not one more
      // reminder.
      final withPrayer =
          !joined && on(p.name) && call != null && call.isAtSameMomentAs(at);

      if (on(earlyId(p))) {
        final first = at.subtract(early);
        final when = joined && call.isBefore(first) ? call : first;
        add(
          ReminderKind.early,
          when,
          joined
              ? tr.prayerAtJamaah(p.label, hm(at), jamaah, hm(start!))
              : tr.earlyTitle(p.label, digits(s.earlyLead)),
          joined
              ? tr.startsInMin(p.label, digits(at.difference(when).inMinutes))
              : switch (p) {
                  Prayer.fajr when facts.isFastDay => tr.suhoorEndsAtTime(
                    hm(at),
                  ),
                  Prayer.maghrib when facts.isFastDay => tr.iftarAt(hm(at)),
                  _ => tr.startsAt(hm(at)),
                },
          '/today',
        );
      }
      if (call != null && !joined && !withPrayer) {
        add(
          ReminderKind.early,
          call,
          g == Gathering.jumuah
              ? tr.earlyTitle(tr.jumuah, digits(s.jamaahLead))
              : tr.jamaahIn(p.label, digits(s.jamaahLead)),
          tr.startsAt(hm(start!)),
          '/today',
        );
      }
      if (on(p.name)) {
        final body = p == Prayer.maghrib && facts.isFastDay
            ? tr.breakFast
            : tr.prayerTimeIn(s.city.name.tx);
        add(
          ReminderKind.prayer,
          at,
          tr.prayerTitle(p.label, hm(at)),
          withPrayer
              ? tr.withJamaah(
                  body,
                  g == Gathering.jumuah ? tr.jumuah : tr.jamaahWord,
                  hm(start!),
                )
              : body,
          '/today',
        );
      }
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
        tr.localeName == 'bn' ? amolById(id).title : set.name,
        tr.shortDuas(digits(set.duas.length)),
        '/count/$id',
      );
    }
    // The dua of the moment, at the moments that come once in a while.
    if (on('special')) {
      if (facts.isFastDay) {
        add(
          ReminderKind.quiet,
          d.maghrib.add(const Duration(minutes: 1)),
          tr.duaAtIftar,
          tr.openRead,
          '/dua/iftar',
        );
      }
      if (facts.tonight case final n? when n.day == 1) {
        add(
          ReminderKind.quiet,
          d.maghrib.add(const Duration(minutes: 20)),
          tr.duaNewMoon,
          tr.forFirstEvening(n.monthName),
          '/dua/crescent',
        );
      }
      if (facts.tonight case final n? when n.isRamadan && n.day > 20) {
        add(
          ReminderKind.quiet,
          d.maghrib.add(const Duration(minutes: 45)),
          tr.duaQadr,
          tr.lastTenNight,
          '/dua/qadr',
        );
      }
    }
    // Between Duha and Isha, evenly apart, and never inside a waiting moment.
    if (s.dhikrTimes > 0) {
      final from = d.sunrise.add(afterSunrise);
      final step = d.isha.difference(from) ~/ (s.dhikrTimes + 1);
      final number =
          DateTime.utc(
            d.date.year,
            d.date.month,
            d.date.day,
          ).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay;
      for (var k = 1; k <= s.dhikrTimes; k++) {
        var at = from.add(step * k);
        at = waitAt(d, at)?.to ?? at;
        final a = amolById(
          shortDhikr[(number * s.dhikrTimes + k) % shortDhikr.length],
        );
        add(ReminderKind.dhikr, at, a.title, tr.anyTimeGood, '/amol/${a.id}');
      }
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
    // One note for all that a special day brings. What lasts a whole month is
    // told on its first day only, and the night has the evening before.
    if (on('special')) {
      final today = [
        for (final a in facts.byItself(s.mine))
          if (!a.night && (a.span < 28 || a.startsOn(facts.hijri))) a.title,
      ];
      if (today.isNotEmpty) {
        add(
          ReminderKind.quiet,
          d.sunrise.add(const Duration(minutes: 40)),
          tr.specialNoteTitle,
          today.length <= 3
              ? today.join(', ')
              : tr.andMore(today.take(2).join(', '), digits(today.length - 2)),
          '/today',
        );
      }
    }
    if (!facts.resting) {
      final night = next.fajr.difference(d.maghrib);
      if (on('ishraq')) {
        add(
          ReminderKind.quiet,
          d.sunrise.add(afterSunrise),
          tr.ishraqTitle,
          tr.sunIsUp,
          '/prayer/ishraq',
        );
      }
      if (on('rawatib')) {
        add(
          ReminderKind.quiet,
          d.fajr.add(const Duration(minutes: 5)),
          tr.rawatibTitle,
          tr.rawatibBody,
          '/voluntary?open=rawatib',
        );
      }
      final morning = d.sunrise.add(const Duration(hours: 2));
      if (on('duha') && waitAt(d, morning) == null) {
        add(
          ReminderKind.quiet,
          morning,
          tr.duhaName,
          tr.duhaBody(hm(d.dhuhr)),
          '/voluntary',
        );
      }
      if (on('witr')) {
        add(
          ReminderKind.quiet,
          d.isha.add(const Duration(minutes: 30)),
          tr.witr,
          tr.witrBody(hm(next.fajr)),
          '/voluntary',
        );
      }
      if (on('tahajjud')) {
        add(
          ReminderKind.quiet,
          d.maghrib.add(night * (2 / 3)),
          tr.lastThirdNight,
          tr.untilFajr(hm(next.fajr)),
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
          tr.ownReminder,
          '/today',
        );
      }
    }
    if (s.suhoorAlarm && after.isFastDay) {
      add(
        ReminderKind.suhoor,
        next.fajr.subtract(Duration(minutes: s.suhoorLead)),
        tr.suhoor,
        tr.fajrIsAt(hm(next.fajr)),
        '/fasting',
      );
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  if (out.length <= limit) return out;
  final kept = _fit(out, limit - 1, now);
  return kept..add(
    Reminder(
      ReminderKind.quiet,
      kept.last.at.add(const Duration(minutes: 1)),
      tr.keepComing,
      tr.endOfList,
      '/today',
    ),
  );
}

/// The first [room] of [all], which is in order of time. A short dhikr never
/// pushes a prayer off the list: it takes a free place, or in a full list the
/// place of a quiet reminder far ahead, and only in the next two days.
List<Reminder> _fit(List<Reminder> all, int room, DateTime now) {
  final kept = [
    for (final r in all)
      if (r.kind != ReminderKind.dhikr) r,
  ].take(room).toList();
  final dhikr = [
    for (final r in all)
      if (r.kind == ReminderKind.dhikr) r,
  ];
  final soon = now.add(const Duration(days: 2));
  final added = <Reminder>[];
  for (final r in dhikr) {
    if (kept.length + added.length < room) {
      added.add(r);
      continue;
    }
    if (r.at.isAfter(soon)) break;
    final far = kept.lastIndexWhere(
      (k) => k.kind == ReminderKind.quiet && k.at.isAfter(soon),
    );
    if (far < 0) break;
    kept.removeAt(far);
    added.add(r);
  }
  return [...kept, ...added]..sort((a, b) => a.at.compareTo(b.at));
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
  final suhoor = d.isFastDay ? '${tr.suhoorEndsAtTime(hm(p.fajr))}.' : null;
  final opens = d.isFastDay ? '/fasting' : '/today';

  if (h.isEid) {
    return (title: tr.tomorrowEid, body: tr.sighting, opens: '/today');
  }
  if (h.isRamadan && h.day == 1) {
    return (title: tr.ramadanTomorrow, body: tr.sighting, opens: '/fasting');
  }
  if (h.isRamadan) {
    if (h.day < 21 || h.day.isEven || !on('special')) return null;
    final n = digits(h.day);
    return (
      title: tr.nightOf(
        h.day == 21
            ? tr.ordSt(n)
            : h.day == 23
            ? tr.ordRd(n)
            : tr.ordTh(n),
      ),
      body: tr.oddNightBody,
      opens: '/amol/ten',
    );
  }
  if (h.month == 12 && on('special')) {
    if (h.day == 8) {
      return (
        title: tr.arafahTwoDays,
        body: tr.fastIfNotHajj,
        opens: '/amol/arafah',
      );
    }
    if (h.isArafah) {
      return (
        title: tr.arafahTomorrow,
        body: suhoor ?? tr.fastIfNotHajj,
        opens: '/amol/arafah',
      );
    }
  }
  if (h.month == 12 && h.day == 1 && on('special')) {
    return (title: tr.dhulStarts, body: tr.dhulBody, opens: '/amol/dhul');
  }
  if (h.isAshura && on('special')) {
    return (
      title: h.day == 10 ? tr.tomorrowAshura : tr.tomorrowBeforeAshura,
      body: suhoor ?? tr.fastBoth,
      opens: '/amol/ashura',
    );
  }
  if (h.month == 8 && h.day == 1 && on('special')) {
    return (title: tr.shabanStarts, body: tr.shabanBody, opens: '/amol/shaban');
  }
  if (h.month == 10 && h.day == 2 && on('special')) {
    return (
      title: tr.shawwalTitle,
      body: tr.shawwalBody,
      opens: '/amol/shawwal',
    );
  }
  // The weekly fast has its own switch, the great days share one.
  if (d.isFastDay &&
      d.fastReasons.any((id) => on(id == 'fasting' ? id : 'special'))) {
    return (
      title: h.day == 13 && d.isWhiteDay
          ? tr.whiteStart
          : tr.tomorrowFast(d.fastName!),
      body: suhoor!,
      opens: opens,
    );
  }
  // Nobody picks the White Days, so everyone hears of them, once.
  if (h.day == 13 && d.isWhiteDay && !d.resting && on('special')) {
    return (
      title: tr.whiteStart,
      body: tr.whiteStartBody(h.monthName),
      opens: '/amol/white-days',
    );
  }
  if (d.isFriday && (on('special') || asked == true)) {
    return (
      title: tr.tomorrowFriday,
      body: tr.tomorrowFridayBody,
      opens: opens,
    );
  }
  if (asked == true) {
    return (
      title: tr.tomorrowDate(longDate(p.date)),
      body: suhoor ?? tr.askedDay(tr.hijriDay(digits(h.day), h.monthName)),
      opens: '/day/${dayKeyOf(p.date)}',
    );
  }
  return null;
}
