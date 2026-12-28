import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/cities.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/hijri_date.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/data/waits.dart';
import 'package:sunnah/features/today/today_screen.dart';

void main() {
  final repo = PrayerRepository();
  const s = Settings();
  // London keeps UTC in January.
  DayView at(int d, int h, int m, [Settings set = s]) =>
      DayView.at(DateTime.utc(2027, 1, d, h, m), set, repo);

  test('afternoon of a fasting day', () {
    final v = at(21, 15, 5);
    expect('${v.hijri}', '13 Sha’ban 1448');
    expect(v.dateLine, 'Thursday 21 January 2027');
    expect(v.next.lead, 'Iftar in');
    expect(countdown(v.left), '1h 28m');
    expect(hm(v.next.at), '4:33\u00A0PM');
    expect(hm(v.lastThird), '1:40\u00A0AM');
    expect(v.isDaylight, isTrue);
    expect(
      amolTitle('fasting', v, const Settings()),
      'Thursday and White Day fast',
    );
  });

  test('the Hijri day turns at Maghrib, the to-do day at Fajr', () {
    expect(at(21, 16, 32).hijri.day, 13);
    expect(at(21, 16, 33).hijri.day, 14);
    expect(at(21, 16, 33).isDaylight, isFalse);
    expect(at(21, 23, 50).dayKey, '2027-01-21');
    expect(at(22, 1, 30).dayKey, '2027-01-21');
    expect(at(22, 1, 30).dateLine, 'Before Fajr, Friday 22 January 2027');
    expect(at(22, 6, 14).dayKey, '2027-01-22');
  });

  test('evening: suhoor of the next White Day', () {
    final v = at(21, 20, 30);
    expect(v.dateLine, 'Thursday night, 21 January 2027');
    expect(v.next.lead, 'Suhoor ends in');
    expect(countdown(v.left), '9h 44m');
    expect(v.moonLine, 'Moon 45° up');
  });

  test('12-hour time at midnight, at noon and with one digit', () {
    String t(int h, int m) => hm(DateTime.utc(2027, 1, 21, h, m));
    expect(t(0, 5), '12:05\u00A0AM');
    expect(t(9, 0), '9:00\u00A0AM');
    expect(t(11, 59), '11:59\u00A0AM');
    expect(t(12, 0), '12:00\u00A0PM');
    expect(t(12, 17), '12:17\u00A0PM');
    expect(t(23, 59), '11:59\u00A0PM');
  });

  test('the current prayer turns with each time', () {
    // The to-do day of Thursday 21 January, whose Isha runs past midnight.
    final d = repo.day(s, 2027, 1, 21), t = repo.day(s, 2027, 1, 22);
    const min = Duration(minutes: 1);
    Prayer? on(DateTime x) => DayView.at(x, s, repo).current;
    for (final (at, before, after) in [
      (d.fajr, Prayer.isha, Prayer.fajr),
      (d.sunrise, Prayer.fajr, null),
      (d.dhuhr, null, Prayer.dhuhr),
      (d.asr, Prayer.dhuhr, Prayer.asr),
      (d.maghrib, Prayer.asr, Prayer.maghrib),
      (d.isha, Prayer.maghrib, Prayer.isha),
      (t.fajr, Prayer.isha, Prayer.fajr),
    ]) {
      expect(on(at.subtract(min)), before, reason: '$at');
      expect(on(at), after, reason: '$at');
      expect(on(at.add(min)), after, reason: '$at');
    }
    expect(at(22, 1, 30).current, Prayer.isha);
    // The dhikr after prayer still belong to Fajr in the morning.
    expect(at(21, 10, 0).latest, Prayer.fajr);
  });

  test('the line for the current prayer', () {
    expect(at(21, 15, 5).currentLine, 'Asr until 4:33\u00A0PM');
    expect(at(21, 10, 0).currentLine, 'Duha (chasht) until 12:07\u00A0PM');
    expect(at(21, 8, 0).currentLine, 'Voluntary prayer waits');
    expect(at(21, 20, 30).currentLine, 'Isha time now');
    expect(at(21, 13, 0).currentLine, startsWith('Dhuhr until'));
    expect(at(22, 13, 0).currentLine, startsWith('Jumuah until'));
  });

  test('voluntary prayer waits at sunrise, noon and sunset', () {
    final d = repo.day(s, 2027, 1, 21);
    const min = Duration(minutes: 1);
    DayView on(DateTime t) => DayView.at(t, s, repo);
    for (final (kind, from, to) in [
      (WaitKind.rising, d.sunrise, d.sunrise.add(afterSunrise)),
      (WaitKind.highest, d.dhuhr.subtract(beforeNoon), d.dhuhr),
      (WaitKind.setting, d.maghrib.subtract(beforeSunset), d.maghrib),
    ]) {
      expect(on(from.subtract(min)).wait, isNull, reason: '$kind');
      expect(on(from).wait?.kind, kind);
      expect(on(to.subtract(min)).wait?.kind, kind);
      expect(on(to).wait, isNull, reason: '$kind');
    }
    expect(on(d.sunrise).isDuha, isFalse);
    expect(on(d.sunrise.add(afterSunrise)).isDuha, isTrue);
    expect(on(d.maghrib.subtract(min)).waitLine, contains('Bukhari 579'));
    expect(on(d.sunrise).waitLine, isNot(contains('Asr')));
  });

  test('the current prayer is found in the far north, all year', () {
    const north = City(
      'tromso',
      'Tromsø',
      'Norway',
      69.65,
      18.96,
      'Europe/Oslo', //
    );
    const n = Settings(city: north);
    for (var h = 0; h < 366 * 24; h += 5) {
      final v = DayView.at(DateTime.utc(2027).add(Duration(hours: h)), n, repo);
      final p = v.current;
      if (p == null) {
        expect(v.next.kind, EventKind.dhuhr);
      } else {
        expect(v.now.isBefore(v.today.of(p)), isFalse);
        final end = v.endOf(p);
        if (end != null) expect(v.now.isBefore(end), isTrue);
      }
    }
  });

  test('no fasting words for someone who chose no fasting amol', () {
    const none = Settings(mine: ['witr']);
    expect(at(21, 15, 5, none).next.lead, 'Maghrib in');
    expect(at(21, 20, 30, none).next.lead, 'Fajr in');
  });

  test('Ramadan is a fast for everyone', () {
    const none = Settings(mine: []);
    final v = DayView.at(DateTime.utc(2027, 2, 10, 15), none, repo);
    expect(v.facts.hijri.isRamadan, isTrue);
    expect(v.next.lead, 'Iftar in');
  });

  test('no fasting on either Eid or the days after Eid al-Adha', () {
    bool fast(int m, int d) =>
        DayFacts(1, HijriDate(1448, m, d), fasts: const {'fasting'}).isFastDay;
    expect(fast(10, 1), isFalse);
    expect(fast(12, 10), isFalse);
    expect(fast(12, 11), isFalse);
    expect(fast(12, 13), isFalse);
    expect(fast(12, 14), isTrue);
    expect(fast(12, 9), isTrue);
  });

  test('Ramadan 1448 begins on 8 February 2027 in Umm al-Qura', () {
    expect(HijriDate.of(2027, 2, 7).month, 8);
    final d = HijriDate.of(2027, 2, 8);
    expect((d.month, d.day), (9, 1));
    expect(HijriDate.of(2027, 2, 8, shift: -1).month, 8);
  });

  test('a started minute counts as a whole one', () {
    expect(countdown(const Duration(minutes: 42, seconds: 1)), '43 min');
    expect(countdown(const Duration(hours: 1)), '1h 00m');
    expect(countdown(const Duration(seconds: -3)), '0 min');
  });
}
