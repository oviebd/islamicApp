import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/time_text.dart';
import '../../data/day_view.dart';
import '../../data/prayer_repository.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';
import 'prayers_screen.dart' show prayerIcon;

class AdjustScreen extends StatefulWidget {
  const AdjustScreen({super.key});

  @override
  State<AdjustScreen> createState() => _AdjustScreenState();
}

class _AdjustScreenState extends State<AdjustScreen> {
  bool _jamaah = false;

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
      bottom: SizedBox(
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
        const SizedBox(height: 10),
        const SizedBox(height: 6),
        Rise(
          order: 0,
          child: Group(
            children: [
              for (final p in Prayer.values)
                _Stepper(
                  prayer: p,
                  time: _jamaah
                      ? d.of(p).add(Duration(minutes: s.jamaah[p] ?? 0))
                      : d.of(p),
                  note: _jamaah
                      ? '${s.jamaah[p] ?? 0} min after adhan'
                      : s.adjustOf(p) == 0
                      ? 'As calculated'
                      : '${s.adjustOf(p) > 0 ? '+' : '−'}${s.adjustOf(p).abs()}'
                            ' min from ${hm(raw.of(p))}',
                  onStep: (n) => bloc.add(
                    _jamaah ? JamaahAdjusted(p, n * 5) : PrayerAdjusted(p, n),
                  ),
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
