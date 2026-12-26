import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/amols.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';
import 'add_amol.dart';

/// One deed, fully explained and fully sourced.
class AmolScreen extends StatelessWidget {
  const AmolScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), a = amolById(id);
    final s = context.watch<SettingsBloc>().state;
    final mine = s.three.contains(id);
    void toggle() => toggleAmol(context, id);
    final season = a.season.name;
    return ScreenBody(
      bottom: mine
          ? OutlineButton('In your three. Take out', onTap: toggle)
          : GoldButton('Add to my three', onTap: toggle),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RoundButton(
              icon: LaylIcons.back,
              iconSize: 22,
              label: 'Back',
              onTap: () => context.pop(),
            ),
            RoundButton(
              icon: LaylIcons.share,
              label: 'Share',
              onTap: () => context.push('/share/$id'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerLeft,
          child: Tag(season[0].toUpperCase() + season.substring(1)),
        ),
        const SizedBox(height: 10),
        Text(a.name, style: T.display(30, color: c.ink)),
        const SizedBox(height: 6),
        Text(a.when, style: T.body(15, color: c.muted)),
        const SizedBox(height: 16),
        Text(a.what, style: T.body(16, color: c.ink, height: 1.5)),
        const SizedBox(height: 8),
        Text(a.why, style: T.body(16, color: c.soft, height: 1.5)),
        if (a.kind == AmolKind.zikr) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ChoiceChipButton(
              'Open the counter',
              on: false,
              onTap: () => context.push(
                '/count/${context.read<DayCubit>().state.slotOf(id)}',
              ),
            ),
          ),
        ],
        const SizedBox(height: 22),
        Text(
          'Sources',
          style: T.body(15, color: c.ink, weight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in a.sources)
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: c.edge),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    r,
                    style: T.body(14, color: c.ink, weight: FontWeight.w500),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          a.grade.line,
          style: a.grade == Grade.differ
              ? T.body(14, color: c.gold, weight: FontWeight.w600)
              : T.body(14, color: c.muted),
        ),
        const SizedBox(height: 16),
        LinkRow(
          title: 'Your school',
          sub: s.school == School.notSure
              ? 'All four. Waiting for reviewers'
              : '${s.school.label}. Waiting for a reviewer',
          onTap: () => context.push('/schools?amol=$id'),
        ),
        LinkRow(
          title: 'Remind me',
          sub: a.remind,
          trailing: a.reminds
              ? LaylSwitch(
                  key: const Key('remind'),
                  on: s.reminders.contains(id),
                  label: 'Remind me of ${a.name}',
                  onTap: () =>
                      context.read<SettingsBloc>().add(ReminderToggled(id)),
                )
              : const SizedBox(),
        ),
        LinkRow(
          title: 'Report an error',
          bold: false,
          onTap: () => context.push('/report?amol=$id'),
        ),
      ],
    );
  }
}
