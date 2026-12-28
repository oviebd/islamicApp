import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/screen.dart';
import '../../data/zikr.dart';
import '../clock/day_cubit.dart';
import '../dua/dua_header.dart';
import '../today/today_bloc.dart';
import 'zikr_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

class SetsScreen extends StatelessWidget {
  const SetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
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
            ? (s.id == 'after' ? l.saidAfter(v.latest.label) : l.saidToday)
            : n.dua > 0
            ? l.saidOf(digits(n.dua), digits(all))
            : l.stepsWhen(digits(all), s.when.tx),
        go: said
            ? l.sayAgain
            : n.dua > 0 || n.said > 0
            ? l.carryOn
            : l.begin,
        done: said,
      );
    }

    final top = at(now);
    return ScreenBody(
      tab: true,
      header: const DuaHeader(zikr: true),
      children: [
        const SizedBox(height: 16),
        Press(
          key: Key('set-${now.id}'),
          onTap: () => context.push('/count/${v.slotOf(now.id)}'),
          child: ArchBox(
            shoulder: 132,
            radius: 24,
            inner: 8,
            hero: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 62, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: c.glow, blurRadius: 26)],
                      ),
                      child: _FillMoon(size: 72, phase: top.phase),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      top.done ? l.doneTag : l.forThisHour,
                      style: T.body(14, color: c.gold, weight: FontWeight.w600),
                    ),
                    Text(
                      now.name.tx,
                      textAlign: TextAlign.center,
                      style: T.display(26, color: c.ink),
                    ),
                    Text(
                      top.line,
                      textAlign: TextAlign.center,
                      style: T.body(16, color: c.soft),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 34),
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
                            16,
                            color: Layl.onFill,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SectionHead(l.allSets),
        Rise(
          order: 0,
          child: Group(
            children: [
              for (final s in zikrSets.where((s) => s.id != now.id))
                LinkRow(
                  key: Key('set-${s.id}'),
                  leading: _niche(c, switch (s.id) {
                    'after' => LaylIcons.prayer,
                    'morning' => LaylIcons.sunup,
                    'evening' => LaylIcons.sundown,
                    _ => LaylIcons.bed,
                  }),
                  title: s.name.tx,
                  sub: at(s).line,
                  onTap: () => context.push('/count/${v.slotOf(s.id)}'),
                ),
              LinkRow(
                key: const Key('free'),
                leading: _niche(c, LaylIcons.ring),
                title: l.freeCounter,
                sub: l.anyPhrase,
                onTap: () => context.push('/free'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _niche(Layl c, String icon) =>
    Niche(child: LineIcon(icon, color: c.gold, size: 22));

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
