import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../data/duas.dart';
import '../settings/settings_bloc.dart';

/// The words of a dua: Arabic in the size the person chose, the meaning, and
/// where it is written.
class DuaText extends StatelessWidget {
  const DuaText(this.dua, {super.key, this.named = false});

  final DailyDua dua;

  /// Shows its name above it, where several stand together.
  final bool named;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final step = context.select<SettingsBloc, int>((b) => b.state.arabicSize);
    return LaylCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (named) ...[
            Text(
              dua.name,
              style: T.body(15, color: c.gold, weight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            dua.arabic,
            textDirection: TextDirection.rtl,
            locale: const Locale('ar'),
            style: T.arabic(27.0 + (step - 2) * 4, color: c.ink, height: 1.9),
          ),
          const SizedBox(height: 10),
          Text(dua.meaning, style: T.body(17, color: c.ink, height: 1.5)),
          if (dua.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(dua.note, style: T.body(15, color: c.soft)),
          ],
          const SizedBox(height: 10),
          Text(
            dua.source,
            style: T.body(15, color: c.ink, weight: FontWeight.w600),
          ),
          for (final g in dua.grades.split('; '))
            if (g.isNotEmpty) Text(g, style: T.body(14, color: c.muted)),
        ],
      ),
    );
  }
}

/// Stands on every page of duas and prayers until a scholar has signed it.
class NotReviewed extends StatelessWidget {
  const NotReviewed({super.key});

  @override
  Widget build(BuildContext context) => Text(
    'Waiting for a scholar to review it. The English is our own.',
    style: T.body(14, color: Layl.of(context).muted),
  );
}
