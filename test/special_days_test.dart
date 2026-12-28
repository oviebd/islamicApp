import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/hijri_date.dart';
import 'package:sunnah/data/settings.dart';
import 'package:sunnah/data/special_days.dart';

void main() {
  const s = Settings();
  List<SpecialDay> of(HijriMonth m, Settings s) =>
      specialDays(m.first, m.date(m.length), s);

  test('every month of two years, also with the date moved by a day', () {
    for (final shift in [-1, 0, 1]) {
      final set = s.copyWith(hijriChosen: () => shift);
      var m = HijriMonth.of(DateTime.utc(2027, 1, 21), shift: set.hijriShift);
      for (var i = 0; i < 24; i++) {
        final list = of(m, set);
        expect(
          list.where((d) => d.amols.any((a) => a.id == 'white-days')),
          m.month == 9 ? isEmpty : isNotEmpty,
          reason: '${m.name} ${m.year}',
        );
        m = m.next(shift: set.hijriShift);
      }
    }
  });

  test('a whole month is one line', () {
    final ramadan = of(HijriMonth.of(DateTime.utc(2027, 2, 20)), s);
    final all = ramadan.where((d) => d.wholeMonth);
    // The days and the nights of tarawih, together.
    expect(all.length, 1);
    expect(all.map((d) => d.title), contains('Ramadan'));
  });

  test('Rajab has nothing of its own', () {
    final rajab = of(HijriMonth.of(DateTime.utc(2026, 12, 21)), s);
    expect(rajab.every((d) => d.everyMonth), isTrue);
    expect(rajab, isNotEmpty);
  });

  test('weekdays do not count, and a night begins the evening before', () {
    final list = specialDays(
      DateTime.utc(2027, 1, 22),
      DateTime.utc(2027, 3, 1),
      s,
    );
    expect(list.any((d) => d.amols.any((a) => a.id == 'fasting')), isFalse);
    for (final d in list.where((d) => d.night)) {
      expect(d.starts, d.first.subtract(const Duration(days: 1)));
    }
  });
}
