import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../data/zikr.dart';
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';
import '../today/today_bloc.dart';
import 'study_words.dart';
import 'zikr_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// One dua at a time: the words to read, and under them a small button that
/// counts, with a ring that fills.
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

  void _back() {
    _auto?.cancel();
    _zikr.add(DuaBack(widget.slot));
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
    final status = full
        ? context.l10n.full
        : said > 0
        ? context.l10n.moreLeft(digits(d.times - said))
        : d.times == 1
        ? context.l10n.onceTap
        : context.l10n.timesN(digits(d.times));
    final button = Semantics(
      button: true,
      label: context.l10n.countOne,
      value: context.l10n.saidOfTimes(digits(said), digits(d.times)),
      child: Press(
        key: const Key('count-one'),
        onTap: _tap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: part),
          duration: Duration(milliseconds: still ? 0 : 420),
          curve: Curves.easeOutCubic,
          builder: (_, p, _) => _CountButton(
            part: p,
            ring: _ring,
            child: ExcludeSemantics(
              child: Text(
                digits(said),
                key: const Key('count'),
                style: T.number(28, color: c.ink, weight: FontWeight.w500),
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        math.max(54, safe.top + 8),
        20,
        math.max(16, safe.bottom + 8),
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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedSwitcher(
                    duration: Duration(milliseconds: still ? 0 : 450),
                    switchInCurve: const Interval(.3, 1, curve: Curves.easeOut),
                    switchOutCurve: const Interval(.6, 1),
                    child: _Words(key: ValueKey(i), dua: d, said: said),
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
          // The way back stands beside what is left to say.
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: i == 0
                      ? null
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: TextLink(
                            '‹ ${context.l10n.previous}',
                            key: const Key('previous'),
                            size: 15,
                            onTap: _back,
                          ),
                        ),
                ),
              ),
              Expanded(
                flex: 2,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Center(
                    heightFactor: 1,
                    child: Text(
                      status,
                      textAlign: TextAlign.center,
                      style: T.body(14, color: c.soft),
                    ),
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: OutlineButton(
                  context.l10n.undoOne,
                  onTap: _undo,
                  pad: 8,
                ),
              ),
              const SizedBox(width: 14),
              button,
              const SizedBox(width: 14),
              Expanded(
                child: GoldButton(
                  i + 1 < _set.duas.length
                      ? context.l10n.next
                      : context.l10n.finish,
                  onTap: _next,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The words of one dua. After a count they go back to the top, to be read
/// again.
class _Words extends StatefulWidget {
  const _Words({super.key, required this.dua, required this.said});
  final Dua dua;
  final int said;

  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(_Words old) {
    super.didUpdateWidget(old);
    // The last count leaves the words where they are.
    final again = widget.said > old.said && widget.said < widget.dua.times;
    if (!again || !_scroll.hasClients || _scroll.offset == 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => SingleChildScrollView(
      controller: _scroll,
      padding: const EdgeInsets.only(top: 14, bottom: 28),
      child: ConstrainedBox(
        // Short words stand in the middle.
        constraints: BoxConstraints(
          minHeight: math.max(0, box.maxHeight - 42),
          minWidth: box.maxWidth,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [StudyWords(widget.dua)],
        ),
      ),
    ),
  );
}

/// A small round button. Its ring fills as the count goes up, and one more
/// ring runs out at each tap.
class _CountButton extends StatelessWidget {
  const _CountButton({
    required this.part,
    required this.ring,
    required this.child,
  });
  final double part;
  final Animation<double> ring;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return SizedBox.square(
      dimension: 76,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: ring,
            builder: (_, _) => ring.isAnimating
                ? Transform.scale(
                    scale: 1 + .3 * Curves.easeOut.transform(ring.value),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          width: 2,
                          color: c.fill.withValues(
                            alpha:
                                .8 * (1 - Curves.easeOut.transform(ring.value)),
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox(),
          ),
          DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.card),
          ),
          CircularProgressIndicator(
            value: part.clamp(0, 1),
            strokeWidth: 4,
            strokeAlign: BorderSide.strokeAlignInside,
            color: c.gold,
            backgroundColor: c.ring,
          ),
          Center(child: child),
        ],
      ),
    );
  }
}
