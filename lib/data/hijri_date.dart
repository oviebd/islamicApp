import 'package:equatable/equatable.dart';
import 'package:hijri/hijri_calendar.dart';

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

  static const months = [
    'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani', 'Jumada al-Ula', //
    'Jumada al-Akhirah', 'Rajab', 'Sha’ban', 'Ramadan', 'Shawwal',
    'Dhul Qa’dah', 'Dhul Hijjah',
  ];

  String get monthName => months[month - 1];
  bool get isRamadan => month == 9;
  bool get isEid => (month == 10 && day == 1) || (month == 12 && day == 10);

  /// 13, 14 and 15. The 13th of Dhul Hijjah is a day of no fasting.
  bool get isWhiteDay =>
      day >= 13 && day <= 15 && !(month == 12 && day == 13);

  /// Days when fasting is not allowed: both Eids and the three days after
  /// Eid al-Adha.
  bool get noFasting =>
      isEid || (month == 12 && day >= 11 && day <= 13);

  @override
  List<Object?> get props => [year, month, day];
  @override
  String toString() => '$day $monthName $year';
}
