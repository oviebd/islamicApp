import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../data/prayer_poses.dart';
import '../../data/prayer_way.dart';
import '../../data/settings.dart';
import '../settings/settings_bloc.dart';
import 'pose_view.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// Where the ways of praying part. The person picks by picture. No way is
/// called better, and no school is named before a scholar has signed it.
class WayScreen extends StatelessWidget {
  const WayScreen({super.key, this.signed = signedBy});
  final Map<School, String> signed;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    final way = context.select<SettingsBloc, PrayerWay>((b) => b.state.way);
    final bloc = context.read<SettingsBloc>();
    return ScreenBody(
      header: PageHeader(
        title: l.wayOfPraying,
        sub: l.waySub,
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 18),
        const LearnFromTeacher(),
        const SizedBox(height: 14),
        Text(l.wayIntro, style: T.body(17, color: c.ink, height: 1.5)),
        if (signed.isEmpty) ...[
          const SizedBox(height: 8),
          Text(l.waySchoolWait, style: T.body(15, color: c.muted)),
        ] else ...[
          SectionHead(l.bySchool),
          for (final MapEntry(key: school, value: by) in signed.entries) ...[
            PickTile(
              title: school.label,
              sub: l.signedBy(by),
              on: way == schoolWays[school],
              onTap: () => bloc.add(SchoolWayChosen(school)),
            ),
            const SizedBox(height: 8),
          ],
        ],
        for (final part in WayPart.values) ...[
          SectionHead(part.title.tx),
          PickTile(
            title: l.notSure,
            sub: l.showEveryWay,
            on: way.chosen[part] == null,
            onTap: () => bloc.add(WayChosen(part, null)),
          ),
          const SizedBox(height: 10),
          PoseGrid(
            auto: false,
            shown: [for (final (_, s) in picturesOf(part)) s],
            selected: switch (way.chosen[part]) {
              final choice? => part.choices.indexOf(choice),
              null => null,
            },
            onPick: (i) => bloc.add(WayChosen(part, part.choices[i])),
          ),
        ],
      ],
    );
  }
}
