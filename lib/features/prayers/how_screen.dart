import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../data/duas.dart';
import '../../data/prayer_poses.dart';
import '../../data/prayers.dart';
import '../clock/day_cubit.dart';
import '../dua/dua_text.dart';
import '../settings/settings_bloc.dart';
import 'pose_view.dart';
import 'prayer_page.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// A walk through one prayer, one step on each page. For learning, not for use
/// while praying.
class HowScreen extends StatefulWidget {
  const HowScreen({super.key, required this.id});
  final String id;

  @override
  State<HowScreen> createState() => _HowScreenState();
}

class _HowScreenState extends State<HowScreen> {
  int _at = 0;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    final g = findGuide(widget.id) ?? prayerGuides.first;
    final form = g.form ?? PrayerForm.two, steps = form.steps;
    final s = steps[_at], last = _at == steps.length - 1;
    final rakah = form.rakahAt(_at);
    final settings = context.watch<SettingsBloc>().state;
    final poses = settings.poses
        ? posesFor(s.play, settings.way, twoSittings: form.twoSittings)
        : null;
    return ScreenBody(
      // A new step starts at its top.
      key: ValueKey(_at),
      bottom: Row(
        children: [
          if (_at > 0) ...[
            Expanded(
              child: OutlineButton(
                l.previous,
                onTap: () => setState(() => _at--),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: !last
                ? GoldButton(l.next, onTap: () => setState(() => _at++))
                : !g.fard
                ? GoldButton(l.done, onTap: () => context.pop())
                : GoldButton(
                    l.dhikrAfterIt,
                    onTap: () => context.pushReplacement(
                      '/count/'
                      '${context.read<DayCubit>().state.slotOf('after')}',
                    ),
                  ),
          ),
        ],
      ),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: g.name.tx,
            sub: l.stepOfAll(digits(_at + 1), digits(steps.length)),
            onBack: () => context.pop(),
          ),
          const SizedBox(height: 16),
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < steps.length; i++)
                  Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: i <= _at
                            ? c.fill
                            : c.ring.withValues(alpha: .45),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      children: [
        const SizedBox(height: 22),
        if (_at == 0) ...[const LearnFromTeacher(), const SizedBox(height: 18)],
        if (s.only) ...[
          Align(alignment: Alignment.centerLeft, child: Tag(l.onlyThis)),
          const SizedBox(height: 8),
        ],
        // "Second rakah" already says it.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            Text(s.name.tx, style: T.display(28, color: c.ink)),
            if (rakah != null && form.count > 1 && !s.name.endsWith('rakah'))
              Tag(l.rakahOf(digits(rakah), digits(form.count))),
          ],
        ),
        if (poses != null) ...[const SizedBox(height: 10), PoseCard(poses)],
        const SizedBox(height: 8),
        Text(s.act.tx, style: T.body(17, color: c.ink, height: 1.5)),
        const SizedBox(height: 4),
        Text(s.source.cite, style: T.body(14, color: c.muted)),
        for (final w in s.words) ...[
          const SizedBox(height: 12),
          DuaText(findDua(w)!, named: true),
        ],
        if (s.differ.isNotEmpty) ...[
          const SizedBox(height: 14),
          SchoolsDiffer(s.differ),
        ],
        const SizedBox(height: 14),
        if (_at > 0)
          Text(
            l.firstIdea,
            style: T.body(15, color: c.gold, weight: FontWeight.w600),
          ),
        const SizedBox(height: 4),
        ContentNote(sounds: s.words.isNotEmpty),
      ],
    );
  }
}
