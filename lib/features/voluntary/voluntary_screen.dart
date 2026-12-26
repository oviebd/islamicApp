import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/screen.dart';
import '../../data/day_view.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';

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
    final isha = v.today.isha, fajr = v.tomorrow.fajr, last = v.lastThird;
    bool between(DateTime a, DateTime b) =>
        !v.now.isBefore(a) && v.now.isBefore(b);
    // On the shortest nights the last third starts before Isha.
    final span = fajr.difference(isha).inSeconds;
    double at(DateTime t) => (t.difference(isha).inSeconds / span).clamp(0, 1);
    final list = <_Prayer>[
      (
        id: 'tahajjud',
        name: 'Tahajjud',
        when: '${hm(last)} to ${hm(fajr)} is best',
        now: between(last, fajr),
        what: 'Pray after sleeping, in pairs, then make dua.',
        why:
            'The best prayer after the obligatory ones. Dua is answered in the '
            'last third of the night.',
        source: 'Muslim 1163',
      ),
      (
        id: 'witr',
        name: 'Witr',
        when: '${hm(isha)} to ${hm(fajr)}',
        now: between(isha, fajr),
        what:
            'Make an odd-numbered prayer the last one of the night. Pray it '
            'before sleep if you may not wake.',
        why: 'The prayer that closes the night.',
        source: 'Bukhari 998',
      ),
      (
        id: 'duha',
        name: 'Duha',
        when: 'After sunrise, before Dhuhr',
        now: between(
          v.today.sunrise.add(const Duration(minutes: 20)),
          v.today.dhuhr.subtract(const Duration(minutes: 10)),
        ),
        what: 'Pray at least two rakahs in the forenoon.',
        why: 'It counts as charity for every joint of the body.',
        source: 'Muslim 720',
      ),
      (
        id: 'rawatib',
        name: '12 rakahs of sunnah',
        when: 'Around the five prayers',
        now: false,
        what: 'Pray 12 voluntary rakahs over the day and night.',
        why: 'A house in Paradise.',
        source: 'Muslim 728',
      ),
    ];
    return ScreenBody(
      children: [
        PageHeader(
          title: 'Voluntary prayers',
          sub: 'Tonight in ${s.city.name}',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 20),
        LaylCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Isha ${hm(isha)}', style: T.body(13, color: c.muted)),
                  Text('Fajr ${hm(fajr)}', style: T.body(13, color: c.muted)),
                ],
              ),
              const SizedBox(height: 10),
              _NightBar(
                third: at(last),
                now: between(isha, fajr) ? at(v.now).clamp(.02, .98) : null,
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Last third from ${hm(last)}. ',
                      style: T.body(14, color: c.ink, weight: FontWeight.w600),
                    ),
                    const TextSpan(
                      text: 'The best part of the night for prayer and dua.',
                    ),
                  ],
                ),
                style: T.body(14, color: c.soft),
              ),
            ],
          ),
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

class _NightBar extends StatelessWidget {
  const _NightBar({required this.third, required this.now});
  final double third;
  final double? now;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return LayoutBuilder(
      builder: (_, box) => SizedBox(
        height: 16,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.ring,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Positioned(
              left: box.maxWidth * third,
              right: 0,
              top: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.fill,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            if (now case final now?)
              Positioned(
                left: box.maxWidth * now - 16,
                top: -8,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: c.sheet,
                    shape: BoxShape.circle,
                  ),
                  child: const MoonDisc(size: 26),
                ),
              ),
          ],
        ),
      ),
    );
  }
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
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            p.name,
                            style: T.body(
                              16,
                              color: c.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                          Text(p.when, style: T.body(13, color: c.muted)),
                        ],
                      ),
                    ),
                    if (p.now) ...[
                      const Tag('Open now'),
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
                        Text(p.what, style: T.body(15, color: c.soft)),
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
                          style: T.body(14, color: c.soft),
                        ),
                        Row(
                          children: [
                            Transform.translate(
                              offset: const Offset(-12, 0),
                              child: TextLink(
                                'Full detail',
                                onTap: () => context.push('/amol/${p.id}'),
                              ),
                            ),
                            const Spacer(),
                            if (reminds case final on?) ...[
                              Text(
                                'Remind me',
                                style: T.body(14, color: c.ink),
                              ),
                              const SizedBox(width: 8),
                              LaylSwitch(
                                on: on,
                                label: 'Remind me of ${p.name}',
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
