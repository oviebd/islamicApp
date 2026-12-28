import 'package:equatable/equatable.dart';
import 'package:hijri/hijri_calendar.dart';

import '../l10n/l10n.dart';

/// A day in the Umm al-Qura calendar.
class HijriDate extends Equatable {
  const HijriDate(this.year, this.month, this.day);

  /// The Hijri date of the daylight of [y]-[m]-[d]. [shift] is the person's own
  /// correction in days.
  factory HijriDate.of(int y, int m, int d, {int shift = 0}) {
    final g = DateTime(y, m, d + shift, 12);
    final h = HijriCalendar.fromDate(g);
    return HijriDate(h.hYear, h.hMonth, h.hDay);
  }

  final int year, month, day;

  static List<String> get months => [
    tr.muharram,
    tr.safar,
    tr.rabiAwwal,
    tr.rabiThani,
    tr.jumadaUla,
    tr.jumadaAkhirah,
    tr.rajab,
    tr.shaban,
    tr.ramadan,
    tr.shawwal,
    tr.dhulQadah,
    tr.dhulHijjah,
  ];

  String get monthName => months[month - 1];
  bool get isRamadan => month == 9;

  /// The 9th and 10th of Muharram.
  bool get isAshura => month == 1 && (day == 9 || day == 10);
  bool get isArafah => month == 12 && day == 9;
  bool get isEid => (month == 10 && day == 1) || (month == 12 && day == 10);

  /// 13, 14 and 15. The 13th of Dhul Hijjah is a day of no fasting.
  bool get isWhiteDay => day >= 13 && day <= 15 && !(month == 12 && day == 13);

  /// Days when fasting is not allowed: both Eids and the three days after
  /// Eid al-Adha.
  bool get noFasting => isEid || (month == 12 && day >= 11 && day <= 13);

  @override
  List<Object?> get props => [year, month, day];
  @override
  String toString() => '${digits(day)} $monthName ${digits(year)}';
}

/// Days between the Umm al-Qura date and the usual local one. Bangladesh goes by
/// its own sighting, which is most often a day later. A country joins only after
/// its past months were compared with what was announced there.
int usualHijriShift(String country) => country.endsWith('Bangladesh') ? -1 : 0;

/// One lunar month, as days of the civil calendar.
class HijriMonth extends Equatable {
  const HijriMonth(this.first, this.length, this.year, this.month);

  /// The month that holds [day].
  factory HijriMonth.of(DateTime day, {int shift = 0}) {
    final h = HijriDate.of(day.year, day.month, day.day, shift: shift);
    final first = DateTime.utc(day.year, day.month, day.day - h.day + 1);
    final last = HijriDate.of(
      first.year,
      first.month,
      first.day + 29,
      shift: shift,
    );
    return HijriMonth(first, last.day == 30 ? 30 : 29, h.year, h.month);
  }

  final DateTime first;
  final int length, year, month;

  DateTime date(int day) =>
      DateTime.utc(first.year, first.month, first.day + day - 1);
  HijriMonth next({int shift = 0}) =>
      HijriMonth.of(date(length + 1), shift: shift);
  HijriMonth before({int shift = 0}) => HijriMonth.of(date(0), shift: shift);
  String get name => HijriDate.months[month - 1];

  @override
  List<Object?> get props => [first, length];
}
