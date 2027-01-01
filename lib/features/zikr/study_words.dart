import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../data/ayah_meanings.dart';
import '../../data/pronounce.dart';
import '../../data/quran.dart';
import '../../data/zikr.dart';
import '../../l10n/content.dart';
import '../../l10n/l10n.dart';
import '../dua/arabic_words.dart';

/// The words of a dhikr to learn as they are said: the Arabic from the right,
/// and from the left how it sounds and what it means. Words of the Quran go
/// ayah by ayah. A dua of a hadith stays whole.
class StudyWords extends StatelessWidget {
  const StudyWords(this.dua, {super.key});

  final Dua dua;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final bangla = context.l10n.localeName == 'bn';
    final quran = dua.ayat.isNotEmpty;

    Widget part(
      (String, int?) words, {
      String? meaning,
      bool opening = false,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArabicLine(
          [words],
          small: opening,
          color: opening ? c.soft : null,
          align: TextAlign.right,
        ),
        const SizedBox(height: 6),
        Text(
          pronounce(words.$1, bangla: bangla),
          style: T.body(16, color: c.ink, weight: FontWeight.w600, height: 1.6),
        ),
        if (meaning != null) ...[
          const SizedBox(height: 4),
          Text(meaning.tx, style: T.body(16, color: c.soft, height: 1.5)),
        ],
      ],
    );

    final parts = <Widget>[
      if (!quran)
        part((dua.arabic, null), meaning: dua.meaning)
      else
        for (final p in passages(dua.arabic, dua.ayat)) ...[
          // The name of a sura stands with its Bismillah, with no line between.
          if (p.opening case final o?)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (p.sura case final s? when s.name.isNotEmpty) ...[
                  Text(
                    '${s.name.tx} · ${digits(s.number)}',
                    style: T.body(15, color: c.gold, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                ],
                part(o, opening: true),
              ],
            ),
          for (final a in p.ayat)
            part(a, meaning: ayahMeanings['${p.sura!.number}:${a.$2}']),
        ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Where several suras stand together, what to do comes first.
        if (dua.ayat.length > 1) ...[
          Text(dua.meaning.tx, style: T.body(15, color: c.soft)),
          const SizedBox(height: 12),
        ],
        for (final (i, w) in parts.indexed) ...[
          if (i > 0)
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 14),
              color: c.goldline.withValues(alpha: .35),
            ),
          w,
        ],
        const SizedBox(height: 16),
        Text(dua.source.cite, style: T.body(14, color: c.muted)),
        if (quran)
          Text(
            context.l10n.quranMeaningSource,
            style: T.body(13, color: c.muted),
          ),
        const SizedBox(height: 4),
        const SoundsNote(align: TextAlign.left),
      ],
    );
  }
}
