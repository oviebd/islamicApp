import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/star.dart';
import '../../data/duas.dart';
import 'arabic_words.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// The words of a dua: Arabic in the size the person chose, the meaning, and
/// where it is written.
class DuaText extends StatelessWidget {
  const DuaText(
    this.dua, {
    super.key,
    this.named = false,
    this.hero = false,
    this.times = 1,
  });

  final DailyDua dua;

  /// Shows its name above it, where several stand together.
  final bool named;

  /// Alone on its page, under a large arch.
  final bool hero;

  /// How often to say it, shown beside the name when it is more than once.
  final int times;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    const align = TextAlign.center;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (named) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const StarMark(value: 1, size: 18, tick: false),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  times > 1
                      ? '${dua.name.tx} · ${context.l10n.timesN(digits(times))}'
                      : dua.name.tx,
                  style: T.body(15, color: c.gold, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        ArabicWords(dua.arabic, ayat: dua.ayat),
        const SizedBox(height: 10),
        SaidWords(dua.arabic, ayat: dua.ayat),
        const SizedBox(height: 10),
        if (hero) ...[
          Center(child: Container(width: 60, height: 1, color: c.goldline)),
          const SizedBox(height: 12),
        ],
        Text(
          dua.meaning.tx,
          textAlign: align,
          style: T.body(17, color: c.ink, height: 1.5),
        ),
        if (dua.note.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            dua.note.tx,
            textAlign: align,
            style: T.body(15, color: c.soft),
          ),
        ],
        const SizedBox(height: 10),
        Text(
          dua.source.cite,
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
              g.cite,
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

/// Stands under every page of duas and prayers.
class ContentNote extends StatelessWidget {
  const ContentNote({super.key, this.sounds = true});

  /// Whether the page has Arabic, so also the letters under it.
  final bool sounds;

  @override
  Widget build(BuildContext context) => Text(
    [
      context.l10n.translationFrom,
      if (sounds) context.l10n.soundsHelp,
    ].join('\n'),
    style: T.body(14, color: Layl.of(context).muted),
  );
}
