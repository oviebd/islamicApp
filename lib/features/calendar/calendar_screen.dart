import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/screen.dart';
import '../../data/amols.dart';
import '../../data/day_plan.dart';
import '../../data/day_view.dart';
import '../../data/hijri_date.dart';
import '../../data/moon.dart';
import '../../data/settings.dart';
import '../amol/amol_rows.dart';
import '../clock/day_cubit.dart';
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';
import 'calendar_cubit.dart';

/// Whether the evening before [d] is announced.
bool dayReminds(DateTime d, DayPlan plan, Settings s) =>
    s.days[dayKeyOf(d)] ?? plan.isSpecial;

/// The moon of an evening, at the size of a calendar cell.
class DayMoon extends StatelessWidget {
  const DayMoon({
    super.key,
    required this.phase,
    required this.size,
    this.white = false,
  });
  final double phase, size;
  final bool white;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: white ? c.fill : c.ring,
            spreadRadius: white ? 2.5 : 1,
          ),
        ],
      ),
      child: MoonDisc(size: size, phase: phase),
    );
  }
}

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final state = context.watch<CalendarCubit>().state;
    final cubit = context.read<CalendarCubit>();
    final d = v.today.date;
    final today = DateTime.utc(d.year, d.month, d.day);
    final day = state.day ?? today;
    final month = HijriMonth.of(state.list ? today : day, shift: s.hijriShift);

    var ramadan = month;
    while (ramadan.month != 9) {
      ramadan = ramadan.next(shift: s.hijriShift);
    }
    void move(HijriMonth m) => cubit.choose(m.date(1));
    Widget arrow(String icon, String label, HijriMonth Function() to) =>
        RoundButton(
          icon: icon,
          iconSize: 18,
          label: label,
          onTap: () => move(to()),
        );
    HijriMonth next() => month.next(shift: s.hijriShift);
    HijriMonth before() => month.before(shift: s.hijriShift);

    final head = [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${month.name} ${month.year}',
                  style: T.display(28, color: c.ink),
                ),
                const SizedBox(height: 4),
                Text(
                  month.month == 9
                      ? '${month.first.day} ${monthNames[month.first.month - 1]} is the first fast'
                      : 'Ramadan from ${ramadan.first.day} ${monthNames[ramadan.first.month - 1]}',
                  style: T.body(14, color: c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          RoundButton(
            key: const Key('all-amols'),
            icon: LaylIcons.search,
            label: 'Search all amols',
            onTap: () => context.push('/all'),
          ),
          const SizedBox(width: 8),
          const LookButton(),
        ],
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          if (!state.list) ...[
            arrow(LaylIcons.back, 'Previous month', before),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Segments(
              labels: const ['Month', 'Coming up'],
              index: state.list ? 1 : 0,
              onChanged: (i) => cubit.show(list: i == 1),
            ),
          ),
          if (!state.list) ...[
            const SizedBox(width: 8),
            arrow(LaylIcons.next, 'Next month', next),
          ],
        ],
      ),
    ];
    if (state.list) {
      return ScreenBody(
        tab: true,
        children: [
          ...head,
          const SizedBox(height: 14),
          _ComingUp(from: today),
        ],
      );
    }
    final safe = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (_, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  math.max(54, safe.top + 8),
                  24,
                  8,
                ),
                child: Column(
                  children: [
                    ...head,
                    const SizedBox(height: 10),
                    GestureDetector(
                      onHorizontalDragEnd: (e) {
                        final x = e.primaryVelocity ?? 0;
                        if (x.abs() > 120) move(x < 0 ? next() : before());
                      },
                      child: _Month(
                        month: month,
                        chosen: day,
                        today: today,
                        onChoose: cubit.choose,
                      ),
                    ),
                  ],
                ),
              ),
              _DayPanel(day: day),
            ],
          ),
        ),
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month({
    required this.month,
    required this.chosen,
    required this.today,
    required this.onChoose,
  });

  final HijriMonth month;
  final DateTime chosen, today;
  final ValueChanged<DateTime> onChoose;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final gap = month.first.weekday - 1;
    final rows = ((gap + month.length) / 7).ceil();
    final small = rows > 5, moon = small ? 22.0 : 27.0;
    final city = context.select<SettingsBloc, double>((b) => b.state.city.lon);
    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final w in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: T.body(12, color: c.muted),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var w = 0; w < 7; w++)
                Expanded(
                  child: switch (r * 7 + w - gap + 1) {
                    final n when n < 1 || n > month.length => const SizedBox(),
                    final n => _cell(c, n, moon, city, small),
                  },
                ),
            ],
          ),
      ],
    );
  }

  Widget _cell(Layl c, int n, double moon, double lon, bool small) {
    final d = month.date(n);
    final h = HijriDate(month.year, month.month, n);
    final plan = DayPlan.of(h, d.weekday), on = d == chosen;
    // About six in the evening at the city.
    final evening = d.add(Duration(minutes: 18 * 60 - (lon * 4).round()));
    return Press(
      key: Key('day-$n'),
      onTap: () => onChoose(d),
      label: '${longDate(d)}, ${plan.title}',
      selected: on,
      excludeChild: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: small ? 48 : 56,
        padding: EdgeInsets.only(top: small ? 3 : 5),
        decoration: BoxDecoration(
          color: on ? c.cell : c.cell.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            DayMoon(
              phase: Moon.phase(evening),
              size: moon,
              white: h.isWhiteDay,
            ),
            const SizedBox(height: 3),
            Text(
              '$n',
              textScaler: TextScaler.noScaling,
              style: T.body(
                12,
                height: 1.2,
                color: d == today ? c.gold : c.ink,
                weight: on || d == today ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 1),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: switch (plan.mark) {
                  // A single day, not a whole month, earns the dot.
                  DayMark.none when amolsOn(h).any((a) => a.span < 28) =>
                    c.gold,
                  DayMark.none => Colors.transparent,
                  DayMark.friday => c.blue,
                  _ => c.gold,
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayPanel extends StatelessWidget {
  const _DayPanel({required this.day});
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final h = HijriDate.of(day.year, day.month, day.day, shift: s.hijriShift);
    final plan = DayPlan.of(h, day.weekday);
    final p = context.read<DayCubit>().dayOf(day);
    final lit = (Moon.lit(p.maghrib) * 100).round();
    final rise = Moon.rise(p.date, s.city.lat, s.city.lon);
    final reminds = dayReminds(day, plan, s);
    final list = amolsOn(h);
    final safe = MediaQuery.paddingOf(context).bottom;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 16, 24, 82 + math.max(14, safe)),
      decoration: BoxDecoration(
        color: c.sheet,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  longDate(day),
                  style: T.body(14, color: c.gold, weight: FontWeight.w600),
                ),
              ),
              Press(
                key: const Key('to-moon'),
                onTap: () => context.push('/moon'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Moon ${lit < 1 ? 'new' : '$lit%'}'
                    '${rise == null ? '' : ', rises ${hm(context.read<DayCubit>().inCity(rise))}'}',
                    style: T.body(14, color: c.muted, weight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ),
          Text(plan.title, style: T.display(22, color: c.ink, height: 1.2)),
          const SizedBox(height: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 42),
            child: Text.rich(
              TextSpan(
                text: plan.sub,
                children: [
                  if (plan.source != null)
                    TextSpan(
                      text: ' ${plan.source}',
                      style: TextStyle(color: c.muted),
                    ),
                ],
              ),
              style: T.body(15, color: c.soft),
            ),
          ),
          const SizedBox(height: 8),
          AmolRows(list.take(3).toList()),
          if (list.length > 3)
            Align(
              alignment: Alignment.centerLeft,
              child: Transform.translate(
                offset: const Offset(-12, 0),
                child: TextLink(
                  'All ${list.length} of this day',
                  size: 14,
                  onTap: () => context.push('/day/${dayKeyOf(day)}'),
                ),
              ),
            ),
          LinkRow(
            title: 'Remind me the evening before',
            bold: false,
            trailing: LaylSwitch(
              key: const Key('day-remind'),
              on: reminds,
              label: 'Remind me the evening before',
              onTap: () => context.read<SettingsBloc>().add(
                DayReminderSet(dayKeyOf(day), on: !reminds),
              ),
            ),
          ),
          const SizedBox(height: 10),
          GoldButton(
            'Open this day',
            onTap: () => context.push('/day/${dayKeyOf(day)}'),
          ),
        ],
      ),
    );
  }
}

class _ComingUp extends StatelessWidget {
  const _ComingUp({required this.from});
  final DateTime from;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final list = <(DateTime, HijriDate, DayPlan)>[];
    for (var n = 0; list.length < 30; n++) {
      final d = DateTime.utc(from.year, from.month, from.day + n);
      final h = HijriDate.of(d.year, d.month, d.day, shift: s.hijriShift);
      final plan = DayPlan.of(h, d.weekday);
      if (plan.isSpecial) list.add((d, h, plan));
    }
    return Column(
      children: [
        for (final (i, (d, h, plan)) in list.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Rise(
              order: i,
              child: Press(
                onTap: () => context.push('/day/${dayKeyOf(d)}'),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: c.line),
                  ),
                  child: Row(
                    children: [
                      DayMoon(
                        phase: Moon.phase(d.add(const Duration(hours: 18))),
                        size: 38,
                        white: h.isWhiteDay,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan.title,
                              style: T.body(
                                15,
                                color: c.ink,
                                weight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${h.day} ${h.monthName}, ${longDate(d)}',
                              style: T.body(13, color: c.muted),
                            ),
                          ],
                        ),
                      ),
                      LineIcon(LaylIcons.next, size: 18, color: c.ink),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
