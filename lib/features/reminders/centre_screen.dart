import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/say.dart';
import '../../core/widgets/screen.dart';
import '../../data/day_view.dart';
import '../../data/jamaah.dart';
import '../../data/prayer_repository.dart';
import '../../data/reminders.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../prayers/adjust_screen.dart' show nextJamaah;
import '../settings/settings_bloc.dart';
import 'reminder_cubit.dart';

/// Every reminder in one list. Nothing hidden.
class CentreScreen extends StatelessWidget {
  const CentreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final allowed = context.watch<ReminderCubit>().state;
    final bloc = context.read<SettingsBloc>();
    final limit = context.read<ReminderCubit>().limit;
    final plan = planReminders(
      v.now,
      s,
      context.read<PrayerRepository>(),
      limit: limit,
    );
    final next = plan.firstOrNull;
    final d = v.today;
    String at(DateTime t, [int minutes = 0]) =>
        hm(t.add(Duration(minutes: minutes)));

    final own = [
      for (final o in s.own)
        if (s.mine.contains(o.id)) o,
    ];

    Widget row(String id, String title, String sub) => LinkRow(
      title: title,
      sub: sub,
      trailing: LaylSwitch(
        key: Key('remind-$id'),
        on: s.reminders.contains(id),
        label: title,
        onTap: () => bloc.add(ReminderToggled(id)),
      ),
    );
    Widget early(Prayer? p, String title, DateTime at) => row(
      earlyId(p),
      title,
      '${hm(at.subtract(Duration(minutes: s.earlyLead)))}, before ${hm(at)}',
    );
    Widget jamaah(Gathering g) {
      final time = s.jamaah[g];
      void open() => context.push('/adjust?tab=jamaah');
      if (time == null) {
        return LinkRow(
          key: Key('set-${g.reminder}'),
          title: g.label,
          sub: 'Set a time first',
          onTap: open,
        );
      }
      final start = nextJamaah(g, time, context.read<DayCubit>()).start;
      return row(
        g.reminder,
        g.label,
        start == null
            ? 'The fixed time is outside the time of ${g.prayer.label} now, so '
                  'no reminder comes'
            : '${hm(start.subtract(Duration(minutes: s.jamaahLead)))}, '
                  'before ${hm(start)}',
      );
    }

    return ScreenBody(
      children: [
        PageHeader(
          title: 'Reminders',
          sub: 'Everything the app may say to you',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 20),
        if (allowed == false)
          LaylCard(
            color: c.cardOn,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your phone does not allow reminders yet',
                  style: T.body(17, color: c.ink, weight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Allow them here. If nothing happens, open the phone settings, '
                  'find the Sunnah app, and turn on notifications.',
                  style: T.body(15, color: c.soft),
                ),
                const SizedBox(height: 10),
                ChoiceChipButton(
                  'Allow reminders',
                  on: true,
                  onTap: () => context.read<ReminderCubit>().ask(),
                ),
              ],
            ),
          )
        else
          LaylCard(
            color: c.cardOn,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Next', style: T.body(14, color: c.muted)),
                      Text(
                        next == null
                            ? 'Nothing is planned'
                            : next.kind == ReminderKind.prayer
                            ? next.title
                            : next.kind == ReminderKind.early
                            ? 'At ${hm(next.at)}: ${next.title}'
                            : '${next.title}, ${hm(next.at)}',
                        key: const Key('next-reminder'),
                        style: T.body(
                          17,
                          color: c.ink,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ChoiceChipButton(
                  'Send a test',
                  on: false,
                  onTap: () {
                    context.read<ReminderCubit>().test();
                    say(context, 'It should arrive now');
                  },
                ),
              ],
            ),
          ),
        const SectionHead('Special days'),
        Group(
          joined: true,
          children: [
            row(
              'evening-before',
              'The evening before',
              'Half an hour after Maghrib, ${at(d.maghrib, 30)}',
            ),
            LinkRow(
              title: 'Suhoor alarm',
              sub: '${s.suhoorLead} minutes before Fajr, on days you fast',
              trailing: LaylSwitch(
                on: s.suhoorAlarm,
                label: 'Suhoor alarm',
                onTap: () => bloc.add(const SuhoorAlarmToggled()),
              ),
            ),
            row(
              'friday',
              'Friday ghusl (full bath)',
              'Two hours before Dhuhr on Friday',
            ),
            row('hour', 'Friday, the hour of dua', 'One hour before Maghrib'),
            row('salawat', 'More salawat on Friday', 'Friday morning'),
          ],
        ),
        const SectionHead('Prayers'),
        Group(
          joined: true,
          children: [
            for (final p in Prayer.values) row(p.name, p.label, hm(d.of(p))),
          ],
        ),
        const SectionHead('Before a prayer'),
        Group(
          joined: true,
          children: [
            _Leads(
              name: 'early',
              chosen: s.earlyLead,
              onChosen: (n) => bloc.add(EarlyLeadChosen(n)),
            ),
            early(Prayer.fajr, 'Fajr', d.fajr),
            early(null, 'Sunrise', d.sunrise),
            early(Prayer.dhuhr, 'Dhuhr', d.dhuhr),
            early(Prayer.asr, 'Asr', d.asr),
            early(Prayer.maghrib, 'Maghrib (sunset)', d.maghrib),
            early(Prayer.isha, 'Isha', d.isha),
          ],
        ),
        const SectionHead('Before the jamaah'),
        Group(
          joined: true,
          children: [
            _Leads(
              name: 'jamaah',
              chosen: s.jamaahLead,
              onChosen: (n) => bloc.add(JamaahLeadChosen(n)),
            ),
            for (final g in Gathering.values) jamaah(g),
          ],
        ),
        const SectionHead('Dhikr'),
        Group(
          joined: true,
          children: [
            row('morning', 'Morning', 'After Fajr, ${at(d.fajr, 20)}'),
            row('evening', 'Evening', 'After Asr, ${at(d.asr, 20)}'),
            row('sleep', 'Sleep', 'After Isha, ${at(d.isha, 60)}'),
            _DhikrTimes(
              chosen: s.dhikrTimes,
              onChosen: (n) => bloc.add(DhikrTimesChosen(n)),
            ),
          ],
        ),
        const SectionHead('Duas'),
        Group(
          joined: true,
          children: [
            row(
              'dua-now',
              'Dua of the moment',
              'At iftar on a fasting day, at the new moon and in the last ten '
                  'nights',
            ),
          ],
        ),
        if (own.isNotEmpty) ...[
          const SectionHead('Yours'),
          Group(
            joined: true,
            children: [
              for (final o in own)
                row(o.id, o.name, '${o.when}. ${o.remindLine}'),
            ],
          ),
        ],
        const SectionHead('Voluntary prayers'),
        Group(
          joined: true,
          children: [
            row(
              'ishraq',
              'After sunrise (ishraq)',
              'About ${at(d.sunrise, 20)}',
            ),
            row(
              'rawatib',
              '12 rakahs of sunnah',
              'Once a day, just after Fajr begins',
            ),
            row(
              'duha',
              'Duha (chasht)',
              'Two hours after sunrise, ${at(d.sunrise, 120)}',
            ),
            row('witr', 'Witr', 'After Isha, ${at(d.isha, 30)}'),
            row(
              'tahajjud',
              'Tahajjud',
              'The last third of the night, ${hm(v.lastThird)}',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Your phone keeps the next $limit reminders of the app. The more you '
          'turn on, the sooner they run out. '
          '${plan.length < limit || allowed != true ? '' : 'Yours are set until ${longDate(plan.last.at)}. '}'
          'Open the app to set the next ones.',
          style: T.body(14, color: c.muted),
        ),
      ],
    );
  }
}

/// How many times a day a short dhikr is said to the person.
class _DhikrTimes extends StatelessWidget {
  const _DhikrTimes({required this.chosen, required this.onChosen});

  final int chosen;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'A short dhikr, times a day, between Duha and Isha',
          style: T.body(15, color: Layl.of(context).muted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var n = 0; n <= 3; n++)
              ChoiceChipButton(
                n == 0 ? 'Off' : '$n',
                key: Key('dhikr-times-$n'),
                on: n == chosen,
                onTap: () => onChosen(n),
              ),
          ],
        ),
      ],
    ),
  );
}

/// How long before, for a whole group of reminders.
class _Leads extends StatelessWidget {
  const _Leads({
    required this.name,
    required this.chosen,
    required this.onChosen,
  });

  final String name;
  final int chosen;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Minutes before',
          style: T.body(15, color: Layl.of(context).muted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in Settings.leads)
              ChoiceChipButton(
                '$n',
                key: Key('$name-lead-$n'),
                on: n == chosen,
                onTap: () => onChosen(n),
              ),
          ],
        ),
      ],
    ),
  );
}
