import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../data/settings.dart';
import '../../l10n/l10n.dart';
import 'hijri_card.dart';
import 'settings_bloc.dart';
import '../../l10n/content.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final bloc = context.read<SettingsBloc>();
    final l = context.l10n;
    final sizes = [
      l.sizeSmallest,
      l.sizeSmall,
      l.sizeNormal,
      l.sizeLarge,
      l.sizeLargest,
    ];
    TextStyle head() => T.body(16, color: c.ink, weight: FontWeight.w600);
    return ScreenBody(
      header: PageHeader(
        title: context.l10n.settingsTitle,
        sub: context.l10n.settingsSub,
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 20),
        Text(l.language, style: head()),
        const SizedBox(height: 8),
        Segments(
          // Each language is named in its own letters.
          labels: [l.languagePhone, 'English', 'বাংলা'],
          index: AppLanguage.values.indexOf(s.language),
          onChanged: (i) => bloc.add(LanguageChosen(AppLanguage.values[i])),
        ),
        const SizedBox(height: 16),
        Text(l.settingsLook, style: head()),
        const SizedBox(height: 8),
        Segments(
          labels: [l.lookAuto, l.lookDay, l.lookNight],
          index: Look.values.indexOf(s.look),
          onChanged: (i) => bloc.add(LookChosen(Look.values[i])),
        ),
        const SizedBox(height: 8),
        Text(l.lookAutoHint, style: T.body(14, color: c.muted)),
        const SizedBox(height: 16),
        LaylCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: Text(l.arabicSize, style: head())),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      sizes[s.arabicSize],
                      textAlign: TextAlign.end,
                      style: T.body(14, color: c.muted),
                    ),
                  ),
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
                label: l.arabicSizeLabel(sizes[s.arabicSize]),
                onChanged: (x) => bloc.add(ArabicSizeChosen(x.round())),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const HijriCard(),
        const SizedBox(height: 12),
        Group(
          joined: true,
          children: [
            for (final (name, value, path) in [
              (l.city, s.city.name.tx, '/location'),
              (l.prayerTimes, s.method.label, '/adjust'),
              (l.school, s.school.label, '/school'),
            ])
              LinkRow(
                title: name,
                value: value,
                onTap: () => context.push(path),
              ),
            LinkRow(
              title: l.wayOfPraying,
              sub: l.wayOfPrayingSub,
              onTap: () => context.push('/way'),
            ),
            LinkRow(
              title: l.showPoses,
              sub: l.showPosesSub,
              trailing: LaylSwitch(
                key: const Key('poses'),
                on: s.poses,
                label: l.showPoses,
                onTap: () => bloc.add(const PosesToggled()),
              ),
            ),
            LinkRow(
              title: l.vibrate,
              trailing: LaylSwitch(
                key: const Key('vibrate'),
                on: s.vibrate,
                label: l.vibrate,
                onTap: () => bloc.add(const VibrateToggled()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
