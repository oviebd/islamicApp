import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../data/settings.dart';

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  static const _steps = [
    'We collect the hadith with its number and its grading.',
    'A scholar of each school checks the ruling and the wording.',
    'Both names and the date appear on the amol.',
  ];
  static const _data = [
    ('Prayer times', 'adhan, MIT'),
    ('Moon and sun', 'Meeus, Astronomical Algorithms'),
    ('Crescent', 'Yallop, Technical Note 69'),
    ('Hijri dates', 'Umm al-Qura calendar'),
    ('Stars', 'd3-celestial, BSD'),
    ('Moon picture', 'NASA’s Scientific Visualization Studio'),
    ('Cities', 'GeoNames, CC BY 4.0'),
    ('Quran text', 'QuranEnc.com'),
    ('Quran meanings', 'Rowwad Translation Center, v1.0.22, QuranEnc.com'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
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
            Text('Reviewer needed', style: T.body(14, color: c.muted)),
          ],
        ),
      ),
    );
    const four = [School.hanafi, School.maliki, School.shafii, School.hanbali];
    return ScreenBody(
      children: [
        PageHeader(
          title: 'Sources and reviewers',
          sub: 'Check our work',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 18),
        Text(
          'Nothing about a school is shown until a named scholar signs it.',
          style: T.body(16, color: c.soft),
        ),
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
        Text(
          'How an amol gets in',
          style: T.display(18, color: c.ink, height: 1.2),
        ),
        const SizedBox(height: 8),
        for (final (i, t) in _steps.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 32,
                  child: Text(
                    '${i + 1}',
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
        Text(
          'Data and licences',
          style: T.display(18, color: c.ink, height: 1.2),
        ),
        const SizedBox(height: 8),
        Group(
          joined: true,
          children: [
            for (final (name, from) in _data) LinkRow(title: name, value: from),
            LinkRow(
              title: 'Open source licences',
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Sunnah',
                useRootNavigator: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        OutlineButton('Report an error', onTap: () => context.push('/report')),
      ],
    );
  }
}
