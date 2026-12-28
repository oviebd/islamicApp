import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/screen.dart';
import '../../data/day_view.dart';
import '../clock/day_cubit.dart';
import 'zikr_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// A quiet finish: a full moon, a line, and what opens next.
class SaidScreen extends StatefulWidget {
  const SaidScreen({super.key, required this.slot});
  final String slot;

  @override
  State<SaidScreen> createState() => _SaidScreenState();
}

class _SaidScreenState extends State<SaidScreen>
    with SingleTickerProviderStateMixin {
  late final _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_a.value > 0 || _a.isAnimating) return;
    MediaQuery.disableAnimationsOf(context) ? _a.value = 1 : _a.forward();
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final set = ZikrState.setOf(widget.slot);
    final next = switch (set.id) {
      'morning' => context.l10n.nextEvening(hm(v.today.asr)),
      'evening' => context.l10n.nextSleep(hm(v.today.isha)),
      'sleep' => context.l10n.nextMorning(hm(v.tomorrow.fajr)),
      _ => context.l10n.nextPrayer,
    };
    final grow = CurvedAnimation(
      parent: _a,
      curve: const Interval(0, .42, curve: Cubic(.2, .8, .2, 1)),
    );
    final side = math.min(342.0, MediaQuery.sizeOf(context).height * .42);
    return ScreenBody(
      bottom: Column(
        children: [
          GoldButton(
            context.l10n.backToToday,
            onTap: () => context.go('/today'),
          ),
          const SizedBox(height: 8),
          TextLink(context.l10n.otherSets, onTap: () => context.go('/zikr')),
        ],
      ),
      children: [
        ArchBox(
          shoulder: 200,
          radius: 26,
          inner: 9,
          hero: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 30),
            child: Column(
              children: [
                const StarTip(),
                SizedBox(
                  height: side * 1.05,
                  child: AnimatedBuilder(
                    animation: _a,
                    builder: (_, _) => Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: Size.square(side),
                          painter: _SquaresPainter(_a.value * 2.6, c.gold),
                        ),
                        Opacity(
                          opacity: grow.value.clamp(0, 1),
                          child: Transform.scale(
                            scale: .7 + .3 * grow.value,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: c.glow,
                                    blurRadius: 60,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: MoonDisc(size: side / 2, pale: c.isDay),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.completedSet(set.name.tx),
                  textAlign: TextAlign.center,
                  style: T.display(32, color: c.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  next,
                  textAlign: TextAlign.center,
                  style: T.body(17, color: c.soft),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Three pairs of squares that draw themselves around the moon.
class _SquaresPainter extends CustomPainter {
  _SquaresPainter(this.seconds, this.color);
  final double seconds;
  final Color color;

  static const _sets = [(93.0, 0.0), (105.0, 22.5), (117.0, 0.0)];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / 342);
    for (final (j, (a, turn)) in _sets.indexed) {
      final t = Curves.easeInOut.transform(
        ((seconds - .15 - j * .28) / 1.8).clamp(0, 1),
      );
      if (t == 0) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: .8 - .22 * j);
      for (final r in [turn, turn + 45]) {
        final square = Path()
          ..addRect(Rect.fromCircle(center: Offset.zero, radius: a));
        final m = square.computeMetrics().first;
        canvas
          ..save()
          ..rotate(r * math.pi / 180)
          ..drawPath(m.extractPath(0, m.length * t), paint)
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(_SquaresPainter old) =>
      old.seconds != seconds || old.color != color;
}
