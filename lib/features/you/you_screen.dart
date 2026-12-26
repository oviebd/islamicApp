import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/star.dart';
import '../../data/amols.dart';
import '../../data/day_view.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';
import '../today/today_bloc.dart';
import 'week_cubit.dart';

/// One kind sentence about the week. It never speaks of a broken streak.
String weekLine(WeekState w, Settings s, DateTime today) {
  final facts = [for (var i = 0; i < 7; i++) DayFacts.of(w.day(i), s)];
  final now = today.weekday - 1;
  if (facts[now].resting) {
    return 'You are resting. These days stay blank, not missed.';
  }
  (String, int, int)? best;
  for (final id in s.three) {
    var kept = 0, all = 0;
    for (var i = 0; i <= now; i++) {
      final done = w.has(id, i);
      // Today counts once it is done, and never against anyone.
      if (facts[i].resting || !facts[i].has(id) || (i == now && !done)) {
        continue;
      }
      all++;
      if (done) kept++;
    }
    if (all == 0) continue;
    if (best == null ||
        kept > best.$2 ||
        (kept == best.$2 && kept / all > best.$2 / best.$3)) {
      best = (id, kept, all);
    }
  }
  if (best == null || best.$2 == 0) {
    return 'A new week. One small thing is enough.';
  }
  return '${amolById(best.$1).short}, ${best.$2} of ${best.$3} '
      '${best.$3 == 1 ? 'day' : 'days'} so far. Small and regular.';
}

class YouScreen extends StatelessWidget {
  const YouScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (x) =>
        WeekCubit(x.read<Store>(), x.read<DayCubit>().state.today.date),
    child: Builder(
      builder: (x) => MultiBlocListener(
        listeners: [
          BlocListener<TodayBloc, TodayState>(
            listener: (x, _) => x.read<WeekCubit>().refresh(
              x.read<DayCubit>().state.today.date,
            ),
          ),
        ],
        child: const _You(),
      ),
    ),
  );
}

class _You extends StatelessWidget {
  const _You();

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final stored = context.watch<WeekCubit>().state;
    final done = context.watch<TodayBloc>().state.done;
    final now = v.today.date.weekday - 1;
    // Today comes straight from its own bloc.
    final w = WeekState(stored.monday, [
      for (var i = 0; i < 7; i++) i == now ? done : stored.done[i],
    ]);
    final a = w.day(0), b = w.day(6);
    String month(DateTime d) => monthNames[d.month - 1];
    final range = a.month == b.month
        ? '${a.day} to ${b.day} ${month(b)}'
        : '${a.day} ${month(a)} to ${b.day} ${month(b)}';
    return ScreenBody(
      tab: true,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('This week', style: T.display(28, color: c.ink)),
                  const SizedBox(height: 4),
                  Text(range, style: T.body(14, color: c.muted)),
                ],
              ),
            ),
            const LookButton(),
          ],
        ),
        const SizedBox(height: 18),
        LaylCard(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 96),
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        weekdays[i][0],
                        textAlign: TextAlign.center,
                        style: T.body(
                          12,
                          color: i == now ? c.gold : c.muted,
                          weight: i == now ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                ],
              ),
              for (final id in s.three)
                Row(
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(
                        amolById(id).short,
                        style: T.body(
                          13,
                          color: c.ink,
                          weight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ),
                    for (var i = 0; i < 7; i++)
                      Expanded(child: _star(context, w, s, id, i, now)),
                  ],
                ),
              if (s.three.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Choose one small deed to begin.',
                    style: T.body(15, color: c.soft),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          weekLine(w, s, v.today.date),
          style: T.body(16, color: c.soft, height: 1.5),
        ),
        const SizedBox(height: 14),
        for (final (title, sub, path) in [
          ('My amols', '${s.three.length} chosen', '/my-amols'),
          ('Reminders', 'Every reminder in one list', '/centre'),
          (
            'Pause',
            v.facts.resting
                ? 'You are resting now'
                : 'Period, illness, travel, or a hard week',
            '/pause',
          ),
          ('Settings', 'Look, city, method, Arabic size', '/settings'),
          ('Sources and reviewers', 'Who checked what', '/sources'),
        ])
          LinkRow(title: title, sub: sub, onTap: () => context.push(path)),
      ],
    );
  }

  Widget _star(
    BuildContext context,
    WeekState w,
    Settings s,
    String id,
    int i,
    int now,
  ) {
    final f = DayFacts.of(w.day(i), s);
    final rests = f.resting && amolById(id).kind != AmolKind.zikr;
    final open = f.has(id) && !rests, on = w.has(id, i);
    return Semantics(
      button: open && i <= now,
      toggled: on,
      label: '${amolById(id).name}, ${weekdays[i]}',
      child: GestureDetector(
        key: Key('week-$id-$i'),
        behavior: HitTestBehavior.opaque,
        onTap: !open || i > now
            ? null
            : i == now
            ? () => context.read<TodayBloc>().add(
                AmolTicked(context.read<DayCubit>().state.slotOf(id)),
              )
            : () => context.read<WeekCubit>().correct(id, i),
        child: SizedBox(
          height: 52,
          child: Center(
            child: Opacity(
              opacity: on
                  ? 1
                  : !open
                  ? .12
                  : i > now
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
