import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/star.dart';
import '../../data/day_view.dart';
import '../../data/moon.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';
import '../today/today_bloc.dart';

/// What a kept fast of this day counts for.
Set<String> fastIds(DayFacts f) {
  final why = f.fastReasons;
  if (why.isEmpty) return const {};
  if (why.first == 'ramadan') return const {'ramadan'};
  return why.toSet();
}

/// The next [count] days this person would fast, after [from].
List<(DateTime, DayFacts)> nextFasts(
  DateTime from,
  Settings s, {
  int count = 3,
}) => [
  for (var n = 1; n < 60; n++)
    if (DateTime.utc(from.year, from.month, from.day + n) case final d)
      if (DayFacts.of(d, s) case final f when f.isFastDay) (d, f),
].take(count).toList();

/// Friday is not fasted alone, outside Ramadan.
String? fridayNote(DateTime d, Settings s) {
  DayFacts at(int n) =>
      DayFacts.of(DateTime.utc(d.year, d.month, d.day + n), s);
  final f = at(0);
  if (!f.isFriday || f.fastReasons.isEmpty) return null;
  // Ramadan, Ashura and Arafah are fasted for themselves, on whatever day.
  if (!f.fastReasons.contains('white-days')) return null;
  if (at(-1).isFastDay) {
    return 'You fast on Thursday too, so Friday is not fasted alone. Bukhari 1985';
  }
  if (at(1).isFastDay) {
    return 'You fast on Saturday too, so Friday is not fasted alone. Bukhari 1985';
  }
  return 'Do not fast Friday alone. Add Thursday or Saturday. Bukhari 1985';
}

class FastingScreen extends StatelessWidget {
  const FastingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final done = context.watch<TodayBloc>().state.done;
    final bloc = context.read<SettingsBloc>();
    final still = MediaQuery.disableAnimationsOf(context);

    // Until Maghrib this is about today, after it about tomorrow.
    final by = v.now.isBefore(v.today.maghrib);
    final day = by ? v.today : v.tomorrow, f = by ? v.facts : v.tomorrowFacts;
    final part = by
        ? v.now.difference(v.today.fajr).inSeconds /
              v.today.maghrib.difference(v.today.fajr).inSeconds
        : 0.0;
    final target = by ? v.today.maghrib : v.tomorrow.fajr;
    final what = f.isFastDay
        ? (by ? 'Iftar in' : 'Suhoor ends in')
        : (by ? 'Maghrib in' : 'Fajr in');
    final name = f.fastName, word = by ? 'today' : 'tomorrow';
    final title = name == null
        ? (f.hijri.noFasting ? 'No fasting $word' : 'No fast planned $word')
        : by
        ? name
        : 'Tomorrow, $name';
    final why = f.makeUp != null
        ? f.makeUp!
        : f.resting && !f.hijri.isRamadan
        ? 'Voluntary fasts are paused.'
        : f.hijri.isEid
        ? 'Eid Mubarak. There is no fasting today.'
        : f.hijri.noFasting
        ? 'These are days of eating and drinking. Muslim 1141'
        : name == null
        ? 'The next ones are below.'
        : !by
        ? 'Make the intention tonight and set your alarm.'
        : f.isWhiteDay && f.isMondayOrThursday
        ? 'One fast, two reasons. Both are counted.'
        : 'May Allah accept it.';

    final ids = fastIds(v.facts);
    final canKeep =
        ids.isNotEmpty && v.facts.isFastDay && !v.now.isBefore(v.today.asr);
    final kept = ids.isNotEmpty && done.containsAll(ids);
    final keepLine = by
        ? 'I fasted today'
        : 'I fasted on ${weekdays[v.facts.weekday - 1]}';
    final list = nextFasts(day.date, s);
    final note = [
      day.date,
      for (final x in list) x.$1,
    ].map((d) => fridayNote(d, s)).nonNulls.firstOrNull;
    // The alarm belongs to the next Fajr of a fast.
    final alarmDay = !by && f.isFastDay
        ? v.tomorrow
        : list.isEmpty
        ? null
        : context.read<DayCubit>().dayOf(list.first.$1);

    return ScreenBody(
      children: [
        PageHeader(
          title: 'Fasting day',
          sub: '${v.hijri}',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 10),
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 350,
              height: 330,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: still ? part : 0, end: part),
                      duration: Duration(milliseconds: still ? 0 : 1100),
                      curve: const Cubic(.2, .8, .2, 1),
                      builder: (_, p, _) =>
                          CustomPaint(painter: _FastArc(p, by, c)),
                    ),
                  ),
                  Positioned(
                    left: 60,
                    right: 60,
                    top: 160,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Text(what, style: T.body(16, color: c.soft)),
                          Text(
                            countdown(target.difference(v.now)),
                            style: T.number(
                              44,
                              color: c.ink,
                              weight: FontWeight.w300,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Fajr ${hm(day.fajr)}', style: T.body(14, color: c.muted)),
            Text(
              'Maghrib ${hm(day.maghrib)}',
              style: T.body(14, color: c.muted),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: T.display(22, color: c.ink, height: 1.25),
        ),
        const SizedBox(height: 4),
        Text(
          why,
          textAlign: TextAlign.center,
          style: T.body(16, color: c.soft),
        ),
        if (canKeep) ...[
          const SizedBox(height: 12),
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
            decoration: c.surface(on: kept),
            child: Row(
              children: [
                StarButton(
                  key: const Key('keep'),
                  done: kept,
                  label: keepLine,
                  onTap: () {
                    if (s.vibrate) HapticFeedback.lightImpact();
                    context.read<TodayBloc>().add(
                      AmolsMarked(ids, done: !kept),
                    );
                  },
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    keepLine,
                    style: T.body(17, color: c.ink, weight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (alarmDay != null) ...[
          const SizedBox(height: 10),
          LaylCard(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Suhoor alarm ${hm(alarmDay.fajr.subtract(Duration(minutes: s.suhoorLead)))}',
                        style: T.body(
                          16,
                          color: c.ink,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    LaylSwitch(
                      key: const Key('suhoor'),
                      on: s.suhoorAlarm,
                      label: 'Suhoor alarm',
                      onTap: () => bloc.add(const SuhoorAlarmToggled()),
                    ),
                  ],
                ),
                Row(
                  children: [
                    for (final (i, n) in const [30, 45, 60].indexed) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChipButton(
                          '$n',
                          on: s.suhoorLead == n,
                          onTap: () => bloc.add(SuhoorLeadChosen(n)),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Minutes before Fajr, on every day you fast',
                  style: T.body(14, color: c.muted),
                ),
              ],
            ),
          ),
        ],
        const SectionHead('Next fasts'),
        Group(
          children: [
            for (final (d, x) in list)
              LinkRow(
                leading: Niche(
                  child: MoonDisc(
                    size: 24,
                    phase: Moon.phase(d.add(const Duration(hours: 18))),
                  ),
                ),
                title: x.fastName!,
                sub: '${longDate(d)}, ${x.hijri.day} ${x.hijri.monthName}',
                onTap: () => context.push('/day/${dayKeyOf(d)}'),
              ),
          ],
        ),
        if (note != null) ...[
          const SizedBox(height: 8),
          Text(note, style: T.body(14, color: c.muted)),
        ],
      ],
    );
  }
}

/// The sun travels from Fajr to Maghrib over the fast, along an arch.
class _FastArc extends CustomPainter {
  _FastArc(this.part, this.up, this.c);
  final double part;
  final bool up;
  final Layl c;

  @override
  void paint(Canvas canvas, Size size) {
    final path = archTrail(const Rect.fromLTWH(31, 26, 288, 262), 150);
    KhatamPainter(
      c.lattice,
      radius: 74,
      center: const Offset(175, 205),
    ).paint(canvas, size);
    Paint line(Color color, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawPath(path, line(c.ring, 4));
    final p = part.clamp(0.0, 1.0);
    final m = path.computeMetrics().first;
    if (p > 0) canvas.drawPath(m.extractPath(0, m.length * p), line(c.fill, 5));
    final sun = m.getTangentForOffset(m.length * p)!.position;
    final a = up ? 1.0 : .35;
    canvas
      ..drawCircle(
        sun,
        22,
        Paint()
          ..color = const Color(0xFFF2AE2E).withValues(alpha: .5 * a)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawCircle(sun, 16, Paint()..color = c.sheet.withValues(alpha: a))
      ..drawCircle(
        sun,
        13,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFE9A8).withValues(alpha: a),
              const Color(0xFFF2AE2E).withValues(alpha: a),
            ],
          ).createShader(Rect.fromCircle(center: sun, radius: 13)),
      );
  }

  @override
  bool shouldRepaint(_FastArc old) =>
      old.part != part || old.up != up || old.c != c;
}
