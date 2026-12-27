import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/duas.dart';
import '../../data/share_repository.dart';
import '../settings/settings_bloc.dart';
import 'dua_text.dart';

/// One dua, to read. Nothing is counted or completed here.
class DuaPage extends StatelessWidget {
  const DuaPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final d = findDua(id) ?? duaGroups.first.duas.first;
    final saved = context.watch<SettingsBloc>().state.savedDuas.contains(d.id);
    void save() => context.read<SettingsBloc>().add(DuaSaved(d.id));
    return ScreenBody(
      bottom: saved
          ? OutlineButton('Saved. Take out', onTap: save)
          : GoldButton('Save', onTap: save),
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
              onTap: () => context.read<ShareRepository>().text(
                d.asText,
                subject: d.name,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(d.name, style: T.display(28, color: c.ink)),
        const SizedBox(height: 6),
        if (d.when.isNotEmpty) Text(d.when, style: T.body(16, color: c.muted)),
        const SizedBox(height: 16),
        DuaText(d),
        const SizedBox(height: 14),
        const NotReviewed(),
        const SizedBox(height: 8),
        Group(
          children: [
            LinkRow(
              title: 'Report an error',
              onTap: () => context.push('/report?dua=${d.id}'),
            ),
          ],
        ),
      ],
    );
  }
}
