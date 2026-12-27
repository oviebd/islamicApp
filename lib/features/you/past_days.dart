import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/star.dart';
import '../../data/day_view.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';
import '../today/today_bloc.dart';
import 'week_cubit.dart';

/// Gives what is under it the last four weeks.
class PastDays extends StatelessWidget {
  const PastDays({super.key, required this.child});
  final Widget child;

  /// The weeks, with today straight from its own bloc.
  static WeekState of(BuildContext context) {
    final w = context.watch<WeekCubit>().state;
    final today = context.watch<DayCubit>().state.today.date;
    return w.withDay(
      w.thisWeek + today.weekday - 1,
      context.watch<TodayBloc>().state.done,
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (x) =>
        WeekCubit(x.read<Store>(), x.read<DayCubit>().state.today.date),
    child: Builder(
      builder: (x) => BlocListener<TodayBloc, TodayState>(
        listener: (x, _) =>
            x.read<WeekCubit>().refresh(x.read<DayCubit>().state.today.date),
        child: child,
      ),
    ),
  );
}

/// One day of one amol. A tap marks it, or takes the mark away.
class DayStar extends StatelessWidget {
  const DayStar({
    super.key,
    required this.week,
    required this.id,
    required this.day,
    required this.label,
  });

  final WeekState week;
  final String id, label;

  /// Its place in [week].
  final int day;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsBloc>().state;
    final now =
        week.thisWeek + context.watch<DayCubit>().state.today.date.weekday - 1;
    final f = DayFacts.of(week.day(day), s);
    final rests = f.resting && !s.amol(id).staysInPause;
    final open = f.has(id) && !rests, on = week.has(id, day);
    return Semantics(
      button: open && day <= now,
      enabled: open && day <= now,
      toggled: on,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: !open || day > now
            ? null
            : day == now
            ? () => context.read<TodayBloc>().add(
                AmolTicked(context.read<DayCubit>().state.slotOf(id)),
              )
            : () => context.read<WeekCubit>().correct(id, day),
        child: SizedBox(
          height: 52,
          child: Center(
            child: Opacity(
              opacity: on
                  ? 1
                  : !open
                  ? .12
                  : day > now
                  ? .4
                  : 1,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: on ? 1 : 0),
                duration: Duration(
                  milliseconds: MediaQuery.disableAnimationsOf(context)
                      ? 0
                      : 350,
                ),
                builder: (_, x, _) =>
                    StarMark(value: x, size: 25, tick: false, stroke: 1.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How often it was done, said without a zero, a streak or a missed day.
String keptLine(int days) => switch (days) {
  0 => 'Nothing marked yet. One small start is enough.',
  1 => 'Done on 1 day in these four weeks.',
  _ => 'Done on $days days in these four weeks.',
};

/// The last four weeks of one amol, a star for each day. An amol that is not
/// on the list shows them only when there is something to show.
class FourWeeks extends StatelessWidget {
  const FourWeeks(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) => PastDays(child: _Grid(id));
}

class _Grid extends StatelessWidget {
  const _Grid(this.id);
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), w = PastDays.of(context);
    final n = [
      for (var i = 0; i < w.done.length; i++)
        if (w.has(id, i)) i,
    ].length;
    if (n == 0 && !context.watch<SettingsBloc>().state.mine.contains(id)) {
      return const SizedBox();
    }
    return LaylCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              keptLine(n),
              key: const Key('kept'),
              style: T.body(15, color: c.ink, weight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in weekdays)
                Expanded(
                  child: Text(
                    d[0],
                    textAlign: TextAlign.center,
                    style: T.body(12, color: c.muted),
                  ),
                ),
            ],
          ),
          for (var r = 0; r < w.done.length; r += 7)
            Row(
              children: [
                for (var i = r; i < r + 7; i++)
                  Expanded(
                    child: DayStar(
                      key: Key('past-$i'),
                      week: w,
                      id: id,
                      day: i,
                      label: longDate(w.day(i)),
                    ),
                  ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 2, 6, 8),
            child: Text(
              'Tap a star to correct a past day.',
              style: T.body(13, color: c.muted),
            ),
          ),
        ],
      ),
    );
  }
}
