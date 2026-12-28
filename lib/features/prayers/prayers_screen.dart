import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/clock_text.dart';
import '../../data/day_view.dart';
import '../../data/prayer_repository.dart';
import '../../data/prayers.dart';
import '../../data/settings.dart';
import '../../data/waits.dart';
import '../clock/day_cubit.dart';
import '../fasting/fast_times.dart';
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
        if (v.waitLine case final line?) ...[
          const SizedBox(height: 10),
          WaitCard(line),
        ],
        // A pause hides fasting, unless it is a Ramadan day still fasted.
        if (!v.fastFacts.resting || v.fastFacts.isFastDay) ...[
          const SizedBox(height: 12),
          FastTimes.now(v, key: const Key('fast-times')),
        ],
        for (final g in guidesOfToday(v)) ...[
          const SizedBox(height: 8),
          PickTile(
            key: Key('today-${g.id}'),
            title: g.name,
            sub: guideTime(g.id, v) ?? g.about,
            on: false,
            leading: Niche(
              child: LineIcon(guideIcon(g), color: c.gold, size: 22),
            ),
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
              leading: _icon(c, LaylIcons.tune),
              title: 'Adjust times',
              sub: '${s.city.name}, ${s.method.label}',
              onTap: () => context.push('/adjust'),
            ),
            LinkRow(
              leading: _icon(c, LaylIcons.moon),
              title: 'Tonight',
              sub: 'Witr, tahajjud and the last third',
              onTap: () => context.push('/voluntary'),
            ),
          ],
        ),
        const SectionHead('Voluntary prayers today'),
        _Voluntary(v),
        const SectionHead('Other prayers'),
        for (final (i, row) in [
          [GuideGroup.night, GuideGroup.friday],
          [GuideGroup.occasion, GuideGroup.learn],
        ].indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _GroupArch(row[0])),
                const SizedBox(width: 10),
                Expanded(child: _GroupArch(row[1])),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Group(
          children: [
            LinkRow(
              key: const Key('all-prayers'),
              leading: _icon(c, LaylIcons.search),
              title: 'All prayers',
              sub: 'Find one by its name',
              onTap: () => context.push('/guides'),
            ),
          ],
        ),
        const SectionHead('Learn to pray'),
        Group(
          children: [
            LinkRow(
              key: const Key('learn-prayer'),
              leading: _icon(c, LaylIcons.figure),
              title: 'One full prayer',
              sub: 'Two rakahs, step by step',
              onTap: () => context.push('/how/fajr'),
            ),
            LinkRow(
              leading: _icon(c, LaylIcons.book),
              title: 'Words of the prayer',
              sub: 'All of them on one page',
              onTap: () => context.push('/words'),
            ),
          ],
        ),
      ],
    );
  }
}

Widget _icon(Layl c, String icon) =>
    Niche(child: LineIcon(icon, color: c.gold, size: 22));

/// Said while voluntary prayer waits.
class WaitCard extends StatelessWidget {
  const WaitCard(this.line, {super.key});
  final String line;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return LaylCard(
      key: const Key('wait'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          LineIcon(LaylIcons.hourglass, size: 22, color: c.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(line, style: T.body(15, color: c.soft)),
          ),
        ],
      ),
    );
  }
}

/// A waiting moment, between the prayers of the list.
class _WaitRow extends StatelessWidget {
  const _WaitRow(this.wait);
  final Wait wait;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: LineIcon(LaylIcons.hourglass, size: 20, color: c.muted),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${wait.kind.label}, no voluntary prayer',
                    style: T.body(14, color: c.muted),
                  ),
                  Text(
                    'About ${hm(wait.from)} to ${hm(wait.to)}',
                    style: T.number(14, color: c.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The voluntary prayers of this day, in order of time.
class _Voluntary extends StatelessWidget {
  const _Voluntary(this.v);
  final DayView v;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final d = v.today, fajr = v.tomorrow.fajr;
    bool between(DateTime a, DateTime b) =>
        !v.now.isBefore(a) && v.now.isBefore(b);
    final rows = [
      (
        'ishraq',
        'After sunrise (ishraq)',
        'About ${hm(d.sunrise.add(afterSunrise))}',
        false,
      ),
      ('duha', 'Duha (chasht)', guideTime('duha', v)!, v.isDuha),
      ('rawatib', '12 rakahs of sunnah', 'Around the five prayers', false),
      ('witr', 'Witr', guideTime('witr', v)!, between(d.isha, fajr)),
      (
        'tahajjud',
        'Tahajjud',
        guideTime('tahajjud', v)!,
        between(v.lastThird, fajr),
      ),
    ];
    return Group(
      children: [
        for (final (id, name, time, open) in rows)
          ColoredBox(
            key: Key('nafl-$id'),
            color: open ? c.cardOn : c.cardOn.withValues(alpha: 0),
            child: Row(
              children: [
                Expanded(
                  child: PressRow(
                    onTap: () => context.push(
                      id == 'rawatib'
                          ? '/voluntary?open=rawatib'
                          : '/prayer/$id',
                    ),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 66),
                      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            name,
                            style: T.body(
                              17,
                              color: c.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            open ? 'Open now, $time' : time,
                            style: T.body(14, color: open ? c.gold : c.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                RoundButton(
                  key: Key('nafl-bell-$id'),
                  icon: s.reminders.contains(id)
                      ? LaylIcons.bell
                      : LaylIcons.bellOff,
                  label:
                      '$name reminder, '
                      '${s.reminders.contains(id) ? 'on' : 'off'}',
                  plain: true,
                  opacity: s.reminders.contains(id) ? 1 : .45,
                  onTap: () =>
                      context.read<SettingsBloc>().add(ReminderToggled(id)),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
      ],
    );
  }
}

/// The picture of a prayer of the day.
String prayerIcon(Prayer? p) => switch (p) {
  Prayer.fajr => LaylIcons.today,
  null => LaylIcons.sunup,
  Prayer.dhuhr => LaylIcons.sun,
  Prayer.asr => LaylIcons.shadow,
  Prayer.maghrib => LaylIcons.sundown,
  Prayer.isha => LaylIcons.moon,
};

String guideIcon(PrayerGuide g) => switch (g.id) {
  'witr' => LaylIcons.moon,
  'tahajjud' => LaylIcons.bed,
  'tarawih' => LaylIcons.today,
  'duha' || 'eid' => LaylIcons.sun,
  'ishraq' => LaylIcons.sunup,
  'mosque' || 'jumuah' => LaylIcons.prayer,
  'after-wudu' => LaylIcons.drop,
  'between' => LaylIcons.clock,
  'janazah' || 'absent' => LaylIcons.people,
  'istikhara' || 'repentance' => LaylIcons.heart,
  'rain' => LaylIcons.rain,
  'travel' => LaylIcons.travel,
  _ => switch (g.group) {
    GuideGroup.learn => LaylIcons.book,
    GuideGroup.five => LaylIcons.prayer,
    _ => LaylIcons.star8,
  },
};

/// One kind of prayer, as a way into its list.
class _GroupArch extends StatelessWidget {
  const _GroupArch(this.group);
  final GuideGroup group;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      key: Key('guides-${group.name}'),
      onTap: () => context.push('/guides/${group.name}'),
      child: ArchBox(
        shoulder: 66,
        radius: 16,
        inner: 6,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 158),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 44, 14, 14),
            child: Column(
              children: [
                LineIcon(
                  switch (group) {
                    GuideGroup.night => LaylIcons.moon,
                    GuideGroup.friday => LaylIcons.prayer,
                    GuideGroup.occasion => LaylIcons.heart,
                    _ => LaylIcons.book,
                  },
                  size: 28,
                  color: c.gold,
                ),
                const SizedBox(height: 7),
                Text(
                  group.label,
                  textAlign: TextAlign.center,
                  style: T.body(16, color: c.ink, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  _names(group),
                  textAlign: TextAlign.center,
                  style: T.body(13, color: c.muted),
                ),
              ],
            ),
          ),
        ),
      ),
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
    leading: _icon(Layl.of(context), guideIcon(guide)),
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
        if (!asked) ...[
          SectionHead(GuideGroup.five.label),
          Row(
            children: [
              for (final (i, g) in _of(GuideGroup.five).indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: _FiveArch(g, v)),
              ],
            ],
          ),
          for (final g in GuideGroup.values)
            if (g != GuideGroup.five) ...[
              SectionHead(g.label),
              Group(children: [for (final x in _of(g)) _GuideRow(x, v)]),
            ],
        ] else ...[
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

class _FiveArch extends StatelessWidget {
  _FiveArch(this.guide, this.v) : super(key: Key('guide-${guide.id}'));
  final PrayerGuide guide;
  final DayView v;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), p = Prayer.values.asNameMap()[guide.id];
    final on = p != null && p == v.current;
    return Press(
      onTap: () => context.push('/prayer/${guide.id}'),
      child: AspectRatio(
        aspectRatio: 65 / 104,
        child: ArchBox(
          shoulder: 38,
          radius: 10,
          on: on,
          inner: 3,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 34, 4, 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  LineIcon(prayerIcon(p), size: 22, color: c.gold),
                  const SizedBox(height: 6),
                  Text(
                    guide.name,
                    style: T.body(13, color: c.ink, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
    final at = '${hm(v.now)}${city == null ? '' : ' in $city'}';
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        ArchBox(
          shoulder: 120,
          radius: 24,
          inner: 8,
          hero: true,
          child: CustomPaint(
            painter: KhatamPainter(c.lattice, radius: 82),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 84, 20, 26),
                child: Column(
                  children: [
                    Text(
                      '${p == null ? 'Between prayers' : 'Now'}, $at',
                      textAlign: TextAlign.center,
                      style: T.body(14, color: c.gold, weight: FontWeight.w600),
                    ),
                    Text(
                      p != null
                          ? v.nameOf(p)
                          : v.isDuha
                          ? 'Duha (chasht)'
                          : 'Voluntary prayer waits',
                      key: const Key('now'),
                      textAlign: TextAlign.center,
                      style: T.display(p == null ? 30 : 44, color: c.ink),
                    ),
                    Text(
                      switch ((p, p == null ? null : v.endOf(p))) {
                        (null, _) =>
                          '${v.nameOf(to)} at ${hm(v.today.dhuhr)}, in '
                              '${countdown(v.left)}',
                        (_, null) =>
                          'Since ${hm(v.today.of(to))}. Fajr in '
                              '${countdown(v.left)}',
                        (_, final end?) =>
                          '${hm(v.today.of(to))} to ${hm(end)}, '
                              '${countdown(v.left)} left',
                      },
                      textAlign: TextAlign.center,
                      style: T.body(16, color: c.soft),
                    ),
                    const SizedBox(height: 14),
                    ChoiceChipButton(
                      'How to pray ${p == null && v.isDuha ? 'Duha' : v.nameOf(to)}',
                      on: true,
                      onTap: () => context.push(
                        '/prayer/${p == null && v.isDuha ? 'duha' : guideIdOf(to, v)}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Positioned(top: 40, child: StarTip()),
      ],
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
          footer: const TextSpan(
            text:
                'The hadith gives no minutes, so these times are about '
                '(Muslim 831). Voluntary prayer also waits after Fajr until '
                'sunrise, and after Asr until sunset (Bukhari 581). The '
                'schools differ on prayers with a cause. Waiting for a scholar '
                'to review it.',
          ),
          children: [
            for (final (name, at, p) in rows) ...[
              // Before the prayer whose time it comes before.
              for (final w in waitsOf(d))
                if (w.from.isBefore(at) &&
                    !rows.any(
                      (r) => r.$2.isBefore(at) && w.from.isBefore(r.$2),
                    ) &&
                    (name != 'Sunrise'))
                  _WaitRow(w),
              _Row(
                name: p == null ? name : v.nameOf(p),
                at: at,
                guide: p == null ? null : guideIdOf(p, v),
                prayer: p,
                current: p != null && p == v.current,
                settings: s,
              ),
            ],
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
      color: current ? c.cardOn : c.cardOn.withValues(alpha: 0),
      child: Row(
        children: [
          Expanded(
            child: PressRow(
              onTap: guide == null
                  ? null
                  : () => context.push('/prayer/$guide'),
              child: Container(
                constraints: const BoxConstraints(minHeight: 62),
                padding: const EdgeInsets.fromLTRB(12, 6, 0, 6),
                child: Row(
                  children: [
                    Niche(
                      width: 40,
                      height: 48,
                      child: LineIcon(
                        prayerIcon(p),
                        size: 22,
                        color: p == null ? c.muted : c.gold,
                      ),
                    ),
                    const SizedBox(width: 12),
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
                        style: T.body(17, color: ink, weight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hm(at),
                      style: T.number(
                        17,
                        color: current ? c.gold : ink,
                        weight: current ? FontWeight.w700 : FontWeight.w500,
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
