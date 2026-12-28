import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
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
          sub: resting
              ? 'Paused now'
              : 'Set extra good deeds aside for a while',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 20),
        HeroArch(
          shoulder: 80,
          star: null,
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
          child: Column(
            children: [
              LineIcon(LaylIcons.pause, size: 34, color: c.gold),
              const SizedBox(height: 8),
              Text(
                'Pause your extra deeds',
                textAlign: TextAlign.center,
                style: T.display(22, color: c.ink),
              ),
              Text(
                'This does not change your obligatory prayers or '
                'Ramadan fasts.',
                textAlign: TextAlign.center,
                style: T.body(16, color: c.soft),
              ),
            ],
          ),
        ),
        if (!resting) ...[
          const SizedBox(height: 22),
          Text('Reason, if you like', style: head()),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, w) in _reasons.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Press(
                      onTap: () => setState(() => _why = _why == w ? '' : w),
                      selected: _why == w,
                      child: ArchBox(
                        shoulder: 44,
                        radius: 12,
                        inner: 4,
                        on: _why == w,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 116),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 38, 4, 10),
                            child: Column(
                              children: [
                                LineIcon(
                                  [
                                    LaylIcons.drop,
                                    LaylIcons.heart,
                                    LaylIcons.travel,
                                    LaylIcons.bed,
                                  ][i],
                                  size: 24,
                                  color: c.gold,
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  w,
                                  textAlign: TextAlign.center,
                                  style: T.body(
                                    14,
                                    color: _why == w ? c.gold : c.ink,
                                    weight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text('It stays on this phone.', style: T.body(14, color: c.muted)),
          if (Pause.makeUp(_why) case final note?) ...[
            const SizedBox(height: 6),
            Text(note, style: T.body(15, color: c.soft)),
          ],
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
                'Paused',
                'Voluntary fasts\nVoluntary prayers\nYour own amols\n'
                    'Their alarms',
              ),
              const SizedBox(width: 12),
              half('Still here', 'Ramadan\nDhikr\nDua\nMoon and dates', c.gold),
            ],
          ),
        ),
      ],
    );
  }
}
