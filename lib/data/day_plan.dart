import 'package:equatable/equatable.dart';

import 'amols.dart';
import 'day_view.dart';
import 'hijri_date.dart';
import 'prayer_repository.dart';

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
        h.month == 10 ? 'Eid al-Fitr' : 'Eid al-Adha',
        'The Eid prayer, takbir and good food. There is no fasting today.',
        DayMark.great,
        source: 'Bukhari 1990',
      );
    }
    if (h.noFasting) {
      return const DayPlan(
        'Days of Tashriq',
        'Days of eating, drinking and remembering Allah. There is no fasting.',
        DayMark.great,
        source: 'Muslim 1141',
      );
    }
    if (h.isRamadan) {
      return DayPlan(
        'Ramadan, day ${h.day}',
        h.day < 20
            ? 'Fast from Fajr to Maghrib.'
            : 'The last ten nights. Look for Laylat al-Qadr in the odd nights.',
        DayMark.fast,
        source: h.day < 20 ? null : 'Bukhari 2017',
      );
    }
    if (h.isArafah) {
      return const DayPlan(
        'The Day of Arafah',
        'Fast, if you are not on Hajj. It expiates the sins of the year '
            'before and the year after.',
        DayMark.great,
        source: 'Muslim 1162',
      );
    }
    if (h.month == 12 && h.day < 9) {
      return DayPlan(
        'Dhul Hijjah, day ${h.day}',
        'Good deeds in these ten days are better than in any others.',
        week ? DayMark.fast : DayMark.great,
        source: 'Bukhari 969',
      );
    }
    if (h.isAshura) {
      return DayPlan(
        h.day == 10 ? 'Ashura' : 'The 9th of Muharram',
        'Fast the 9th and the 10th together.',
        DayMark.great,
        source: 'Muslim 1134',
      );
    }
    if (h.isWhiteDay && week) {
      return DayPlan(
        '$day and White Day fast',
        'One fast covers both. Just plan your suhoor.',
        DayMark.fast,
        source: 'Tirmidhi 761',
      );
    }
    if (h.isWhiteDay) {
      return DayPlan(
        friday ? 'White Day fast and Friday' : 'White Day fast',
        friday
            ? 'Fast, take ghusl, go early and send more salawat.'
            : 'The 13th, 14th and 15th of each lunar month.',
        DayMark.fast,
        source: 'Tirmidhi 761',
      );
    }
    if (week) {
      return DayPlan(
        '$day fast',
        'Deeds are presented to Allah on Mondays and Thursdays.',
        DayMark.fast,
        source: 'Tirmidhi 747',
      );
    }
    if (friday) {
      return const DayPlan(
        'Sunnahs of Friday',
        'Take ghusl, go early, and make dua before Maghrib.',
        DayMark.friday,
        source: 'Bukhari 883',
      );
    }
    if (amolsOn(h).isNotEmpty) {
      return const DayPlan(
        'Small and regular',
        'Your own amols, and what belongs to this day.',
        DayMark.none,
      );
    }
    return const DayPlan(
      'Your amols, nothing extra',
      'An ordinary day. Small deeds done regularly are loved most.',
      DayMark.none,
    );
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
        'The night of the ${h.day}',
        h.day.isOdd
            ? 'An odd night. Pray, and ask to be forgiven'
            : 'Pray more, and wake the family',
        amol: 'ten',
        big: h.day.isOdd,
      )
    else if (fast)
      DayLine(
        before.maghrib,
        'The evening before',
        'Make the intention and set the alarm',
        amol: amol,
      ),
    if (fast)
      DayLine(
        d.fajr,
        'Suhoor ends',
        h.isWhiteDay && week && !h.isRamadan
            ? 'One fast for two reasons'
            : plan.title,
        amol: amol,
        big: true,
      )
    else
      DayLine(d.fajr, 'Fajr', 'Morning dhikr after it', amol: 'morning'),
    if (h.isEid)
      DayLine(
        d.sunrise,
        'Sunrise',
        'The Eid prayer follows. Your mosque sets the time',
        big: true,
      )
    else if (friday) ...[
      DayLine(
        d.dhuhr.subtract(const Duration(hours: 1)),
        'Take ghusl and go early',
        'Wear perfume, and listen to the khutbah quietly',
        amol: 'friday',
        big: true,
      ),
      DayLine(
        d.dhuhr,
        'Jumuah',
        'More salawat through the day',
        amol: 'salawat',
        big: true,
      ),
    ] else
      DayLine(
        d.sunrise.add(const Duration(hours: 2)),
        'Duha (chasht)',
        'Two rakahs in the forenoon',
        amol: 'duha',
      ),
    DayLine(d.asr, 'Asr', 'Evening dhikr after it', amol: 'evening'),
    if (friday)
      DayLine(
        d.maghrib.subtract(const Duration(hours: 1)),
        'The hour of dua',
        'Ask for what you need',
        amol: 'hour',
        big: true,
      ),
    DayLine(
      d.maghrib,
      fast ? 'Iftar' : 'Maghrib',
      fast ? 'Break your fast' : 'The next Hijri day begins',
      big: fast,
    ),
  ];
}
