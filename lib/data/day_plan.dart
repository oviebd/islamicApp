import 'package:equatable/equatable.dart';

import 'amols.dart';
import 'day_view.dart';
import 'hijri_date.dart';
import 'prayer_repository.dart';
import '../l10n/l10n.dart';

enum DayMark { none, fast, friday, great }

/// What a day is known for, the same for everyone.
class DayPlan extends Equatable {
  const DayPlan(this.title, this.sub, this.mark, {this.source});

  final String title, sub;
  final DayMark mark;
  final String? source;

  bool get isSpecial => mark != DayMark.none;

  factory DayPlan.of(HijriDate h, int weekday) {
    final day = weekdays[weekday - 1];
    final week = weekday == 1 || weekday == 4, friday = weekday == 5;
    if (h.isEid) {
      return DayPlan(
        h.month == 10 ? tr.planEidFitr : tr.planEidAdha,
        tr.planEidSub,
        DayMark.great,
        source: 'Bukhari 1990',
      );
    }
    if (h.noFasting) {
      return DayPlan(
        tr.planTashriq,
        tr.planTashriqSub,
        DayMark.great,
        source: 'Muslim 1141',
      );
    }
    if (h.isRamadan) {
      return DayPlan(
        tr.ramadanDay(digits(h.day)),
        h.day < 20 ? tr.planFastHours : tr.planLastTen,
        DayMark.fast,
        source: h.day < 20 ? null : 'Bukhari 2017',
      );
    }
    if (h.isArafah) {
      return DayPlan(
        tr.planArafah,
        tr.planArafahSub,
        DayMark.great,
        source: 'Muslim 1162',
      );
    }
    if (h.month == 12 && h.day < 9) {
      return DayPlan(
        tr.planDhulDay(digits(h.day)),
        tr.planDhulSub,
        week ? DayMark.fast : DayMark.great,
        source: 'Bukhari 969',
      );
    }
    if (h.isAshura) {
      return DayPlan(
        h.day == 10 ? tr.ashura : tr.planNinth,
        tr.planAshuraSub,
        DayMark.great,
        source: 'Muslim 1134',
      );
    }
    if (h.isWhiteDay && week) {
      return DayPlan(
        tr.weekdayWhiteFast(day),
        tr.planBothSub,
        DayMark.fast,
        source: 'Tirmidhi 761',
      );
    }
    if (h.isWhiteDay) {
      return DayPlan(
        friday ? tr.planWhiteFri : tr.planWhite,
        friday ? tr.planWhiteFriSub : tr.planWhiteSub,
        DayMark.fast,
        source: 'Tirmidhi 761',
      );
    }
    if (week) {
      return DayPlan(
        tr.weekdayFast(day),
        tr.planWeekSub,
        DayMark.fast,
        source: 'Tirmidhi 747',
      );
    }
    if (friday) {
      return DayPlan(
        tr.planFriday,
        tr.planFridaySub,
        DayMark.friday,
        source: 'Bukhari 883',
      );
    }
    if (amolsOn(h).isNotEmpty) {
      return DayPlan(tr.planRegular, tr.planRegularSub, DayMark.none);
    }
    return DayPlan(tr.planNothing, tr.planNothingSub, DayMark.none);
  }

  @override
  List<Object?> get props => [title, sub, mark];
}

/// One line of a day, in order of time. [amol] opens when it is tapped.
class DayLine extends Equatable {
  const DayLine(this.at, this.title, this.sub, {this.amol, this.big = false});

  final DateTime at;
  final String title, sub;
  final String? amol;
  final bool big;

  @override
  List<Object?> get props => [at, title, sub, amol, big];
}

List<DayLine> timeline(HijriDate h, PrayerDay before, PrayerDay d) {
  final weekday = d.date.weekday, friday = weekday == 5;
  final week = weekday == 1 || weekday == 4;
  final amol = h.isArafah
      ? 'arafah'
      : h.isAshura
      ? 'ashura'
      : h.isWhiteDay
      ? 'white-days'
      : week
      ? 'fasting'
      : h.month == 12 && h.day < 9
      ? 'dhul'
      : null;
  final fast = !h.noFasting && (h.isRamadan || amol != null);
  final plan = DayPlan.of(h, weekday);
  return [
    if (h.isRamadan && h.day > 20)
      DayLine(
        before.maghrib,
        tr.nightOfThe(digits(h.day)),
        h.day.isOdd ? tr.oddNight : tr.prayWake,
        amol: 'ten',
        big: h.day.isOdd,
      )
    else if (fast)
      DayLine(before.maghrib, tr.eveningBeforeLine, tr.intendAlarm, amol: amol),
    if (fast)
      DayLine(
        d.fajr,
        tr.suhoorEnds,
        h.isWhiteDay && week && !h.isRamadan ? tr.oneFastTwo : plan.title,
        amol: amol,
        big: true,
      )
    else
      DayLine(d.fajr, tr.fajr, tr.morningAfter, amol: 'morning'),
    if (h.isEid)
      DayLine(d.sunrise, tr.sunrise, tr.eidFollows, big: true)
    else if (friday) ...[
      DayLine(
        d.dhuhr.subtract(const Duration(hours: 1)),
        tr.ghuslEarly,
        tr.perfumeListen,
        amol: 'friday',
        big: true,
      ),
      DayLine(
        d.dhuhr,
        tr.jumuah,
        tr.salawatThrough,
        amol: 'salawat',
        big: true,
      ),
    ] else
      DayLine(
        d.sunrise.add(const Duration(hours: 2)),
        tr.duhaName,
        tr.duhaLine,
        amol: 'duha',
      ),
    DayLine(d.asr, tr.asr, tr.eveningAfter, amol: 'evening'),
    if (friday)
      DayLine(
        d.maghrib.subtract(const Duration(hours: 1)),
        tr.hourOfDua,
        tr.askNeed,
        amol: 'hour',
        big: true,
      ),
    DayLine(
      d.maghrib,
      fast ? tr.iftar : tr.maghrib,
      fast ? tr.breakFastLine : tr.nextHijriDay,
      big: fast,
    ),
  ];
}
