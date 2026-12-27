import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/clock_text.dart';
import '../../data/day_view.dart';
import '../../data/prayer_repository.dart';
import '../../data/prayers.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';

class PrayersScreen extends StatefulWidget {
  const PrayersScreen({super.key});

  @override
  State<PrayersScreen> createState() => _PrayersScreenState();
}

class _PrayersScreenState extends State<PrayersScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final v = context.watch<DayCubit>().state;
    return ScreenBody(
      tab: true,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Prayer', style: T.display(32, color: c.ink)),
                  const SizedBox(height: 4),
                  Text(v.dateLine, style: T.body(15, color: c.muted)),
                  Text('${v.hijri}', style: T.body(15, color: c.muted)),
                ],
              ),
            ),
            const LookButton(),
          ],
        ),
        const SizedBox(height: 18),
        _Now(v),
        for (final g in guidesOfToday(v)) ...[
          const SizedBox(height: 8),
          PickTile(
            key: Key('today-${g.id}'),
            title: g.name,
            sub: guideTime(g.id, v) ?? g.about,
            on: false,
            onTap: () => context.push('/prayer/${g.id}'),
            trailing: const Chevron(),
          ),
        ],
        const SizedBox(height: 18),
        Segments(
          labels: const ['Day', 'Month'],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          layoutBuilder: (now, _) => now ?? const SizedBox(),
          child: _tab == 0
              ? const _Day(key: Key('day'))
              : const _Month(key: Key('month')),
        ),
        const SizedBox(height: 20),
        Group(
          children: [
            LinkRow(
              title: 'Adjust times',
              sub: '${s.city.name}, ${s.method.label}',
              onTap: () => context.push('/adjust'),
            ),
            LinkRow(
              title: 'Tonight',
              sub: 'Witr, tahajjud and the last third',
              onTap: () => context.push('/voluntary'),
            ),
          ],
        ),
        const SectionHead('Other prayers'),
        Group(
          children: [
            LinkRow(
              key: const Key('all-prayers'),
              title: 'All prayers',
              sub: 'Find one by its name',
              onTap: () => context.push('/guides'),
            ),
            for (final g in [
              GuideGroup.night,
              GuideGroup.friday,
              GuideGroup.occasion,
            ])
              LinkRow(
                key: Key('guides-${g.name}'),
                title: g.label,
                sub: _names(g),
                onTap: () => context.push('/guides/${g.name}'),
              ),
          ],
        ),
        const SectionHead('Learn to pray'),
        Group(
          children: [
            LinkRow(
              key: const Key('learn-prayer'),
              title: 'One full prayer',
              sub: 'Two rakahs, step by step',
              onTap: () => context.push('/how/fajr'),
            ),
            LinkRow(
              title: 'Words of the prayer',
              sub: 'All of them on one page',
              onTap: () => context.push('/words'),
            ),
            for (final g in _of(GuideGroup.learn)) _GuideRow(g, v),
          ],
        ),
      ],
    );
  }
}

Iterable<PrayerGuide> _of(GuideGroup group) =>
    prayerGuides.where((g) => g.group == group);

/// "Witr, Tahajjud and 6 more". The second janazah is not named beside the
/// first.
String _names(GuideGroup group) {
  final all = _of(group);
  final names = [
    for (final g in all)
      if (g.id != 'absent') g.name,
  ];
  return all.length < 4
      ? names.join(' and ')
      : '${names.take(2).join(', ')} and ${all.length - 2} more';
}

class _GuideRow extends StatelessWidget {
  _GuideRow(this.guide, this.v) : super(key: Key('guide-${guide.id}'));
  final PrayerGuide guide;
  final DayView v;

  @override
  Widget build(BuildContext context) => LinkRow(
    title: guide.name,
    sub: guideTime(guide.id, v) ?? guide.about,
    onTap: () => context.push('/prayer/${guide.id}'),
  );
}

/// Every prayer in one list, with a search.
class AllGuidesScreen extends StatefulWidget {
  const AllGuidesScreen({super.key});

  @override
  State<AllGuidesScreen> createState() => _AllGuidesScreenState();
}

class _AllGuidesScreenState extends State<AllGuidesScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final asked = _search.text.trim().isNotEmpty;
    final found = searchGuides(_search.text);
    return ScreenBody(
      children: [
        PageHeader(
          title: 'All prayers',
          sub: 'When, and how to pray them',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 18),
        LaylField(
          key: const Key('prayer-search'),
          hint: 'Search, for example funeral',
          label: 'Search prayers',
          icon: LaylIcons.search,
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        if (!asked)
          for (final g in GuideGroup.values) ...[
            SectionHead(g.label),
            Group(children: [for (final x in _of(g)) _GuideRow(x, v)]),
          ]
        else ...[
          const SizedBox(height: 14),
          if (found.isEmpty)
            Text(
              'Nothing found. Try another name, or one English word.',
              style: T.body(16, color: c.soft),
            )
          else
            Group(children: [for (final x in found) _GuideRow(x, v)]),
        ],
      ],
    );
  }
}

/// The prayers of one kind.
class GuidesScreen extends StatelessWidget {
  const GuidesScreen({super.key, required this.group});
  final String group;

  @override
  Widget build(BuildContext context) {
    final v = context.watch<DayCubit>().state;
    final g = GuideGroup.values.asNameMap()[group] ?? GuideGroup.night;
    return ScreenBody(
      children: [
        PageHeader(
          title: g.label,
          sub: 'When, and how to pray them',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 20),
        Group(children: [for (final x in _of(g)) _GuideRow(x, v)]),
      ],
    );
  }
}

/// The prayer whose time it is, and the way into it.
class _Now extends StatelessWidget {
  const _Now(this.v);
  final DayView v;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), p = v.current;
    // Between sunrise and Dhuhr, the way leads to Dhuhr.
    final to = p ?? Prayer.dhuhr;
    final city = context.read<DayCubit>().elsewhere;
    return LaylCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Tag(p == null ? 'Between prayers' : 'Now'),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${hm(v.now)}${city == null ? '' : ' in $city'}',
                  textAlign: TextAlign.right,
                  style: T.body(15, color: c.soft, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            p == null ? 'No prayer time now' : v.nameOf(p),
            key: const Key('now'),
            style: T.display(28, color: c.ink),
          ),
          const SizedBox(height: 4),
          Text(switch ((p, p == null ? null : v.endOf(p))) {
            (null, _) =>
              '${v.nameOf(to)} at ${hm(v.today.dhuhr)}, in '
                  '${countdown(v.left)}',
            (_, null) =>
              'Since ${hm(v.today.of(to))}. Fajr in ${countdown(v.left)}',
            (_, final end?) =>
              '${hm(v.today.of(to))} to ${hm(end)}, '
                  '${countdown(v.left)} left',
          }, style: T.body(16, color: c.soft)),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ChoiceChipButton(
              'How to pray ${v.nameOf(to)}',
              on: true,
              onTap: () => context.push('/prayer/${guideIdOf(to, v)}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final d = v.today;
    final rows = <(String, DateTime, Prayer?)>[
      ('Fajr', d.fajr, Prayer.fajr),
      ('Sunrise', d.sunrise, null),
      ('Dhuhr', d.dhuhr, Prayer.dhuhr),
      ('Asr', d.asr, Prayer.asr),
      ('Maghrib', d.maghrib, Prayer.maghrib),
      ('Isha', d.isha, Prayer.isha),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        if (d.borrowed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'The sun does not rise and set here today. These times follow the '
              'closest latitude where it does. Your mosque may use another rule.',
              style: T.body(15, color: c.soft),
            ),
          ),
        Group(
          footer: TextSpan(
            text:
                'No voluntary prayer while the sun rises (${hm(d.sunrise)}), '
                'at its highest point before Dhuhr, and while it sets, just '
                'before ${hm(d.maghrib)}. Muslim 831',
          ),
          children: [
            for (final (name, at, p) in rows)
              _Row(
                name: p == null ? name : v.nameOf(p),
                at: at,
                guide: p == null ? null : guideIdOf(p, v),
                prayer: p,
                current: p != null && p == v.current,
                settings: s,
              ),
          ],
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.name,
    required this.at,
    required this.prayer,
    required this.guide,
    required this.current,
    required this.settings,
  });

  final String name;
  final DateTime at;
  final Prayer? prayer;

  /// The page that explains this prayer.
  final String? guide;
  final bool current;
  final Settings settings;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), p = prayer;
    final add = p == null ? 0 : settings.adjustOf(p);
    final on = p != null && settings.reminders.contains(p.name);
    final ink = p == null ? c.muted : c.ink;
    return ColoredBox(
      color: current ? c.cardOn : c.card,
      child: Row(
        children: [
          Expanded(
            child: PressRow(
              onTap: guide == null
                  ? null
                  : () => context.push('/prayer/$guide'),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.only(left: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: name,
                          children: [
                            if (add != 0)
                              TextSpan(
                                text:
                                    '  ${add > 0 ? '+' : '−'}${add.abs()} min',
                                style: T.body(13, color: c.gold),
                              ),
                          ],
                        ),
                        style: T.body(
                          17,
                          color: ink,
                          weight: current ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(
                      hm(at),
                      style: T.number(
                        17,
                        color: current ? c.gold : ink,
                        weight: current ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          if (p == null)
            const SizedBox(width: 44)
          else
            RoundButton(
              key: Key('bell-${p.name}'),
              icon: on ? LaylIcons.bell : LaylIcons.bellOff,
              label: '$name reminder, ${on ? 'on' : 'off'}',
              plain: true,
              opacity: on ? 1 : .45,
              onTap: () =>
                  context.read<SettingsBloc>().add(ReminderToggled(p.name)),
            ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final repo = context.read<PrayerRepository>();
    final s = context.watch<SettingsBloc>().state;
    final v = context.watch<DayCubit>().state;
    final t = v.today.date;
    final count = DateTime(t.year, t.month + 1, 0).day;
    Widget row(List<String> cells, TextStyle style, {Color? second}) => Row(
      children: [
        SizedBox(width: 34, child: Text(cells.first, style: style)),
        for (final (i, x) in cells.skip(1).indexed)
          Expanded(
            child: Text(
              x,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.visible,
              softWrap: false,
              style: i == 1 && second != null
                  ? style.copyWith(color: second)
                  : style,
            ),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: LaylCard(
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
              child: row([
                monthNames[t.month - 1].substring(0, 3),
                'Fajr',
                'Rise',
                'Dhuhr', //
                'Asr', 'Maghrib', 'Isha',
              ], T.body(12, color: c.muted)),
            ),
            for (var d = 1; d <= count; d++)
              Builder(
                builder: (_) {
                  final p = repo.day(s, t.year, t.month, d);
                  final now = d == t.day;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: now ? c.cardOn : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: row(
                      [
                        '$d',
                        for (final t in [
                          p.fajr,
                          p.sunrise,
                          p.dhuhr,
                          p.asr,
                          p.maghrib,
                          p.isha, //
                        ])
                          clockShort(t.hour, t.minute),
                      ],
                      T.number(
                        13,
                        color: c.ink,
                        weight: now ? FontWeight.w600 : FontWeight.w400,
                      ),
                      second: c.muted,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
