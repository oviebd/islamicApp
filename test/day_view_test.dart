import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/day_view.dart';
import 'package:sunnah/data/hijri_date.dart';
import 'package:sunnah/data/prayer_repository.dart';
import 'package:sunnah/data/settings.dart';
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
    expect(v.dateLine, 'Thursday 21 January');
    expect(v.next.lead, 'Iftar in');
    expect(countdown(v.left), '1h 28m');
    expect(hm(v.next.at), '16:33');
    expect(hm(v.lastThird), '01:40');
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
    expect(at(22, 1, 30).dateLine, 'Before Fajr, Friday 22 January');
    expect(at(22, 6, 14).dayKey, '2027-01-22');
  });

  test('evening: suhoor of the next White Day', () {
    final v = at(21, 20, 30);
    expect(v.dateLine, 'Thursday night, 21 January');
    expect(v.next.lead, 'Suhoor ends in');
    expect(countdown(v.left), '9h 44m');
    expect(v.moonLine, 'Moon 45° up');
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
