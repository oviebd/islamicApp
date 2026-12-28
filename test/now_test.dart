import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/now.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/reminders.dart';
import 'package:sunnah/data/settings.dart';

void main() {
  final repo = PrayerRepository();
  const s = Settings();

  test('every hour of many days has a prayer line and a dhikr', () {
    for (final (from, set) in [
      (DateTime.utc(2027, 1, 21), s), // Thursday, then Friday.
      (DateTime.utc(2027, 2, 20), s), // Ramadan.
      (DateTime.utc(2027, 3, 9), s), // Eid.
      (
        DateTime.utc(2027, 1, 21),
        s.copyWith(pause: () => const Pause(from: '2027-01-21', days: 3)),
      ),
    ]) {
      for (var h = 0; h < 48; h++) {
        final lines = nowFor(
          DayView.at(from.add(Duration(hours: h)), set, repo),
          set,
        );
        expect(lines.first.kind, NowKind.prayer);
        expect(lines.last.kind, NowKind.dhikr);
        expect(lines.length, lessThanOrEqualTo(3));
      }
    }
  });

  test('a set that was said gives way to a short dhikr', () {
    final v = DayView.at(DateTime.utc(2027, 1, 21, 15), s, repo);
    expect(nowFor(v, s).last.title, 'Evening dhikr');
    expect(nowFor(v, s, done: {'evening'}).last.sub, 'A short dhikr');
  });

  test('a short dhikr never pushes a prayer off a full list', () {
    final now = DateTime.utc(2027, 1, 21);
    final quiet = s.copyWith(reminders: s.reminders);
    List<Object> prayers(List<Reminder> p) => [
      for (final r in p)
        if (r.kind == ReminderKind.prayer) r.at,
    ];
    final without = planReminders(now, quiet, repo);
    final with3 = planReminders(now, quiet.copyWith(dhikrTimes: 3), repo);
    expect(with3.length, without.length);
    expect(with3.any((r) => r.kind == ReminderKind.dhikr), isTrue);
    expect(prayers(with3), prayers(without));
  });
}
