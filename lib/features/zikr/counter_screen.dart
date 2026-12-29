import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/moon_disc.dart';
import '../../data/zikr.dart';
import '../dua/arabic_words.dart';
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';
import '../today/today_bloc.dart';
import 'zikr_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// One dua at a time. The moon fills as the count goes up.
class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key, required this.slot});

  final String slot;

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen>
    with SingleTickerProviderStateMixin {
  late final _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final _zikr = context.read<ZikrBloc>();
  late final _set = ZikrState.setOf(widget.slot);
  Timer? _auto;

  @override
  void initState() {
    super.initState();
    final done = context.read<TodayBloc>().state.done.contains(widget.slot);
    _zikr.add(SetOpened(widget.slot, done: done));
  }

  @override
  void dispose() {
    _auto?.cancel();
    _ring.dispose();
    super.dispose();
  }

  void _tap() {
    final n = _zikr.state.of(widget.slot);
    if (n.dua >= _set.duas.length) return;
    final times = _set.duas[n.dua].times;
    if (n.said >= times) return;
    final full = n.said + 1 == times;
    if (context.read<SettingsBloc>().state.vibrate) {
      full ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    }
    if (!MediaQuery.disableAnimationsOf(context)) _ring.forward(from: 0);
    _zikr.add(Counted(widget.slot));
    if (full) _auto = Timer(const Duration(milliseconds: 900), _next);
  }

  void _undo() {
    _auto?.cancel();
    _zikr.add(CountUndone(widget.slot));
  }

  void _next() {
    _auto?.cancel();
    if (!mounted) return;
    final last = _zikr.state.of(widget.slot).dua + 1 >= _set.duas.length;
    _zikr.add(DuaPassed(widget.slot));
    if (!last) return;
    context.read<TodayBloc>().add(AmolDone(widget.slot));
    context.pushReplacement('/said/${widget.slot}');
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final n = context.watch<ZikrBloc>().state.of(widget.slot);
    final still = MediaQuery.disableAnimationsOf(context);
    final i = math.min(n.dua, _set.duas.length - 1);
    final d = _set.duas[i];
    // After the last dua the full moon stays while the screen leaves.
    final said = n.dua > i ? d.times : n.said;
    final full = said >= d.times, part = said / d.times;
    final safe = MediaQuery.paddingOf(context);
    final high = MediaQuery.sizeOf(context).height;
    final wide = MediaQuery.sizeOf(context).width;
    // Long words get the screen, and the moon goes down between the buttons.
    final long = d.arabic.length >= 80;
    final moon = long
        ? (wide < 360 ? 60.0 : 78.0)
        : math.min(
            d.times >= 33 ? 236.0 : 158.0,
            high * (high < 600 ? .22 : .28),
          );
    final status = full
        ? context.l10n.full
        : said > 0
        ? context.l10n.moreLeft(digits(d.times - said))
        : d.times == 1
        ? context.l10n.onceTap
        : context.l10n.timesN(digits(d.times));
    final of = context.l10n.saidOfTimes(digits(said), digits(d.times));
    final button = Center(
      child: Semantics(
        button: true,
        label: context.l10n.countOne,
        value: of,
        child: Press(
          key: const Key('moon'),
          onTap: _tap,
          child: AnimatedContainer(
            duration: Duration(milliseconds: still ? 0 : 500),
            curve: Curves.easeInOut,
            width: moon,
            height: moon,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: part),
              duration: Duration(milliseconds: still ? 0 : 420),
              curve: Curves.easeOutCubic,
              builder: (_, p, _) => _CountingMoon(part: p, ring: _ring),
            ),
          ),
        ),
      ),
    );
    // The narrow buttons beside the small moon have room for one word.
    final undo = OutlineButton(
      long ? context.l10n.undo : context.l10n.undoOne,
      onTap: _undo,
      pad: 8,
    );
    final next = GoldButton(
      i + 1 < _set.duas.length ? context.l10n.next : context.l10n.finish,
      onTap: _next,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        math.max(54, safe.top + 8),
        24,
        math.max(32, safe.bottom + 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: _set.name.tx,
            sub: context.l10n.saidOfTimes(
              digits(i + 1),
              digits(_set.duas.length),
            ),
            onBack: () => context.pop(),
            action: const LookButton(),
          ),
          const SizedBox(height: 14),
          ExcludeSemantics(
            child: Row(
              children: [
                for (var j = 0; j < _set.duas.length; j++) ...[
                  if (j > 0) const SizedBox(width: 5),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      height: 4,
                      decoration: BoxDecoration(
                        color: j < i || (j == i && full)
                            ? c.fill
                            : j == i
                            ? c.gold
                            : c.ring,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LaylCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedSwitcher(
                    duration: Duration(milliseconds: still ? 0 : 450),
                    switchInCurve: const Interval(.3, 1, curve: Curves.easeOut),
                    switchOutCurve: const Interval(.6, 1),
                    child: _Words(key: ValueKey(i), dua: d),
                  ),
                  // Long words fade out at the foot: there is more below.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 28,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [c.card.withValues(alpha: 0), c.card],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (long)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: undo),
                const SizedBox(width: 10),
                SizedBox(
                  width: wide < 360 ? 104 : 148,
                  child: ArchBox(
                    shoulder: 58,
                    radius: 20,
                    inner: 6,
                    hero: true,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 30, 8, 8),
                      child: Column(
                        children: [
                          button,
                          const SizedBox(height: 4),
                          Text(
                            full ? context.l10n.full : of,
                            key: const Key('count'),
                            textAlign: TextAlign.center,
                            style: T.number(
                              17,
                              color: c.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: next),
              ],
            )
          else ...[
            ArchBox(
              // A short screen keeps its room for the words.
              shoulder: high < 700 ? 40 : 110,
              radius: 24,
              inner: 8,
              hero: true,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, high < 700 ? 12 : 30, 16, 10),
                child: Column(
                  children: [
                    button,
                    const SizedBox(height: 10),
                    Text(
                      digits(said),
                      key: const Key('count'),
                      textAlign: TextAlign.center,
                      style: T.number(
                        56,
                        color: c.ink,
                        weight: FontWeight.w300,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      status,
                      textAlign: TextAlign.center,
                      style: T.body(16, color: c.soft),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: undo),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: next),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({super.key, required this.dua});
  final Dua dua;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return LayoutBuilder(
      builder: (_, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: box.maxHeight,
            minWidth: box.maxWidth,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ArabicWords(dua.arabic, ayat: dua.ayat),
              const SizedBox(height: 6),
              Text(
                dua.said.tx,
                textAlign: TextAlign.center,
                style: T.body(16, color: c.ink, weight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                dua.meaning.tx,
                textAlign: TextAlign.center,
                style: T.body(15, color: c.soft),
              ),
              const SizedBox(height: 4),
              Text(
                dua.source.cite,
                textAlign: TextAlign.center,
                style: T.body(14, color: c.muted),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// The large moon: a glow that grows, the shadow that leaves, and a ring that
/// runs out at each tap.
class _CountingMoon extends StatelessWidget {
  const _CountingMoon({required this.part, required this.ring});
  final double part;
  final Animation<double> ring;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return LayoutBuilder(
      builder: (_, box) {
        final size = box.maxWidth;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: .15 + part.clamp(0, 1) * .75,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: c.glow, blurRadius: 40)],
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: ring,
              builder: (_, _) => ring.isAnimating
                  ? Transform.scale(
                      scale: 1 + .3 * Curves.easeOut.transform(ring.value),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 2,
                            color: c.fill.withValues(
                              alpha:
                                  .8 *
                                  (1 - Curves.easeOut.transform(ring.value)),
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox(),
            ),
            MoonDisc(
              size: size - 8,
              phase: part * 180,
              pale: c.isDay,
              shadow: c.shade.withValues(alpha: .95),
              blur: size * .02,
            ),
            Container(
              width: size - 8,
              height: size - 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 1.5,
                  color: c.ring.withValues(alpha: .7),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
