import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../data/duas.dart';
import '../../data/prayers.dart';
import '../../data/zikr.dart';
import '../clock/day_cubit.dart';
import '../dua/dua_text.dart';
import 'pose_view.dart';

/// One kind of prayer: its time, its rakahs, what to know and what to say.
class PrayerPage extends StatelessWidget {
  const PrayerPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final g = findGuide(id) ?? prayerGuides.first;
    final time = guideTime(g.id, v);
    return ScreenBody(
      bottom: g.form == null
          ? null
          : GoldButton(
              'Show me step by step',
              onTap: () => context.push('/how/${g.id}'),
            ),
      children: [
        PageHeader(
          title: g.name,
          sub: g.group.label,
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 18),
        Text(g.about, style: T.body(17, color: c.ink, height: 1.5)),
        const SizedBox(height: 14),
        const LearnFromTeacher(),
        const SizedBox(height: 10),
        if (g.unlike.isNotEmpty) ...[
          LaylCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'What is different',
                  style: T.body(15, color: c.gold, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(g.unlike, style: T.body(16, color: c.ink)),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        LaylCard(
          color: c.cardOn,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (time != null) ...[
                Text(
                  time,
                  style: T.number(20, color: c.ink, weight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
              ],
              _Sourced(g.when),
            ],
          ),
        ),
        if (g.rakahs.isNotEmpty) ...[
          SectionHead(switch (g.id) {
            'janazah' || 'absent' => 'Takbirs',
            'sajdah' || 'forgetting' => 'How many',
            _ => 'Rakahs',
          }),
          _RakahRow(g.rakahs),
        ],
        if (g.lines.isNotEmpty) ...[
          const SectionHead('What to know'),
          Group(
            children: [
              for (final l in g.lines)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: _Sourced(l),
                ),
            ],
          ),
        ],
        if (g.words.isNotEmpty) ...[
          const SectionHead('What to say'),
          for (final (i, w) in g.words.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            DuaText(findDua(w)!, named: true),
          ],
        ],
        if (g.differ.isNotEmpty) ...[
          const SizedBox(height: 20),
          SchoolsDiffer(g.differ),
        ],
        const SizedBox(height: 14),
        const NotReviewed(),
        const SizedBox(height: 20),
        Group(
          children: [
            if (g.group == GuideGroup.five)
              LinkRow(
                title: 'Adhkar after prayer',
                sub: '${zikrSet('after').duas.length} steps, with a counter',
                onTap: () => context.push('/count/${v.slotOf('after')}'),
              ),
            if (g.form case final f? when f.count > 0)
              LinkRow(
                title: 'Words of the prayer',
                sub: 'All of them on one page, to learn',
                onTap: () => context.push('/words'),
              ),
            if (g.form != null)
              LinkRow(
                title: 'Your way of praying',
                sub: 'Hands, sitting and finger in the pictures',
                onTap: () => context.push('/way'),
              ),
            LinkRow(
              title: 'Report an error',
              onTap: () => context.push('/report?prayer=${g.id}'),
            ),
          ],
        ),
      ],
    );
  }
}

/// The app never says which school holds what before a scholar has signed it.
class SchoolsDiffer extends StatelessWidget {
  const SchoolsDiffer(this.on, {super.key});
  final String on;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return LaylCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'The schools differ here',
            style: T.body(15, color: c.gold, weight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            'On $on. Waiting for a reviewer.',
            style: T.body(15, color: c.soft),
          ),
        ],
      ),
    );
  }
}

class _Sourced extends StatelessWidget {
  const _Sourced(this.line);
  final Line line;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(line.text, style: T.body(16, color: c.ink)),
        Text(line.source, style: T.body(14, color: c.muted)),
      ],
    );
  }
}

class _RakahRow extends StatelessWidget {
  const _RakahRow(this.rakahs);
  final List<Rakahs> rakahs;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, r) in rakahs.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 72),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: r.fard ? c.cardOn : c.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: r.fard ? c.fill : c.line),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(r.count, style: T.display(23, color: c.ink)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r.name,
                      textAlign: TextAlign.center,
                      style: T.body(12, color: c.muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Every text of the prayer in the order it is said, to read and learn.
class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ids = {for (final s in PrayerForm.four.steps) ...s.words};
    return ScreenBody(
      children: [
        PageHeader(
          title: 'Words of the prayer',
          sub: 'In the order they are said',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 18),
        for (final id in ids) ...[
          DuaText(findDua(id)!, named: true),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        const NotReviewed(),
      ],
    );
  }
}
