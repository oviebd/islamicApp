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
import '../../l10n/l10n.dart';

/// Every reminder in one list. Nothing hidden.
class CentreScreen extends StatelessWidget {
  const CentreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final l = context.l10n;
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
      l.beforeTime(hm(at.subtract(Duration(minutes: s.earlyLead))), hm(at)),
    );
    Widget jamaah(Gathering g) {
      final time = s.jamaah[g];
      void open() => context.push('/adjust?tab=jamaah');
      if (time == null) {
        return LinkRow(
          key: Key('set-${g.reminder}'),
          title: g.label,
          sub: l.setTimeFirst,
          onTap: open,
        );
      }
      final start = nextJamaah(g, time, context.read<DayCubit>()).start;
      return row(
        g.reminder,
        g.label,
        start == null
            ? l.outsideTime(g.prayer.label)
            : l.beforeTime(
                hm(start.subtract(Duration(minutes: s.jamaahLead))),
                hm(start),
              ),
      );
    }

    return ScreenBody(
      header: PageHeader(
        title: l.reminders,
        sub: l.centreSub,
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 20),
        if (allowed == false)
          LaylCard(
            color: c.cardOn,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.notAllowed,
                  style: T.body(17, color: c.ink, weight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(l.notAllowedHelp, style: T.body(15, color: c.soft)),
                const SizedBox(height: 10),
                ChoiceChipButton(
                  l.allowReminders,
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
                      Text(l.nextLabel, style: T.body(14, color: c.muted)),
                      Text(
                        next == null
                            ? l.nothingPlanned
                            : next.kind == ReminderKind.prayer
                            ? next.title
                            : next.kind == ReminderKind.early
                            ? l.atColon(hm(next.at), next.title)
                            : l.commaJoin(next.title, hm(next.at)),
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
                  l.sendTest,
                  on: false,
                  onTap: () {
                    context.read<ReminderCubit>().test();
                    say(context, l.shouldArrive);
                  },
                ),
              ],
            ),
          ),
        SectionHead(l.specialDays),
        Group(
          joined: true,
          children: [
            row(
              'evening-before',
              l.eveningBefore,
              l.halfHourAfter(at(d.maghrib, 30)),
            ),
            LinkRow(
              title: l.suhoorAlarm,
              sub: l.suhoorAlarmSub(digits(s.suhoorLead)),
              trailing: LaylSwitch(
                on: s.suhoorAlarm,
                label: l.suhoorAlarm,
                onTap: () => bloc.add(const SuhoorAlarmToggled()),
              ),
            ),
            row('friday', l.fridayGhusl, l.twoHoursBefore),
            row('hour', l.fridayHour, l.hourBefore),
            row('salawat', l.salawatFriday, l.fridayMorning),
          ],
        ),
        SectionHead(l.prayersHead),
        Group(
          joined: true,
          children: [
            for (final p in Prayer.values) row(p.name, p.label, hm(d.of(p))),
          ],
        ),
        SectionHead(l.beforePrayer),
        Group(
          joined: true,
          children: [
            _Leads(
              name: 'early',
              chosen: s.earlyLead,
              onChosen: (n) => bloc.add(EarlyLeadChosen(n)),
            ),
            early(Prayer.fajr, l.fajr, d.fajr),
            early(null, l.sunrise, d.sunrise),
            early(Prayer.dhuhr, l.dhuhr, d.dhuhr),
            early(Prayer.asr, l.asr, d.asr),
            early(Prayer.maghrib, l.maghribSunset, d.maghrib),
            early(Prayer.isha, l.isha, d.isha),
          ],
        ),
        SectionHead(l.beforeJamaah),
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
        SectionHead(l.dhikr),
        Group(
          joined: true,
          children: [
            row('morning', l.morning, l.afterAt(l.fajr, at(d.fajr, 20))),
            row('evening', l.evening, l.afterAt(l.asr, at(d.asr, 20))),
            row('sleep', l.sleep, l.afterAt(l.isha, at(d.isha, 60))),
            _DhikrTimes(
              chosen: s.dhikrTimes,
              onChosen: (n) => bloc.add(DhikrTimesChosen(n)),
            ),
          ],
        ),
        SectionHead(l.duas),
        Group(
          joined: true,
          children: [row('dua-now', l.duaMoment, l.duaMomentSub)],
        ),
        if (own.isNotEmpty) ...[
          SectionHead(l.yours),
          Group(
            joined: true,
            children: [
              for (final o in own)
                row(o.id, o.name, '${o.when}. ${o.remindLine}'),
            ],
          ),
        ],
        SectionHead(l.voluntaryPrayers),
        Group(
          joined: true,
          children: [
            row('ishraq', l.ishraqRow, l.about(at(d.sunrise, 20))),
            row('rawatib', l.rawatibTitle, l.onceFajr),
            row('duha', l.duhaName, l.twoHoursSunrise(at(d.sunrise, 120))),
            row('witr', l.witr, l.afterAt(l.isha, at(d.isha, 30))),
            row('tahajjud', l.tahajjud, l.lastThirdAt(hm(v.lastThird))),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          [
            l.keepsNext(digits(limit)),
            if (plan.length >= limit && allowed == true)
              l.setUntil(longDate(plan.last.at)),
            l.openToSet,
          ].join(' '),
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
          context.l10n.dhikrTimesHint,
          style: T.body(15, color: Layl.of(context).muted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var n = 0; n <= 3; n++)
              ChoiceChipButton(
                n == 0 ? context.l10n.off : digits(n),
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
          context.l10n.minutesBefore,
          style: T.body(15, color: Layl.of(context).muted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in Settings.leads)
              ChoiceChipButton(
                digits(n),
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
