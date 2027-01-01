import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/day_view.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../review/review_cubit.dart';
import '../settings/language_picker.dart';
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';
import 'past_days.dart';
import 'week_cubit.dart';
import '../../l10n/l10n.dart';

/// One kind sentence about the week. It never speaks of a broken streak, and
/// days before an amol was first done are not held against anyone.
String weekLine(WeekState w, Settings s, DateTime today) {
  final from = w.thisWeek, now = from + today.weekday - 1;
  if (DayFacts.of(w.day(now), s).resting) {
    return tr.weekPaused;
  }
  (String, int, int)? best;
  for (final id in s.mine) {
    var kept = 0, all = 0;
    var begun = [for (var i = 0; i < from; i++) i].any((i) => w.has(id, i));
    for (var i = from; i <= now; i++) {
      final done = w.has(id, i), facts = DayFacts.of(w.day(i), s);
      begun = begun || done;
      // Today counts once it is done, and never against anyone.
      if (!begun || facts.resting || !facts.has(id) || (i == now && !done)) {
        continue;
      }
      all++;
      if (done) kept++;
    }
    if (all == 0) continue;
    if (best == null ||
        kept > best.$2 ||
        (kept == best.$2 && kept / all > best.$2 / best.$3)) {
      best = (id, kept, all);
    }
  }
  if (best == null || best.$2 == 0) {
    return tr.weekNew;
  }
  final amol = s.amol(best.$1);
  return (best.$3 == 1 ? tr.weekBestOne : tr.weekBest)(
    tr.localeName == 'bn' ? amol.title : amol.short,
    digits(best.$2),
    digits(best.$3),
  );
}

class YouScreen extends StatelessWidget {
  const YouScreen({super.key});

  @override
  Widget build(BuildContext context) => const PastDays(child: _You());
}

class _You extends StatefulWidget {
  const _You();

  @override
  State<_You> createState() => _YouState();
}

class _YouState extends State<_You> {
  /// Opening You is a quiet moment, so the rating box may come up here.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReviewCubit>().offer(
        resting: context.read<DayCubit>().state.facts.resting,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final review = context.read<ReviewCubit>();
    final w = PastDays.of(context), from = w.thisWeek;
    final now = v.today.date.weekday - 1;
    final a = w.day(from), b = w.day(from + 6);
    String month(DateTime d) => monthNames[d.month - 1];
    final range = a.month == b.month
        ? l.fromTo(digits(a.day), '${digits(b.day)} ${month(b)}')
        : l.fromTo(
            '${digits(a.day)} ${month(a)}',
            '${digits(b.day)} ${month(b)}',
          );
    return ScreenBody(
      tab: true,
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.thisWeek, style: T.display(32, color: c.ink)),
                const SizedBox(height: 4),
                Text(range, style: T.body(15, color: c.muted)),
              ],
            ),
          ),
          const LookButton(onTab: true),
        ],
      ),
      children: [
        const SizedBox(height: 18),
        LaylCard(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
          child: Stack(
            children: [
              // Today's column stands in its own arch.
              if (s.mine.isNotEmpty)
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(width: 96),
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: i != now
                              ? const SizedBox()
                              : ArchBox(
                                  shoulder: 24,
                                  radius: 10,
                                  inner: 0,
                                  lift: false,
                                  colors: [c.cardOn, c.cardOn],
                                ),
                        ),
                    ],
                  ),
                ),
              Column(
                children: [
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const SizedBox(width: 96),
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Text(
                            weekdays[i].characters.first,
                            textAlign: TextAlign.center,
                            style: T.body(
                              12,
                              color: i == now ? c.gold : c.muted,
                              weight: i == now
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                    ],
                  ),
                  for (final id in s.mine)
                    Row(
                      children: [
                        SizedBox(
                          width: 96,
                          child: Text(
                            l.localeName == 'bn'
                                ? s.amol(id).title
                                : s.amol(id).short,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: T.body(
                              14,
                              color: c.ink,
                              weight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                        ),
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: DayStar(
                              key: Key('week-$id-$i'),
                              week: w,
                              id: id,
                              day: from + i,
                              label: '${s.amol(id).title}, ${weekdays[i]}',
                            ),
                          ),
                      ],
                    ),
                  if (s.mine.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        l.chooseSmall,
                        style: T.body(16, color: c.soft),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          weekLine(w, s, v.today.date),
          textAlign: TextAlign.center,
          style: T.body(17, color: c.ink, height: 1.5),
        ),
        const SizedBox(height: 14),
        Text(
          l.language,
          style: T.body(16, color: c.ink, weight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        const LanguagePicker(),
        const SizedBox(height: 14),
        Group(
          children: [
            for (final (title, sub, path, icon) in [
              (
                l.myAmols,
                l.chosenCount(digits(s.mine.length)),
                '/my-amols',
                LaylIcons.star8,
              ),
              (l.reminders, l.everyReminder, '/centre', LaylIcons.bell),
              (
                l.pause,
                v.facts.resting ? l.pausedNow : l.pauseRowSub,
                '/pause',
                LaylIcons.pause,
              ),
              (l.settingsTitle, l.settingsRowSub, '/settings', LaylIcons.tune),
              (l.sourcesReviewers, l.whoChecked, '/sources', LaylIcons.book),
            ])
              LinkRow(
                leading: IconNiche(icon),
                title: title,
                sub: sub,
                onTap: () => context.push(path),
              ),
            if (review.canOpenStore)
              LinkRow(
                leading: const IconNiche(LaylIcons.heart),
                title: l.rateApp,
                sub: l.rateAppSub,
                onTap: review.openStore,
              ),
          ],
        ),
      ],
    );
  }
}
