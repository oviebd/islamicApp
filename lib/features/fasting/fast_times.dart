import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/time_text.dart';
import '../../data/day_view.dart';
import '../../data/hijri_date.dart';
import '../../data/prayer_repository.dart';
import '../../l10n/l10n.dart';

/// When suhoor ends and when iftar is, on any day. On the days without fasting
/// it says so instead.
class FastTimes extends StatelessWidget {
  const FastTimes({
    super.key,
    required this.day,
    required this.hijri,
    this.head,
    this.none,
  });

  /// Today until Maghrib, then the day after it.
  factory FastTimes.now(DayView v, {Key? key}) {
    final later = v.fastDay != v.today;
    // After midnight the coming day is already today.
    final tomorrow = later && v.fastDay.date.day != v.now.day;
    return FastTimes(
      key: key,
      day: v.fastDay,
      hijri: v.fastFacts.hijri,
      head: tomorrow ? tr.tomorrow : null,
      none: tomorrow ? tr.noFastingTomorrow : tr.noFastingToday,
    );
  }

  final PrayerDay day;
  final HijriDate hijri;
  final String? head;
  final String? none;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    if (hijri.noFasting) {
      return LaylCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Text(
          none ?? context.l10n.noFastingOnDay,
          style: T.body(16, color: c.ink, weight: FontWeight.w600),
        ),
      );
    }
    Widget cell(String icon, String label, DateTime at) => Expanded(
      child: MergeSemantics(
        child: Row(
          children: [
            LineIcon(icon, size: 22, color: c.gold),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: T.body(14, color: c.muted)),
                  TimeText(
                    at,
                    style: T.number(19, color: c.ink),
                    align: Alignment.centerLeft,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return LaylCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (head != null) ...[
            Text(
              head!,
              style: T.body(15, color: c.ink, weight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
          ],
          Row(
            children: [
              cell(LaylIcons.today, context.l10n.suhoorEnds, day.fajr),
              const SizedBox(width: 12),
              cell(LaylIcons.sundown, context.l10n.iftar, day.maghrib),
            ],
          ),
        ],
      ),
    );
  }
}
