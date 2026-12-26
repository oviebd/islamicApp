import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/screen.dart';
import '../../data/zikr.dart';
import '../clock/day_cubit.dart';
import '../settings/look_button.dart';
import '../today/today_bloc.dart';
import 'zikr_bloc.dart';

class SetsScreen extends StatelessWidget {
  const SetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final z = context.watch<ZikrBloc>().state;
    final done = context.watch<TodayBloc>().state.done;
    final now = zikrSet(v.zikrNow);
    ({double phase, String line, String go, bool done}) at(ZikrSet s) {
      final slot = v.slotOf(s.id), n = z.of(slot), all = s.duas.length;
      final said = done.contains(slot);
      return (
        phase: said ? 180 : z.part(slot) * 180,
        line: said
            ? (s.id == 'after'
                  ? 'Said after ${v.latest.label}'
                  : 'Said for today')
            : n.dua > 0
            ? '${n.dua} of $all said'
            : '$all steps. ${s.when}',
        go: said
            ? 'Say it again'
            : n.dua > 0 || n.said > 0
            ? 'Carry on'
            : 'Begin',
        done: said,
      );
    }

    final top = at(now);
    return ScreenBody(
      tab: true,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Zikr', style: T.display(28, color: c.ink)),
            ),
            const LookButton(),
          ],
        ),
        const SizedBox(height: 18),
        Press(
          key: Key('set-${now.id}'),
          onTap: () => context.push('/count/${v.slotOf(now.id)}'),
          child: Container(
            constraints: const BoxConstraints(minHeight: 186),
            decoration: BoxDecoration(
              color: c.sheet,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.line),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  right: 20,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: c.glow,
                          blurRadius: 26,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: _FillMoon(size: 128, phase: top.phase),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 156, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Tag(top.done ? 'Done' : 'For this hour'),
                      ),
                      const SizedBox(height: 12),
                      Text(now.name, style: T.display(26, color: c.ink)),
                      const SizedBox(height: 6),
                      Text(top.line, style: T.body(14, color: c.soft)),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 44),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: c.fill,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Center(
                            widthFactor: 1,
                            heightFactor: 1,
                            child: Text(
                              top.go,
                              style: T.body(
                                14,
                                color: Layl.onFill,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final (i, s) in zikrSets.where((s) => s.id != now.id).indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          Rise(
            order: i,
            child: _SetRow(
              key: Key('set-${s.id}'),
              mark: _FillMoon(size: 42, phase: at(s).phase),
              title: s.name,
              sub: at(s).line,
              onTap: () => context.push('/count/${v.slotOf(s.id)}'),
            ),
          ),
        ],
        const SizedBox(height: 20),
        _SetRow(
          key: const Key('free'),
          mark: CustomPaint(
            size: const Size.square(42),
            painter: _BeadsIcon(c.fill),
          ),
          title: 'Free counter',
          sub: 'Any phrase, any number',
          onTap: () => context.push('/free'),
        ),
      ],
    );
  }
}

/// A small moon that fills as the set is said.
class _FillMoon extends StatelessWidget {
  const _FillMoon({required this.size, required this.phase});
  final double size, phase;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: phase),
    duration: Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 700,
    ),
    curve: Curves.easeOutCubic,
    builder: (_, p, _) => MoonDisc(size: size, phase: p),
  );
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    super.key,
    required this.mark,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final Widget mark;
  final String title, sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 70),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.line),
        ),
        child: Row(
          children: [
            mark,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: T.body(16, color: c.ink, weight: FontWeight.w600),
                  ),
                  Text(sub, style: T.body(13, color: c.muted)),
                ],
              ),
            ),
            LineIcon(LaylIcons.next, size: 18, color: c.ink),
          ],
        ),
      ),
    );
  }
}

class _BeadsIcon extends CustomPainter {
  const _BeadsIcon(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    for (var i = 0; i < 11; i++) {
      final a = i * math.pi / 5.5;
      canvas.drawCircle(
        Offset(17 * math.sin(a), -17 * math.cos(a)),
        i == 0 ? 4.6 : 3.6,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_BeadsIcon old) => old.color != color;
}
