import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';

class PauseScreen extends StatefulWidget {
  const PauseScreen({super.key});

  @override
  State<PauseScreen> createState() => _PauseScreenState();
}

class _PauseScreenState extends State<PauseScreen> {
  static const _reasons = ['Period', 'Illness', 'Travel', 'A hard week'];
  static const _days = [0, 3, 7];
  String _why = '';
  int _len = 0;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final resting = v.facts.resting;
    final bloc = context.read<SettingsBloc>();
    TextStyle head([Color? color]) =>
        T.body(16, color: color ?? c.ink, weight: FontWeight.w600);
    Widget half(String title, String lines, [Color? color]) => Expanded(
      child: LaylCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: head(color)),
            const SizedBox(height: 6),
            Text(lines, style: T.body(15, color: c.soft, height: 1.7)),
          ],
        ),
      ),
    );
    return ScreenBody(
      bottom: GoldButton(
        resting ? 'End pause' : 'Start pause',
        onTap: () {
          bloc.add(
            resting
                ? const PauseEnded()
                : PauseStarted(
                    Pause(from: v.dayKey, days: _days[_len], why: _why),
                  ),
          );
          context.go('/today');
        },
      ),
      children: [
        PageHeader(
          title: 'Pause',
          sub: resting ? 'You are resting now' : 'Step back for a while',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 20),
        Text(
          'Rest without guilt. Nothing is counted as missed.',
          style: T.body(17, color: c.soft),
        ),
        if (!resting) ...[
          const SizedBox(height: 22),
          Text('Reason, if you like', style: head()),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final w in _reasons)
                ChoiceChipButton(
                  w,
                  on: _why == w,
                  onTap: () => setState(() => _why = _why == w ? '' : w),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('It stays on this phone.', style: T.body(14, color: c.muted)),
          const SizedBox(height: 20),
          Text('How long', style: head()),
          const SizedBox(height: 10),
          Segments(
            labels: const ['Until I end it', '3 days', '7 days'],
            index: _len,
            onChanged: (i) => setState(() => _len = i),
          ),
        ],
        const SizedBox(height: 24),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              half(
                'Steps back',
                'Fasting\nPrayer amols\nYour own amols\nSuhoor alarm',
              ),
              const SizedBox(width: 12),
              half('Stays', 'Zikr sets\nDua\nMoon and dates', c.gold),
            ],
          ),
        ),
      ],
    );
  }
}
