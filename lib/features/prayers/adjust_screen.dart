import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/time_text.dart';
import '../../data/day_view.dart';
import '../../data/jamaah.dart';
import '../../data/prayer_repository.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../reminders/reminder_cubit.dart';
import '../settings/settings_bloc.dart';
import 'prayers_screen.dart' show prayerIcon;

class AdjustScreen extends StatefulWidget {
  const AdjustScreen({super.key, this.jamaah = false});

  /// Opens on the times of the mosque.
  final bool jamaah;

  @override
  State<AdjustScreen> createState() => _AdjustScreenState();
}

class _AdjustScreenState extends State<AdjustScreen> {
  late bool _jamaah = widget.jamaah;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final bloc = context.read<SettingsBloc>();
    final s = context.watch<SettingsBloc>().state;
    final d = context.watch<DayCubit>().state.today;
    final raw = context.read<PrayerRepository>().day(
      s,
      d.date.year,
      d.date.month,
      d.date.day,
      adjusted: false,
    );
    return ScreenBody(
      bottom: _jamaah
          ? null
          : SizedBox(
              width: double.infinity,
              child: OutlineButton(
                'Back to calculated times',
                onTap: () => bloc.add(const TimesReset()),
              ),
            ),
      children: [
        PageHeader(
          title: 'Adjust times',
          sub: _jamaah
              ? 'When your mosque starts'
              : 'Moves the time everywhere in the app',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 18),
        Segments(
          labels: const ['Adhan', 'Jamaah'],
          index: _jamaah ? 1 : 0,
          onChanged: (i) => setState(() => _jamaah = i == 1),
        ),
        const SizedBox(height: 16),
        if (_jamaah)
          const _Mosque()
        else ...[
          Rise(
            order: 0,
            child: Group(
              children: [
                for (final p in Prayer.values)
                  _Stepper(
                    prayer: p,
                    time: d.of(p),
                    note: s.adjustOf(p) == 0
                        ? 'As calculated'
                        : '${s.adjustOf(p) > 0 ? '+' : '−'}${s.adjustOf(p).abs()}'
                              ' min from ${hm(raw.of(p))}',
                    onStep: (n) => bloc.add(PrayerAdjusted(p, n)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Method',
            style: T.body(16, color: c.ink, weight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          MethodChips(selected: s.method, scroll: true),
          const SizedBox(height: 20),
          Text(
            'Asr',
            style: T.body(16, color: c.ink, weight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Segments(
            labels: const ['Earlier', 'Later, Hanafi'],
            index: s.laterAsr ? 1 : 0,
            onChanged: (i) => bloc.add(AsrChosen(later: i == 1)),
          ),
        ],
      ],
    );
  }
}

/// The next start of [g] from today on, with its day. The start is null when a
/// fixed time falls outside the time of the prayer.
({PrayerDay day, DateTime? start}) nextJamaah(
  Gathering g,
  Jamaah time,
  DayCubit days,
) {
  final d = days.state.today.date;
  DateTime plus(int n) => DateTime.utc(d.year, d.month, d.day + n);
  var n = 0;
  while (!g.isOn(plus(n).weekday)) {
    n++;
  }
  final day = days.dayOf(plus(n));
  return (
    day: day,
    start: time.on(day, g.prayer, days.dayOf(plus(n + 1)).fajr),
  );
}

/// When the mosque starts each prayer.
class _Mosque extends StatelessWidget {
  const _Mosque();

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    context.watch<DayCubit>();
    final refused = context.watch<ReminderCubit>().state == false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Group(children: [for (final g in Gathering.values) _JamaahCard(g)]),
        const SizedBox(height: 14),
        Text(
          refused
              ? 'Your phone does not allow reminders yet. Allow them under '
                    'Reminders.'
              : 'Set a time, and the app reminds you ${s.jamaahLead} minutes '
                    'before it.',
          style: T.body(15, color: refused ? c.gold : c.muted),
        ),
        Transform.translate(
          offset: const Offset(-12, 0),
          child: TextLink(
            'Open Reminders',
            onTap: () => context.push('/centre'),
          ),
        ),
      ],
    );
  }
}

class _JamaahCard extends StatelessWidget {
  const _JamaahCard(this.g);
  final Gathering g;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final bloc = context.read<SettingsBloc>();
    final time = context.watch<SettingsBloc>().state.jamaah[g];
    final days = context.read<DayCubit>();
    final next = nextJamaah(g, time ?? const Jamaah.after(0), days);
    final day = next.day, start = next.start;
    void set(Jamaah? t) => bloc.add(JamaahSet(g, t));
    Jamaah suggest({required bool fixed}) =>
        Jamaah.suggest(g, day.of(g.prayer), fixed: fixed);
    final note = time == null
        ? 'Not set'
        : time.fixed
        ? 'Every ${g == Gathering.jumuah ? 'Friday' : 'day'}'
        : '${time.minutes} min after adhan';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LineIcon(prayerIcon(g.prayer), size: 22, color: c.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.label,
                      style: T.body(16, color: c.ink, weight: FontWeight.w600),
                    ),
                    Text(note, style: T.body(14, color: c.muted)),
                  ],
                ),
              ),
              if (time != null) ...[
                const SizedBox(width: 8),
                TimeText(
                  start ?? DateTime.utc(2000, 1, 1, 0, time.minutes),
                  style: T.number(19, color: c.ink),
                ),
                const SizedBox(width: 12),
                RoundButton(
                  key: Key('jamaah-${g.name}-less'),
                  inCard: true,
                  icon: LaylIcons.minus,
                  label: '${g.label} jamaah earlier',
                  onTap: () => set(time.moved(-Jamaah.step)),
                ),
                const SizedBox(width: 8),
                RoundButton(
                  key: Key('jamaah-${g.name}-more'),
                  inCard: true,
                  icon: LaylIcons.plus,
                  label: '${g.label} jamaah later',
                  onTap: () => set(time.moved(Jamaah.step)),
                ),
              ],
            ],
          ),
          if (time != null && start == null) ...[
            const SizedBox(height: 8),
            Text(
              'Outside the time of ${g.prayer.label}, which starts at '
              '${hm(day.of(g.prayer))}. No reminder comes while it is.',
              style: T.body(14, color: c.gold),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChipButton(
                'Not set',
                key: Key('jamaah-${g.name}-none'),
                on: time == null,
                onTap: () => set(null),
              ),
              ChoiceChipButton(
                'After adhan',
                key: Key('jamaah-${g.name}-after'),
                on: time != null && !time.fixed,
                onTap: () {
                  if (time == null || time.fixed) set(suggest(fixed: false));
                },
              ),
              ChoiceChipButton(
                'Fixed time',
                key: Key('jamaah-${g.name}-fixed'),
                on: time != null && time.fixed,
                onTap: () {
                  if (time == null || !time.fixed) set(suggest(fixed: true));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.prayer,
    required this.time,
    required this.note,
    required this.onStep,
  });

  final Prayer prayer;
  final DateTime time;
  final String note;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      child: Row(
        children: [
          LineIcon(prayerIcon(prayer), size: 22, color: c.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.label,
                  style: T.body(16, color: c.ink, weight: FontWeight.w600),
                ),
                Text(note, style: T.body(14, color: c.muted)),
              ],
            ),
          ),
          TimeText(time, style: T.number(19, color: c.ink)),
          const SizedBox(width: 12),
          RoundButton(
            key: Key('${prayer.name}-less'),
            inCard: true,
            icon: LaylIcons.minus,
            label: '${prayer.label} earlier',
            onTap: () => onStep(-1),
          ),
          const SizedBox(width: 8),
          RoundButton(
            key: Key('${prayer.name}-more'),
            inCard: true,
            icon: LaylIcons.plus,
            label: '${prayer.label} later',
            onTap: () => onStep(1),
          ),
        ],
      ),
    );
  }
}

class MethodChips extends StatelessWidget {
  const MethodChips({super.key, required this.selected, this.scroll = false});

  final Method selected;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final m in Method.values)
        ChoiceChipButton(
          m.label,
          on: m == selected,
          onTap: () => context.read<SettingsBloc>().add(MethodChosen(m)),
        ),
    ];
    if (!scroll) return Wrap(spacing: 8, runSpacing: 8, children: chips);
    return SizedBox(
      height: 44,
      child: OverflowBox(
        maxWidth: MediaQuery.sizeOf(context).width,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: chips.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) => chips[i],
        ),
      ),
    );
  }
}
