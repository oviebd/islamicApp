import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../data/pronounce.dart';
import '../../data/quran.dart';
import '../../l10n/content.dart';
import '../../l10n/l10n.dart';
import '../settings/settings_bloc.dart';

/// The size of the Arabic for the step chosen in Settings.
double arabicPoints(int step) => 34.0 + (step - 2) * 4;

double _chosen(BuildContext context) =>
    arabicPoints(context.select<SettingsBloc, int>((b) => b.state.arabicSize));

/// Arabic to read: centred, in the chosen size, never made smaller to fit. The
/// Quran has its ayah numbers and, before a sura, the Bismillah.
class ArabicWords extends StatelessWidget {
  const ArabicWords(this.arabic, {super.key, this.ayat = const []});

  final String arabic;
  final List<Sura> ayat;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);

    Widget line(
      (String, int?) first,
      List<(String, int?)> rest, {
      bool small = false,
    }) => ArabicLine(
      [first, ...rest],
      small: small,
      color: small ? c.soft : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, p) in passages(arabic, ayat).indexed) ...[
          if (i > 0)
            Center(
              child: Container(
                width: 60,
                height: 1,
                margin: const EdgeInsets.symmetric(vertical: 18),
                color: c.goldline,
              ),
            ),
          if (p.sura case final s? when s.name.isNotEmpty)
            Text(
              '${s.name.tx} · ${digits(s.number)}',
              textAlign: TextAlign.center,
              style: T.body(15, color: c.gold, weight: FontWeight.w600),
            ),
          if (p.opening case final o?) line(o, const [], small: true),
          line(p.ayat.first, p.ayat.sublist(1)),
        ],
      ],
    );
  }
}

/// Ayat, or any words, on lines of their own, in the chosen size. Each ayah
/// number stays on the line of the last word of its ayah.
class ArabicLine extends StatelessWidget {
  const ArabicLine(
    this.ayat, {
    super.key,
    this.small = false,
    this.color,
    this.align = TextAlign.center,
  });

  /// The words and the number of each ayah.
  final List<(String, int?)> ayat;

  /// For the Bismillah before a sura.
  final bool small;
  final Color? color;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final size = _chosen(context);
    final s = small ? size * .66 : size;
    return Text.rich(
      TextSpan(
        children: [
          for (final (j, a) in ayat.indexed) ...[
            if (j > 0) const TextSpan(text: ' '),
            TextSpan(text: a.$1),
            if (a.$2 case final n?) ...[
              const TextSpan(text: '\u00a0'),
              TextSpan(
                text: ayahMark(n),
                style: TextStyle(
                  fontSize: size * .72,
                  color: c.gold,
                  wordSpacing: 0,
                ),
              ),
            ],
          ],
        ],
      ),
      textAlign: align,
      textDirection: TextDirection.rtl,
      locale: const Locale('ar'),
      style: T
          .arabic(s, color: color ?? c.ink, height: 2)
          .copyWith(wordSpacing: s * .14),
    );
  }
}

/// How the Arabic sounds, in the letters of the app's language. In Bangla a
/// short note on its limits stands under it.
class SaidWords extends StatelessWidget {
  const SaidWords(
    this.arabic, {
    super.key,
    this.ayat = const [],
    this.noted = true,
  });

  final String arabic;
  final List<Sura> ayat;

  /// False where the page puts [SoundsNote] elsewhere.
  final bool noted;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final bangla = context.l10n.localeName == 'bn';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          soundOf(arabic, ayat, bangla: bangla),
          textAlign: TextAlign.center,
          style: T.body(16, color: c.ink, weight: FontWeight.w600, height: 1.6),
        ),
        if (noted) ...[const SizedBox(height: 4), const SoundsNote()],
      ],
    );
  }
}

/// The limits of the Bangla letters, said where they are shown.
class SoundsNote extends StatelessWidget {
  const SoundsNote({super.key, this.align = TextAlign.center});

  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    if (context.l10n.localeName != 'bn') return const SizedBox.shrink();
    return Text(
      context.l10n.soundsNote,
      textAlign: align,
      style: T.body(13, color: Layl.of(context).muted),
    );
  }
}

/// The first lines of a text in a list, a little smaller than to read.
class ArabicPreview extends StatelessWidget {
  const ArabicPreview(this.arabic, {super.key});

  final String arabic;

  @override
  Widget build(BuildContext context) => Text(
    arabic,
    textAlign: TextAlign.center,
    textDirection: TextDirection.rtl,
    locale: const Locale('ar'),
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: T.arabic(
      _chosen(context) * .7,
      color: Layl.of(context).ink,
      height: 1.9,
    ),
  );
}
