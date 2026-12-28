import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/star.dart';
import '../../data/arabic_text.dart';
import '../../data/duas.dart';
import '../settings/settings_bloc.dart';

/// The words of a dua: Arabic in the size the person chose, the meaning, and
/// where it is written.
class DuaText extends StatelessWidget {
  const DuaText(this.dua, {super.key, this.named = false, this.hero = false});

  final DailyDua dua;

  /// Shows its name above it, where several stand together.
  final bool named;

  /// Alone on its page, under a large arch.
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final step = context.select<SettingsBloc, int>((b) => b.state.arabicSize);
    final align = hero ? TextAlign.center : TextAlign.start;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (named) ...[
          Row(
            children: [
              const StarMark(value: 1, size: 18, tick: false),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  dua.name,
                  style: T.body(15, color: c.gold, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        Text(
          bismillahApart(dua.arabic),
          textAlign: hero ? TextAlign.center : null,
          textDirection: TextDirection.rtl,
          locale: const Locale('ar'),
          style: T.arabic(27.0 + (step - 2) * 4, color: c.ink, height: 1.9),
        ),
        const SizedBox(height: 10),
        if (hero) ...[
          Center(child: Container(width: 60, height: 1, color: c.goldline)),
          const SizedBox(height: 12),
        ],
        Text(
          dua.meaning,
          textAlign: align,
          style: T.body(17, color: c.ink, height: 1.5),
        ),
        if (dua.note.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            dua.note,
            textAlign: align,
            style: T.body(15, color: c.soft),
          ),
        ],
        const SizedBox(height: 10),
        Text(
          dua.source,
          textAlign: align,
          style: T.body(
            15,
            color: hero ? c.gold : c.ink,
            weight: FontWeight.w600,
          ),
        ),
        for (final g in dua.grades.split('; '))
          if (g.isNotEmpty)
            Text(
              g,
              textAlign: align,
              style: T.body(14, color: c.muted),
            ),
      ],
    );
    if (!hero) return LaylCard(child: words);
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        ArchBox(
          shoulder: 140,
          radius: 24,
          inner: 9,
          hero: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 96, 30, 36),
            child: words,
          ),
        ),
        const Positioned(top: 44, child: StarTip()),
      ],
    );
  }
}

/// Stands on every page of duas and prayers until a scholar has signed it.
class NotReviewed extends StatelessWidget {
  const NotReviewed({super.key});

  @override
  Widget build(BuildContext context) => Text(
    'Waiting for a scholar to review it. Quran meanings are from the '
    'Rowwad Translation Center; the other English is our own.',
    style: T.body(14, color: Layl.of(context).muted),
  );
}
