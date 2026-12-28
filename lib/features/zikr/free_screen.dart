import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../data/zikr.dart';
import '../settings/settings_bloc.dart';
import 'zikr_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// A string of 33 beads for any phrase.
class FreeScreen extends StatelessWidget {
  const FreeScreen({super.key});

  static const _targets = [33, 100, 0];

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final z = context.watch<ZikrBloc>().state;
    final bloc = context.read<ZikrBloc>();
    final still = MediaQuery.disableAnimationsOf(context);
    final total = z.totals[z.phrase] ?? 0;
    final of = z.target == 0
        ? context.l10n.openCount
        : z.freeFull
        ? context.l10n.complete
        : context.l10n.ofTarget(digits(z.target));
    return ScreenBody(
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Segments(
            labels: [digits(33), digits(100), context.l10n.openTarget],
            index: math.max(0, _targets.indexOf(z.target)),
            onChanged: (i) => bloc.add(TargetChosen(_targets[i])),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextLink(
              context.l10n.startAgain,
              onTap: () => bloc.add(const FreeReset()),
            ),
          ),
        ],
      ),
      header: PageHeader(
        title: context.l10n.freeCounter,
        sub: total == 0
            ? context.l10n.anyPhrase
            : context.l10n.totalToday(digits(total)),
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 18),
        SizedBox(
          height: 44,
          child: OverflowBox(
            maxWidth: MediaQuery.sizeOf(context).width,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: freePhrases.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChipButton(
                freePhrases[i].$1.tx,
                on: i == z.phrase,
                onTap: () => bloc.add(PhraseChosen(i)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        LaylCard(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: SizedBox(
            height: 58,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                freePhrases[z.phrase].$2,
                textDirection: TextDirection.rtl,
                locale: const Locale('ar'),
                style: T.arabic(36, color: c.ink, height: 1.6),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ArchBox(
          shoulder: 140,
          radius: 24,
          inner: 8,
          hero: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 50, 18, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 330),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Semantics(
                    button: true,
                    label: context.l10n.countOne,
                    value: '${digits(z.free)} $of',
                    child: Press(
                      key: const Key('beads'),
                      onTap: () {
                        if (z.freeFull) return;
                        if (context.read<SettingsBloc>().state.vibrate) {
                          z.free + 1 == z.target
                              ? HapticFeedback.mediumImpact()
                              : HapticFeedback.selectionClick();
                        }
                        bloc.add(const FreeCounted());
                      },
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: z.free.toDouble()),
                        duration: Duration(milliseconds: still ? 0 : 350),
                        curve: const Cubic(.3, 1.3, .5, 1),
                        builder: (_, turn, child) => CustomPaint(
                          painter: _BeadsPainter(z.free, turn, c),
                          child: child,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              digits(z.free),
                              key: const Key('free-count'),
                              style: T.number(
                                76,
                                color: c.ink,
                                weight: FontWeight.w200,
                                height: 1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(of, style: T.body(16, color: c.soft)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BeadsPainter extends CustomPainter {
  _BeadsPainter(this.n, this.turn, this.c);
  final int n;
  final double turn;
  final Layl c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / 330);
    final thread = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = c.ring;
    canvas.drawCircle(Offset.zero, 142, thread);
    final part = n % 33, full = n > 0 && part == 0;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = c.gold;
    for (var i = 0; i < 33; i++) {
      final a = (i + 1 - turn) * 2 * math.pi / 33;
      final at = Offset(142 * math.sin(a), -142 * math.cos(a));
      final r = (i + 1) % 11 == 0 ? 11.0 : 9.0;
      canvas
        ..drawCircle(
          at,
          r,
          Paint()..color = full || i < part ? c.fill : c.sheet,
        )
        ..drawCircle(at, r, edge);
    }
    canvas.drawPath(
      Path()
        ..moveTo(0, -112)
        ..lineTo(-7, -101)
        ..lineTo(7, -101)
        ..close(),
      Paint()..color = c.gold,
    );
  }

  @override
  bool shouldRepaint(_BeadsPainter old) =>
      old.n != n || old.turn != turn || old.c != c;
}
