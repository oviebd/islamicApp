import 'package:equatable/equatable.dart';
import 'package:timezone/timezone.dart' as tz;

import 'day_view.dart';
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
  for (var n = -1; n < 32 && out.length < limit + 24; n++) {
    final d = day(n), next = day(n + 1);
    final facts = DayFacts.of(d.date, s), after = DayFacts.of(next.date, s);
    void add(ReminderKind k, tz.TZDateTime at, String title, String body, String opens) {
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
    if (on('zikr')) {
      for (final (id, at) in [('morning', d.fajr), ('evening', d.asr)]) {
        final set = zikrSet(id);
        add(
          ReminderKind.quiet,
          at.add(const Duration(minutes: 20)),
          set.name,
          '${set.duas.length} short duas',
          '/count/$id',
        );
      }
    }
    if (on('evening-before')) {
      if (_tomorrow(after, next) case (final title, final body)?) {
        add(
          ReminderKind.quiet,
          d.maghrib.add(const Duration(minutes: 30)),
          title,
          body,
          after.isFastDay ? '/fasting' : '/today',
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
(String, String)? _tomorrow(DayFacts d, PrayerDay p) {
  final h = d.hijri, suhoor = 'Suhoor ends at ${hm(p.fajr)}.';
  const sighting = 'By the calendar. Follow the sighting where you live.';
  if (h.isEid) return ('Tomorrow is Eid', sighting);
  if (h.isRamadan && h.day == 1) return ('Ramadan starts tomorrow', sighting);
  if (h.isRamadan) return null;
  if (d.isFastDay) {
    if (h.day == 13) {
      return ('White Days start tomorrow', suhoor);
    }
    return ('Tomorrow: ${d.fastName} fast', suhoor);
  }
  if (d.isFriday) {
    return ('Tomorrow is Friday', 'Bathe, go early, more salawat.');
  }
  return null;
}
