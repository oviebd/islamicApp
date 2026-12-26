import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/day_view.dart';
import '../../data/prayer_repository.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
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
    final s = context.watch<SettingsBloc>().state;
    return ScreenBody(
      bottom: Row(
        children: [
          Expanded(
            child: OutlineButton(
              'Adjust',
              onTap: () => context.push('/adjust'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlineButton(
              'Voluntary',
              onTap: () => context.push('/voluntary'),
            ),
          ),
        ],
      ),
      children: [
        PageHeader(
          title: 'Prayer times',
          sub: '${s.city.name}, ${s.method.label}',
          onBack: () => context.pop(),
        ),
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
    // Where the sun is on the line, between two rows.
    final i = rows.lastIndexWhere((r) => !v.now.isBefore(r.$2)).clamp(0, 5);
    final y = i == 5
        ? 5.0
        : i +
              v.now.difference(rows[i].$2).inSeconds /
                  rows[i + 1].$2.difference(rows[i].$2).inSeconds;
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
              style: T.body(14, color: c.soft),
            ),
          ),
        Stack(
          children: [
            Positioned(
              left: 11,
              top: 29,
              bottom: 29,
              child: Container(width: 2, color: c.ring),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              curve: const Cubic(.2, .8, .2, 1),
              left: 2,
              top: 19 + y * 58,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: c.fill,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: c.cardOn, spreadRadius: 4)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Column(
                children: [
                  for (final (n, (name, at, p)) in rows.indexed)
                    _Row(
                      name: name,
                      at: at,
                      prayer: p,
                      current: n == i,
                      settings: s,
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LaylCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Voluntary prayer waits at three moments',
                style: T.body(15, color: c.ink, weight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  text:
                      'While the sun rises (${hm(d.sunrise)}), at its highest '
                      'point before Dhuhr, and while it sets, just before '
                      '${hm(d.maghrib)}. ',
                  children: [
                    TextSpan(
                      text: 'Muslim 831',
                      style: TextStyle(color: c.muted),
                    ),
                  ],
                ),
                style: T.body(14, color: c.soft),
              ),
            ],
          ),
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
    required this.current,
    required this.settings,
  });

  final String name;
  final DateTime at;
  final Prayer? prayer;
  final bool current;
  final Settings settings;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), p = prayer;
    final add = p == null ? 0 : settings.adjustOf(p);
    final on = p != null && settings.reminders.contains(p.name);
    return Container(
      height: 58,
      padding: const EdgeInsets.only(left: 14),
      decoration: BoxDecoration(
        color: current ? c.cardOn : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: name,
                children: [
                  if (add != 0)
                    TextSpan(
                      text: '  ${add > 0 ? '+' : '−'}${add.abs()} min',
                      style: T.body(12, color: c.gold),
                    ),
                ],
              ),
              style: T.body(
                16,
                color: c.ink,
                weight: current ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          Text(hm(at), style: T.display(23, color: c.ink, height: 1.4)),
          const SizedBox(width: 12),
          if (p == null)
            const SizedBox(width: 44)
          else
            RoundButton(
              key: Key('bell-${p.name}'),
              icon: LaylIcons.bell,
              label: '$name reminder, ${on ? 'on' : 'off'}',
              plain: true,
              opacity: on ? 1 : .4,
              onTap: () =>
                  context.read<SettingsBloc>().add(ReminderToggled(p.name)),
            ),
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
    return Column(
      children: [
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
          child: row([
            monthNames[t.month - 1].substring(0, 3), 'Fajr', 'Rise', 'Dhuhr', //
            'Asr', 'Maghrib', 'Isha',
          ], T.body(12, color: c.muted)),
        ),
        for (var d = 1; d <= count; d++)
          Builder(
            builder: (_) {
              final p = repo.day(s, t.year, t.month, d);
              final now = d == t.day;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
                decoration: BoxDecoration(
                  color: now ? c.cardOn : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: row(
                  [
                    '$d', hm(p.fajr), hm(p.sunrise), hm(p.dhuhr), hm(p.asr), //
                    hm(p.maghrib), hm(p.isha),
                  ],
                  T.body(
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
    );
  }
}
