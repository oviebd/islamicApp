import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/say.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/time_text.dart';
import '../../data/amols.dart';
import '../../data/day_plan.dart';
import '../../data/day_view.dart';
import '../../data/hijri_date.dart';
import '../../data/moon.dart';
import '../amol/amol_rows.dart';
import '../clock/day_cubit.dart';
import '../fasting/fast_times.dart';
import '../settings/settings_bloc.dart';
import 'calendar_cubit.dart';
import 'calendar_screen.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// One plan for one day, in order of time.
class DayScreen extends StatefulWidget {
  const DayScreen({super.key, required this.day});
  final String day;

  @override
  State<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends State<DayScreen> {
  late DateTime _day =
      DateTime.tryParse('${widget.day}T00:00:00Z') ?? DateTime.now().toUtc();

  void _move(int n) {
    setState(() => _day = DateTime.utc(_day.year, _day.month, _day.day + n));
    context.read<CalendarCubit>().choose(_day);
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    context.watch<DayCubit>();
    final days = context.read<DayCubit>();
    final s = context.watch<SettingsBloc>().state;
    final h = HijriDate.of(
      _day.year,
      _day.month,
      _day.day,
      shift: s.hijriShift,
    );
    final plan = DayPlan.of(h, _day.weekday);
    final p = days.dayOf(_day);
    final lines = timeline(
      h,
      days.dayOf(DateTime.utc(_day.year, _day.month, _day.day - 1)),
      p,
    );
    final reminds = dayReminds(_day, plan, s);
    void remind() {
      context.read<SettingsBloc>().add(
        DayReminderSet(dayKeyOf(_day), on: !reminds),
      );
      say(
        context,
        reminds ? context.l10n.noReminderDay : context.l10n.willRemind,
      );
    }

    return ScreenBody(
      bottom: reminds
          ? OutlineButton(context.l10n.reminderSetOff, onTap: remind)
          : GoldButton(context.l10n.remindDay, onTap: remind),
      header: PageHeader(
        title: '$h',
        titleSize: 19,
        sub: fullDate(_day),
        onBack: () => context.pop(),
        action: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RoundButton(
              icon: LaylIcons.back,
              iconSize: 18,
              label: context.l10n.previousDay,
              onTap: () => _move(-1),
            ),
            const SizedBox(width: 8),
            RoundButton(
              icon: LaylIcons.next,
              iconSize: 18,
              label: context.l10n.nextDay,
              onTap: () => _move(1),
            ),
          ],
        ),
      ),
      children: [
        const SizedBox(height: 22),
        HeroArch(
          shoulder: 110,
          star: null,
          padding: const EdgeInsets.fromLTRB(28, 42, 28, 24),
          child: Column(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: c.glow, blurRadius: 34)],
                ),
                child: MoonDisc(size: 80, phase: Moon.phase(p.maghrib)),
              ),
              const SizedBox(height: 14),
              Text(
                plan.title,
                textAlign: TextAlign.center,
                style: T.display(22, color: c.ink, height: 1.2),
              ),
              const SizedBox(height: 4),
              Text(
                plan.sub,
                textAlign: TextAlign.center,
                style: T.body(15, color: c.soft),
              ),
              if (plan.source != null)
                Text(plan.source!.cite, style: T.body(14, color: c.muted)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FastTimes(key: const Key('fast-times'), day: p, hijri: h),
        const SizedBox(height: 12),
        LaylCard(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          child: Column(
            children: [
              for (final (i, l) in lines.indexed)
                Rise(
                  key: ValueKey('${dayKeyOf(_day)}-$i'),
                  order: i,
                  child: _Line(l, last: i == lines.length - 1),
                ),
            ],
          ),
        ),
        if (amolsOn(h) case final list when list.isNotEmpty) ...[
          SectionHead(context.l10n.amolsOfDay),
          AmolRows(list),
        ],
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.line, {required this.last});
  final DayLine line;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = line;
    final body = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 12,
            child: Column(
              children: [
                const SizedBox(height: 5),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: l.big ? c.fill : c.bg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 2,
                      color: l.big ? c.fill : c.ring,
                    ),
                  ),
                ),
                if (!last) ...[
                  const SizedBox(height: 3),
                  Expanded(child: Container(width: 2, color: c.ring)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 66,
            child: Align(
              alignment: Alignment.topLeft,
              child: TimeText(l.at, style: T.number(17, color: c.ink)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 62),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.title,
                    style: T.body(16, color: c.ink, weight: FontWeight.w600),
                  ),
                  Text(l.sub, style: T.body(14, color: c.muted)),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (l.amol == null) return body;
    return Press(
      onTap: () => context.push(
        amolById(l.amol!).kind == AmolKind.zikr
            ? '/count/${context.read<DayCubit>().state.slotOf(l.amol!)}'
            : '/amol/${l.amol}',
      ),
      child: body,
    );
  }
}
