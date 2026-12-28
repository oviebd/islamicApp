import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../data/day_view.dart';
import '../../data/moon.dart';
import '../../data/special_days.dart';
import '../clock/day_cubit.dart';
import 'calendar_screen.dart' show DayMoon;
import '../../l10n/l10n.dart';

String _short(DateTime d) =>
    tr.shortDate(digits(d.day), monthNames[d.month - 1]);

/// "Today", "Tomorrow" or "In 12 days".
String daysLeft(SpecialDay d, DateTime today) {
  final n = d.starts.difference(today).inDays;
  if (n < 0) return tr.now;
  if (n == 0) return d.night ? tr.tonight : tr.today;
  return n == 1 ? tr.tomorrow : tr.inDays(digits(n));
}

/// When it is, in both calendars.
String whenOf(SpecialDay d) {
  if (d.wholeMonth) {
    return tr.allOfMonth(d.hijri.monthName, _short(d.first), _short(d.last));
  }
  final hijri = d.length == 1
      ? tr.hijriDay(digits(d.hijri.day), d.hijri.monthName)
      : tr.hijriRange(
          digits(d.hijri.day),
          digits(d.hijri.day + d.length - 1),
          d.hijri.monthName,
        );
  final civil = d.length == 1
      ? longDate(d.first)
      : tr.fromTo(_short(d.first), _short(d.last));
  return '$hijri, $civil';
}

/// One line of a special day: what, when and at what hour.
class SpecialRow extends StatelessWidget {
  const SpecialRow(this.day, {super.key, required this.onTap, this.today});

  final SpecialDay day;
  final VoidCallback onTap;

  /// With it, the line says how many days are left.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final times = context.read<DayCubit>();
    final time = day.night
        ? tr.fromMaghrib(
            hm(times.dayOf(day.starts).maghrib),
            _short(day.starts),
          )
        : day.fast
        ? tr.suhoorEndsAt(hm(times.dayOf(day.first).fajr))
        : null;
    return LinkRow(
      leading: Niche(
        width: 46,
        height: 54,
        child: DayMoon(
          phase: Moon.phase(day.first.add(const Duration(hours: 18))),
          size: 26,
          white: day.hijri.isWhiteDay,
        ),
      ),
      title: day.title,
      sub: [
        if (today case final t?) daysLeft(day, t),
        whenOf(day),
        ?time,
        if (day.others.isNotEmpty) tr.alsoLine(day.others),
      ].join('\n'),
      onTap: onTap,
    );
  }
}
