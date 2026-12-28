import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import 'settings_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _sizes = ['Smallest', 'Small', 'Normal', 'Large', 'Largest'];

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final v = context.watch<DayCubit>().state;
    final bloc = context.read<SettingsBloc>();
    final shift = s.hijriShift;
    TextStyle head() => T.body(16, color: c.ink, weight: FontWeight.w600);
    return ScreenBody(
      children: [
        PageHeader(
          title: 'Settings',
          sub: 'Kept on this phone',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 20),
        Text('Look', style: head()),
        const SizedBox(height: 8),
        Segments(
          labels: const ['Auto', 'Day', 'Night'],
          index: Look.values.indexOf(s.look),
          onChanged: (i) => bloc.add(LookChosen(Look.values[i])),
        ),
        const SizedBox(height: 8),
        Text(
          'Auto is day from sunrise and night from Maghrib.',
          style: T.body(14, color: c.muted),
        ),
        const SizedBox(height: 16),
        LaylCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Arabic size', style: head()),
                  Text(_sizes[s.arabicSize], style: T.body(14, color: c.muted)),
                ],
              ),
              SizedBox(
                height: 74,
                child: Center(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 250),
                    style: T.arabic(
                      34.0 + (s.arabicSize - 2) * 4,
                      color: c.ink,
                    ),
                    child: const Text(
                      'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
                      textDirection: TextDirection.rtl,
                      locale: Locale('ar'),
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
              LaylSlider(
                key: const Key('arabic-size'),
                value: s.arabicSize.toDouble(),
                max: 4,
                divisions: 4,
                label: 'Arabic size, ${_sizes[s.arabicSize]}',
                onChanged: (x) => bloc.add(ArabicSizeChosen(x.round())),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Group(
          joined: true,
          children: [
            for (final (name, value, path) in [
              ('City', s.city.name, '/location'),
              ('Prayer times', s.method.label, '/adjust'),
              ('School', s.school.label, '/school'),
            ])
              LinkRow(
                title: name,
                value: value,
                onTap: () => context.push(path),
              ),
            LinkRow(
              title: 'Hijri date correction',
              sub: 'Today is ${v.hijri.day} ${v.hijri.monthName}',
              trailing: Row(
                children: [
                  RoundButton(
                    key: const Key('hijri-less'),
                    inCard: true,
                    icon: LaylIcons.minus,
                    label: 'One day earlier',
                    onTap: () => bloc.add(HijriShifted(shift - 1)),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text(
                      shift > 0
                          ? '+$shift'
                          : shift < 0
                          ? '−${-shift}'
                          : '0',
                      key: const Key('hijri-shift'),
                      textAlign: TextAlign.center,
                      style: T.number(19, color: c.ink),
                    ),
                  ),
                  RoundButton(
                    key: const Key('hijri-more'),
                    inCard: true,
                    icon: LaylIcons.plus,
                    label: 'One day later',
                    onTap: () => bloc.add(HijriShifted(shift + 1)),
                  ),
                ],
              ),
            ),
            LinkRow(
              title: 'Your way of praying',
              sub: 'Hands, sitting and finger in the pictures',
              onTap: () => context.push('/way'),
            ),
            LinkRow(
              title: 'Show poses',
              sub: 'A plain figure in the steps of a prayer',
              trailing: LaylSwitch(
                key: const Key('poses'),
                on: s.poses,
                label: 'Show poses',
                onTap: () => bloc.add(const PosesToggled()),
              ),
            ),
            LinkRow(
              title: 'Vibrate on each count',
              trailing: LaylSwitch(
                key: const Key('vibrate'),
                on: s.vibrate,
                label: 'Vibrate on each count',
                onTap: () => bloc.add(const VibrateToggled()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
