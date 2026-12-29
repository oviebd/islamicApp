import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/duas.dart';
import '../../data/share_repository.dart';
import '../settings/settings_bloc.dart';
import 'dua_text.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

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
          ? OutlineButton(context.l10n.savedRemove, onTap: save)
          : GoldButton(context.l10n.save, onTap: save),
      header: PageHeader(
        title: d.name.tx,
        sub: d.when.tx,
        onBack: () => context.pop(),
        action: RoundButton(
          icon: LaylIcons.share,
          label: context.l10n.share,
          onTap: () => context.read<ShareRepository>().text(
            d.asText,
            subject: d.name.tx,
          ),
        ),
      ),
      children: [
        const SizedBox(height: 18),
        DuaText(d, hero: true),
        const SizedBox(height: 14),
        const ContentNote(),
        const SizedBox(height: 8),
        Group(
          children: [
            LinkRow(
              leading: Niche(
                child: LineIcon(LaylIcons.flag, color: c.gold, size: 22),
              ),
              title: context.l10n.reportError,
              onTap: () => context.push('/report?dua=${d.id}'),
            ),
          ],
        ),
      ],
    );
  }
}
