import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../data/settings.dart';
import '../../l10n/l10n.dart';

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    final steps = [l.step1, l.step2, l.step3];
    // The names of the works and their authors stay as they are.
    final data = [
      (l.prayerTimes, 'adhan, MIT'),
      (l.dataMoonSun, 'Meeus, Astronomical Algorithms'),
      (l.dataCrescent, 'Yallop, Technical Note 69'),
      (l.dataHijri, 'Umm al-Qura calendar'),
      (l.dataStars, 'd3-celestial, BSD'),
      (l.dataMoonPicture, 'NASA’s Scientific Visualization Studio'),
      (l.dataCities, 'GeoNames, CC BY 4.0'),
      (l.dataQuranText, 'QuranEnc.com'),
      (l.dataQuranMeaning, l.quranMeaningSource),
    ];
    Widget seat(School s) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.edge),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.label,
              style: T.body(16, color: c.ink, weight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(l.reviewerNeeded, style: T.body(14, color: c.muted)),
          ],
        ),
      ),
    );
    const four = [School.hanafi, School.maliki, School.shafii, School.hanbali];
    return ScreenBody(
      header: PageHeader(
        title: l.sourcesReviewers,
        sub: l.checkWork,
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 18),
        Text(l.nothingSchool, style: T.body(16, color: c.soft)),
        const SizedBox(height: 14),
        for (final n in [0, 2]) ...[
          Row(
            children: [
              seat(four[n]),
              const SizedBox(width: 8),
              seat(four[n + 1]),
            ],
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 14),
        Text(l.howAmolIn, style: T.display(18, color: c.ink, height: 1.2)),
        const SizedBox(height: 8),
        for (final (i, t) in steps.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 32,
                  child: Text(
                    digits(i + 1),
                    style: T.display(22, color: c.gold, height: 1.1),
                  ),
                ),
                Expanded(
                  child: Text(t, style: T.body(16, color: c.soft)),
                ),
              ],
            ),
          ),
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
                applicationName: 'SunnahAmal: Prayer Times',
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
