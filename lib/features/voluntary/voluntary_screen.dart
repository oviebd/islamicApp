import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/day_view.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

typedef _Prayer = ({
  String id,
  String name,
  String when,
  bool now,
  String what,
  String why,
  String source,
});

/// When each window is open tonight, and how to pray it.
class VoluntaryScreen extends StatefulWidget {
  const VoluntaryScreen({super.key, this.open = 'tahajjud'});
  final String open;

  @override
  State<VoluntaryScreen> createState() => _VoluntaryScreenState();
}

class _VoluntaryScreenState extends State<VoluntaryScreen> {
  late String _open = widget.open;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final l = context.l10n;
    final isha = v.today.isha, fajr = v.tomorrow.fajr, last = v.lastThird;
    bool between(DateTime a, DateTime b) =>
        !v.now.isBefore(a) && v.now.isBefore(b);
    // On the shortest nights the last third starts before Isha.
    final span = fajr.difference(isha).inSeconds;
    double at(DateTime t) => (t.difference(isha).inSeconds / span).clamp(0, 1);
    final list = <_Prayer>[
      (
        id: 'tahajjud',
        name: l.tahajjud,
        when: l.bestTime(hm(last), hm(fajr)),
        now: between(last, fajr),
        what: l.tahajjudWhat,
        why: l.tahajjudWhy,
        source: 'Muslim 1163'.cite,
      ),
      (
        id: 'witr',
        name: l.witr,
        when: l.fromTo(hm(isha), hm(fajr)),
        now: between(isha, fajr),
        what: l.witrWhat,
        why: l.witrWhy,
        source: 'Bukhari 998'.cite,
      ),
      (
        id: 'duha',
        name: l.duhaName,
        when: l.duhaWhen,
        now: v.isDuha,
        what: l.duhaWhat,
        why: l.duhaWhy,
        source: 'Muslim 720'.cite,
      ),
      (
        id: 'rawatib',
        name: l.rawatibTitle,
        when: l.aroundFive,
        now: false,
        what: l.rawatibWhat,
        why: l.rawatibWhy,
        source: 'Muslim 728'.cite,
      ),
    ];
    return ScreenBody(
      header: PageHeader(
        title: l.voluntaryPrayers,
        sub: l.tonightIn(s.city.name.tx),
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 20),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 350,
            height: 274,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _NightArch(
                      at(last),
                      between(isha, fajr) ? at(v.now).clamp(.02, .98) : null,
                      c,
                    ),
                  ),
                ),
                Positioned(
                  left: 70,
                  right: 70,
                  top: 96,
                  bottom: 34,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: 210,
                      child: Column(
                        children: [
                          LineIcon(LaylIcons.moon, size: 26, color: c.gold),
                          const SizedBox(height: 6),
                          Text(
                            l.lastThirdHead,
                            style: T.body(15, color: c.soft),
                          ),
                          Text(
                            hm(last),
                            style: T.number(
                              34,
                              color: c.ink,
                              weight: FontWeight.w300,
                            ),
                          ),
                          Text(
                            l.bestPart,
                            textAlign: TextAlign.center,
                            style: T.body(14, color: c.soft),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l.prayerName(l.isha, hm(isha)),
              style: T.body(14, color: c.muted),
            ),
            Text(
              l.prayerName(l.fajr, hm(fajr)),
              style: T.body(14, color: c.muted),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final (i, p) in list.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          Rise(
            order: i,
            child: _PrayerCard(
              prayer: p,
              open: _open == p.id,
              onTap: () => setState(() => _open = _open == p.id ? '' : p.id),
              reminds: p.id == 'rawatib' ? null : s.reminders.contains(p.id),
              onRemind: () =>
                  context.read<SettingsBloc>().add(ReminderToggled(p.id)),
            ),
          ),
        ],
      ],
    );
  }
}

/// The night as an arch from Isha to Fajr, its last third in gold.
class _NightArch extends CustomPainter {
  _NightArch(this.third, this.now, this.c);
  final double third;
  final double? now;
  final Layl c;

  @override
  void paint(Canvas canvas, Size size) {
    final path = archTrail(const Rect.fromLTWH(30, 30, 290, 236), 130);
    final m = path.computeMetrics().first;
    Paint line(Color color, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas
      ..drawPath(path, line(c.ring, 5))
      ..drawPath(m.extractPath(m.length * third, m.length), line(c.fill, 6));
    if (now case final now?) {
      final at = m.getTangentForOffset(m.length * now)!.position;
      canvas
        ..drawCircle(at, 8, Paint()..color = c.bg)
        ..drawCircle(at, 8, line(c.fill, 2.5));
    }
  }

  @override
  bool shouldRepaint(_NightArch old) =>
      old.third != third || old.now != now || old.c != c;
}

class _PrayerCard extends StatelessWidget {
  const _PrayerCard({
    required this.prayer,
    required this.open,
    required this.onTap,
    required this.reminds,
    required this.onRemind,
  });

  final _Prayer prayer;
  final bool open;
  final bool? reminds;
  final VoidCallback onTap, onRemind;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), p = prayer;
    final still = MediaQuery.disableAnimationsOf(context);
    final time = Duration(milliseconds: still ? 0 : 320);
    return LaylCard(
      color: p.now ? c.cardOn : null,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: open,
            child: Press(
              key: Key('voluntary-${p.id}'),
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    IconNiche(switch (p.id) {
                      'tahajjud' => LaylIcons.bed,
                      'witr' => LaylIcons.moon,
                      'duha' => LaylIcons.sunup,
                      _ => LaylIcons.prayer,
                    }),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            p.name,
                            style: T.body(
                              17,
                              color: c.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                          Text(p.when, style: T.body(14, color: c.muted)),
                        ],
                      ),
                    ),
                    if (p.now) ...[
                      Tag(context.l10n.openNowTag),
                      const SizedBox(width: 12),
                    ],
                    AnimatedRotation(
                      turns: open ? .5 : 0,
                      duration: time,
                      child: LineIcon(
                        'M6 9l6 6 6-6',
                        stroke: 1.8,
                        color: c.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: time,
            curve: const Cubic(.2, .8, .2, 1),
            alignment: Alignment.topCenter,
            child: !open
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.what, style: T.body(16, color: c.soft)),
                        const SizedBox(height: 6),
                        Text.rich(
                          TextSpan(
                            text: '${p.why} ',
                            children: [
                              TextSpan(
                                text: p.source,
                                style: TextStyle(color: c.muted),
                              ),
                            ],
                          ),
                          style: T.body(15, color: c.soft),
                        ),
                        Row(
                          children: [
                            Transform.translate(
                              offset: const Offset(-12, 0),
                              child: TextLink(
                                context.l10n.fullDetail,
                                onTap: () => context.push('/amol/${p.id}'),
                              ),
                            ),
                            if (reminds == null) const Spacer(),
                            if (reminds case final on?) ...[
                              Expanded(
                                child: Text(
                                  context.l10n.remindMe,
                                  textAlign: TextAlign.end,
                                  style: T.body(15, color: c.ink),
                                ),
                              ),
                              const SizedBox(width: 8),
                              LaylSwitch(
                                on: on,
                                label: context.l10n.remindMeOf(p.name),
                                onTap: onRemind,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
