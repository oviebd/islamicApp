import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/room.dart';
import '../../core/widgets/screen.dart';
import '../../data/amols.dart';
import '../../data/day_plan.dart';
import '../../data/day_view.dart';
import '../../data/hijri_date.dart';
import '../../data/moon.dart';
import '../../data/settings.dart';
import '../../data/special_days.dart';
import '../amol/amol_rows.dart';
import '../clock/day_cubit.dart';
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';
import 'calendar_cubit.dart';
import 'special_rows.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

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
    this.glow = false,
  });
  final double phase, size;
  final bool white, glow;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          // The chosen day's ring goes under the others.
          if (glow) BoxShadow(color: c.glow, blurRadius: 18, spreadRadius: 6),
          if (glow) BoxShadow(color: c.ink, spreadRadius: 4.5),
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
    final c = Layl.of(context), l = context.l10n;
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final state = context.watch<CalendarCubit>().state;
    final cubit = context.read<CalendarCubit>();
    final d = v.now;
    final today = DateTime.utc(d.year, d.month, d.day);
    // The Hijri day turns at Maghrib, so the month is a day ahead by then.
    // "Coming up" counts plain days, and stays with the plain date.
    final n = v.fastDay.date;
    final hijriToday = DateTime.utc(n.year, n.month, n.day);
    final day = state.day ?? hijriToday;
    final month = HijriMonth.of(
      state.list ? hijriToday : day,
      shift: s.hijriShift,
    );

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

    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${month.name} ${digits(month.year)}',
                    style: T.display(32, color: c.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(switch (month.month) {
                    9 => l.firstFastOn(_civil(month.first)),
                    // Ramadan is told of in the month before it, and no sooner.
                    8 => l.ramadanFrom(
                      _civil(month.next(shift: s.hijriShift).first),
                    ),
                    _ => l.fromTo(
                      _civil(month.first),
                      _civil(month.date(month.length)),
                    ),
                  }, style: T.body(15, color: c.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            RoundButton(
              key: const Key('all-amols'),
              icon: LaylIcons.search,
              label: l.searchAllAmols,
              onTap: () => context.push('/all'),
            ),
            const SizedBox(width: 8),
            const LookButton(onTab: true),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            if (!state.list) ...[
              arrow(LaylIcons.back, l.previousMonth, before),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Segments(
                labels: [l.monthTab, l.comingUp],
                index: state.list ? 1 : 0,
                onChanged: (i) => cubit.show(list: i == 1),
              ),
            ),
            if (!state.list) ...[
              const SizedBox(width: 8),
              arrow(LaylIcons.next, l.nextMonth, next),
            ],
          ],
        ),
      ],
    );
    if (state.list) {
      return ScreenBody(
        tab: true,
        scrollKey: const ValueKey('list'),
        header: head,
        children: [
          const SizedBox(height: 14),
          Group(
            children: [
              LinkRow(
                title: l.weeklyAndFridays,
                trailing: LaylSwitch(
                  key: const Key('weekly-too'),
                  on: state.weekly,
                  label: l.showWeekly,
                  onTap: () => cubit.showWeekly(!state.weekly),
                ),
              ),
            ],
          ),
          if (state.weekly)
            _ComingUp(from: today)
          else
            _SpecialAhead(from: today),
        ],
      );
    }
    return ScreenBody(
      tab: true,
      scrollKey: const ValueKey('month'),
      header: head,
      children: [
        const SizedBox(height: 12),
        GestureDetector(
          onHorizontalDragEnd: (e) {
            final x = e.primaryVelocity ?? 0;
            if (x.abs() > 120) move(x < 0 ? next() : before());
          },
          child: MoonWheel(
            month: month,
            chosen: day,
            today: hijriToday,
            tonight: hijriToday == today ? null : today,
            onChoose: cubit.choose,
          ),
        ),
        const SizedBox(height: 12),
        _Week(
          month: month,
          chosen: day,
          today: hijriToday,
          onChoose: cubit.choose,
        ),
        const SizedBox(height: 12),
        _DayPanel(day: day),
        _OfMonth(month: month, onChoose: cubit.choose),
      ],
    );
  }
}

/// "8 February".
String _civil(DateTime d) => '${digits(d.day)} ${monthNames[d.month - 1]}';

/// About six in the evening at the city.
DateTime _evening(DateTime d, double lon) =>
    d.add(Duration(minutes: 18 * 60 - (lon * 4).round()));

/// Gold for a fast or a day of its own, blue for Friday, or nothing.
Color? _dayColor(Layl c, DayPlan plan, HijriDate h) => switch (plan.mark) {
  // A single day, not a whole month, earns the dot.
  DayMark.none when amolsOn(h).any((a) => a.span < 28) => c.gold,
  DayMark.none => null,
  DayMark.friday => c.friday,
  _ => c.gold,
};

/// The month as a ring of its moons, the chosen day in the middle.
class MoonWheel extends StatelessWidget {
  const MoonWheel({
    super.key,
    required this.month,
    required this.chosen,
    required this.today,
    required this.onChoose,
    this.tonight,
  });

  final HijriMonth month;
  final DateTime chosen, today;

  /// Between Maghrib and midnight, the plain date on which [today] began.
  final DateTime? tonight;
  final ValueChanged<DateTime> onChoose;

  static const _size = Size(374, 452);
  static const _centre = Offset(187, 246);
  static const _radius = 143.0;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final lon = s.city.lon;
    Offset at(int n, double r) {
      final a = (n - .5) * 2 * math.pi / month.length;
      return _centre + Offset(math.sin(a), -math.cos(a)) * r;
    }

    final h = HijriDate.of(
      chosen.year,
      chosen.month,
      chosen.day,
      shift: s.hijriShift,
    );
    // In the first evening of today, the moon and the date are of that evening.
    final eve = chosen == today ? tonight : null, shown = eve ?? chosen;
    final p = context.read<DayCubit>().dayOf(shown);
    final lit = (Moon.lit(p.maghrib) * 100).round();
    final rise = Moon.rise(p.date, s.city.lat, s.city.lon);

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox.fromSize(
        size: _size,
        child: Stack(
          children: [
            const Positioned.fill(
              child: ArchBox(shoulder: 176, radius: 24, hero: true),
            ),
            Positioned.fill(child: CustomPaint(painter: _WheelPainter(c))),
            const Positioned(left: 176, top: 33, child: StarTip()),
            for (var n = 1; n <= month.length; n++) ..._day(c, n, at, lon),
            Positioned(
              left: _centre.dx - 85,
              top: _centre.dy - 90,
              width: 170,
              height: 180,
              child: Press(
                key: const Key('to-moon'),
                onTap: () => context.push('/moon'),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: c.glow, blurRadius: 34)],
                        ),
                        child: MoonDisc(
                          size: 80,
                          phase: Moon.phase(_evening(shown, lon)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tr.hijriDay(digits(h.day), h.monthName),
                        textScaler: TextScaler.noScaling,
                        style: T.body(
                          20,
                          color: c.ink,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        eve == null
                            ? longDate(chosen)
                            : tr.longDate(
                                tr.dayNight(weekdays[eve.weekday - 1]),
                                digits(eve.day),
                                monthNames[eve.month - 1],
                              ),
                        textScaler: TextScaler.noScaling,
                        style: T.body(
                          14,
                          color: c.gold,
                          weight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${lit < 1 ? tr.newMoon : '${digits(lit)}%'}'
                        '${rise == null ? '' : tr.risesAt(hm(context.read<DayCubit>().inCity(rise)))}',
                        textScaler: TextScaler.noScaling,
                        style: T.body(13, color: c.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(left: 0, right: 0, bottom: 17, child: _Legend()),
          ],
        ),
      ),
    );
  }

  List<Widget> _day(
    Layl c,
    int n,
    Offset Function(int, double) at,
    double lon,
  ) {
    final d = month.date(n);
    final h = HijriDate(month.year, month.month, n);
    final plan = DayPlan.of(h, d.weekday), on = d == chosen;
    final white = h.isWhiteDay;
    final size = white ? 27.0 : 23.0;
    final color = _dayColor(c, plan, h);
    final moon = at(n, _radius), number = at(n, _radius - (white ? 29 : 26));
    return [
      Positioned(
        left: moon.dx - 15,
        top: moon.dy - 15,
        width: 30,
        height: 30,
        child: Press(
          key: Key('day-$n'),
          onTap: () => onChoose(d),
          label: '${longDate(d)}, ${plan.title}',
          selected: on,
          excludeChild: true,
          child: Center(
            child: DayMoon(
              phase: Moon.phase(_evening(d, lon)),
              size: size,
              white: white,
              glow: on,
            ),
          ),
        ),
      ),
      Positioned(
        left: number.dx - 12,
        top: number.dy - 9,
        width: 24,
        height: 18,
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChoose(d),
            child: Center(
              child: Text(
                digits(n),
                textScaler: TextScaler.noScaling,
                style: T.body(
                  12,
                  height: 1.2,
                  color: color ?? (d == today ? c.ink : c.muted),
                  weight: color != null || on || d == today
                      ? FontWeight.w700
                      : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.c);
  final Layl c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      MoonWheel._centre,
      MoonWheel._radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 32
        ..color = c.lattice.withValues(alpha: c.lattice.a * .7),
    );
    KhatamPainter(
      c.lattice,
      radius: 98,
      center: MoonWheel._centre,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_WheelPainter old) => old.c != c;
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    Widget item(String text, Color color, {bool ring = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: ring ? 11 : 7,
          height: ring ? 11 : 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ring ? null : color,
            border: ring ? Border.all(color: color, width: 2) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          textScaler: TextScaler.noScaling,
          style: T.body(12, color: c.muted),
        ),
      ],
    );
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          item(tr.legendFast, c.gold),
          const SizedBox(width: 16),
          item(tr.legendFriday, c.friday),
          const SizedBox(width: 16),
          item(tr.legendWhite, c.fill, ring: true),
        ],
      ),
    );
  }
}

/// The week of the chosen day, as seven small arches.
class _Week extends StatelessWidget {
  const _Week({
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
    final s = context.watch<SettingsBloc>().state;
    final monday = DateTime.utc(
      chosen.year,
      chosen.month,
      chosen.day - (chosen.weekday - 1),
    );
    return Row(
      children: [
        for (var w = 0; w < 7; w++) ...[
          if (w > 0) const SizedBox(width: 5),
          Expanded(
            child: _cell(
              c,
              DateTime.utc(monday.year, monday.month, monday.day + w),
              w,
              s.hijriShift,
              tablet: Room.of(context).isTablet,
            ),
          ),
        ],
      ],
    );
  }

  Widget _cell(Layl c, DateTime d, int w, int shift, {required bool tablet}) {
    final h = HijriDate.of(d.year, d.month, d.day, shift: shift);
    final plan = DayPlan.of(h, d.weekday), on = d == chosen;
    final color = _dayColor(c, plan, h);
    final ink = on ? Layl.onFill : c.ink;
    Widget sized(Widget child) => tablet
        ? SizedBox(height: 88, child: child)
        : AspectRatio(aspectRatio: 46 / 84, child: child);
    return Press(
      onTap: () => onChoose(d),
      label: tr.weekOf(tr.hijriDay(digits(h.day), h.monthName)),
      selected: on,
      excludeChild: true,
      child: sized(
        ArchBox(
          shoulder: 28,
          radius: 9,
          inner: 0,
          colors: on ? [c.fill, c.fill] : null,
          child: Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    weekdays[w][0],
                    style: T.body(12, color: on ? ink : c.muted),
                  ),
                  Text(
                    digits(h.day),
                    style: T.number(
                      17,
                      color: d == today && !on ? c.gold : ink,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color == null
                          ? Colors.transparent
                          : on
                          ? Layl.onFill
                          : color,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
    final reminds = dayReminds(day, plan, s);
    final list = amolsOn(h);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LaylCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                plan.title,
                style: T.display(20, color: c.ink, height: 1.25),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  text: plan.sub,
                  children: [
                    if (plan.source != null)
                      TextSpan(
                        text: ' ${plan.source!.cite}',
                        style: TextStyle(color: c.muted),
                      ),
                  ],
                ),
                style: T.body(15, color: c.soft),
              ),
            ],
          ),
        ),
        if (list.isNotEmpty) ...[
          const SizedBox(height: 10),
          AmolRows(list.take(3).toList()),
        ],
        if (list.length > 3)
          Align(
            alignment: Alignment.centerLeft,
            child: Transform.translate(
              offset: const Offset(-12, 0),
              child: TextLink(
                context.l10n.allOfDay(digits(list.length)),
                size: 14,
                onTap: () => context.push('/day/${dayKeyOf(day)}'),
              ),
            ),
          ),
        const SizedBox(height: 10),
        Group(
          children: [
            LinkRow(
              leading: Niche(child: LineIcon(LaylIcons.bell, color: c.gold)),
              title: context.l10n.remindEvening,
              trailing: LaylSwitch(
                key: const Key('day-remind'),
                on: reminds,
                label: context.l10n.remindEvening,
                onTap: () => context.read<SettingsBloc>().add(
                  DayReminderSet(dayKeyOf(day), on: !reminds),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GoldButton(
          context.l10n.openDay,
          onTap: () => context.push('/day/${dayKeyOf(day)}'),
        ),
      ],
    );
  }
}

/// What is special in the shown month: what holds all of it first, then by
/// date.
class _OfMonth extends StatelessWidget {
  const _OfMonth({required this.month, required this.onChoose});

  final HijriMonth month;
  final ValueChanged<DateTime> onChoose;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final list = specialDays(month.first, month.date(month.length), s);
    // What began in the month before is not of this one.
    list.removeWhere((d) => d.first.isBefore(month.first));
    final ordered = [
      ...list.where((d) => d.wholeMonth),
      ...list.where((d) => !d.wholeMonth),
    ];
    return Column(
      key: const Key('of-month'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(context.l10n.specialIn(month.name)),
        if (list.every((d) => d.everyMonth))
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Text(
              context.l10n.noAmolMonth(month.name),
              style: T.body(15, color: c.soft),
            ),
          ),
        Group(
          children: [
            for (final d in ordered)
              SpecialRow(d, onTap: () => onChoose(d.first)),
          ],
        ),
      ],
    );
  }
}

/// The special days of the coming year, without the weekly ones.
class _SpecialAhead extends StatelessWidget {
  const _SpecialAhead({required this.from});
  final DateTime from;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsBloc>().state;
    final list = specialDays(
      from,
      from.add(const Duration(days: 385)),
      s,
    ).where((d) => !d.onlyNewMoon).take(30).toList();
    final months = <int>{for (final d in list) d.starts.month};
    return Rise(
      order: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final m in months) ...[
            SectionHead(monthNames[m - 1]),
            Group(
              children: [
                for (final d in list)
                  if (d.starts.month == m)
                    SpecialRow(
                      d,
                      today: from,
                      onTap: () => context.push('/day/${dayKeyOf(d.first)}'),
                    ),
              ],
            ),
          ],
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
    final s = context.watch<SettingsBloc>().state;
    final list = <(DateTime, HijriDate, DayPlan)>[];
    for (var n = 0; list.length < 30; n++) {
      final d = DateTime.utc(from.year, from.month, from.day + n);
      final h = HijriDate.of(d.year, d.month, d.day, shift: s.hijriShift);
      final plan = DayPlan.of(h, d.weekday);
      if (plan.isSpecial) list.add((d, h, plan));
    }
    Widget row(DateTime d, HijriDate h, DayPlan plan) => LinkRow(
      leading: Niche(
        width: 46,
        height: 54,
        child: DayMoon(
          phase: Moon.phase(d.add(const Duration(hours: 18))),
          size: 26,
          white: h.isWhiteDay,
        ),
      ),
      title: plan.title,
      sub: '${tr.hijriDay(digits(h.day), h.monthName)}, ${longDate(d)}',
      onTap: () => context.push('/day/${dayKeyOf(d)}'),
    );
    final months = <int>{for (final (d, _, _) in list) d.month};
    return Rise(
      order: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final m in months) ...[
            SectionHead(monthNames[m - 1]),
            Group(
              children: [
                for (final (d, h, plan) in list)
                  if (d.month == m) row(d, h, plan),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
