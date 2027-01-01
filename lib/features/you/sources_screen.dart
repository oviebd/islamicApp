import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/ask_alem.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../l10n/l10n.dart';

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    // The names of the works and their authors stay as they are.
    final data = [
      (l.prayerTimes, 'adhan, MIT'),
      (l.dataMoonSun, 'Meeus, Astronomical Algorithms'),
      (l.dataCrescent, 'Yallop, Technical Note 69'),
      (l.dataHijri, 'Umm al-Qura calendar'),
      (l.dataStars, 'd3-celestial, BSD'),
      (l.dataMoonPicture, 'NASA’s Scientific Visualization Studio'),
      (l.dataCities, 'GeoNames, CC BY 4.0'),
      (l.dataQuranText, 'DigitalKhatt, MIT'),
      (l.dataArabicFont, 'DigitalKhatt IndoPak, Amiri, OFL'),
      (l.dataQuranMeaning, l.quranMeaningSource),
    ];
    return ScreenBody(
      header: PageHeader(
        title: l.sourcesReviewers,
        sub: l.checkWork,
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 18),
        const AskAlem(),
        const SizedBox(height: 16),
        Text(l.dataLicences, style: T.display(18, color: c.ink, height: 1.2)),
        const SizedBox(height: 8),
        Group(
          joined: true,
          children: [
            for (final (name, from) in data) LinkRow(title: name, value: from),
            LinkRow(
              title: l.openLicences,
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Sunnah Amol : Prayer Time',
                useRootNavigator: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        OutlineButton(l.reportError, onTap: () => context.push('/report')),
      ],
    );
  }
}
