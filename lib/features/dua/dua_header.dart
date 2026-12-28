import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../settings/look_button.dart';
import '../../l10n/l10n.dart';

/// The top of the Dua tab. Duas are read and zikr is counted, side by side.
class DuaHeader extends StatelessWidget {
  const DuaHeader({super.key, required this.zikr});
  final bool zikr;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.duaAndDhikr,
                style: T.display(32, color: c.ink),
              ),
            ),
            const LookButton(onTab: true),
          ],
        ),
        const SizedBox(height: 14),
        Segments(
          labels: [context.l10n.duas, context.l10n.dhikr],
          index: zikr ? 1 : 0,
          onChanged: (i) => context.go(i == 0 ? '/dua' : '/zikr'),
        ),
      ],
    );
  }
}
