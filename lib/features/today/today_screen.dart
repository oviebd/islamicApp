import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/star.dart';
import '../../data/amols.dart';
import '../../data/day_view.dart';
import '../../data/settings.dart';
import '../../data/zikr.dart';
import '../clock/day_cubit.dart';
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';
import '../zikr/zikr_bloc.dart';
import 'day_ring.dart';
import 'today_bloc.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final done = context.watch<TodayBloc>().state.done;
    final zikr = context.watch<ZikrBloc>().state;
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
                  Text('${v.hijri}', style: T.display(26, color: c.ink)),
                  const SizedBox(height: 4),
                  Text(v.dateLine, style: T.body(14, color: c.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const LookButton(),
            const SizedBox(width: 8),
            RoundButton(
              icon: LaylIcons.bell,
              label: 'Reminders',
              onTap: () => context.push('/soon/Reminders'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DayRing(
          view: v,
          onTimes: () => context.push('/prayers'),
          onMoon: () => context.push('/soon/Moon tonight'),
        ),
        if (v.facts.resting) ...[
          const SizedBox(height: 12),
          LaylCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Paused. ',
                          style: T.body(14, color: c.ink, weight: FontWeight.w600),
                        ),
                        const TextSpan(text: 'Zikr and dua stay with you.'),
                      ],
                    ),
                    style: T.body(14, color: c.soft),
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChipButton(
                  'End pause',
                  on: false,
                  onTap: () => context.read<SettingsBloc>().add(const PauseEnded()),
                ),
              ],
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 6),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Your three for today',
                    style: T.display(20, color: c.ink, height: 1.2),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(12, 0),
                  child: TextLink(
                    'Edit',
                    size: 14,
                    onTap: () => context.push('/pick'),
                  ),
                ),
              ],
            ),
          ),
        ),
        for (final (i, id) in s.three.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          Rise(
            order: i,
            child: _AmolRow(
              key: Key('amol-$id'),
              title: amolTitle(id, v),
              sub: amolLine(
                id,
                v,
                done: done.contains(id),
                said: amolById(id).kind == AmolKind.zikr ? zikr.of(id).dua : 0,
              ),
              done: done.contains(id),
              resting: v.facts.resting && amolById(id).kind != AmolKind.zikr,
              onTick: () {
                HapticFeedback.lightImpact();
                context.read<TodayBloc>().add(AmolTicked(id));
              },
              onOpen: () => context.push(switch (amolById(id).kind) {
                AmolKind.zikr => '/count/$id',
                AmolKind.fast => '/fasting',
                AmolKind.prayer => '/voluntary?open=$id',
              }),
            ),
          ),
        ],
        const SizedBox(height: 14),
        _Tomorrow(view: v, settings: s),
      ],
    );
  }
}

/// "Thursday and White Day fast" when two reasons meet on one day.
String amolTitle(String id, DayView v) {
  final a = amolById(id);
  if (id != 'fasting') return a.name;
  final f = v.facts;
  if (!f.isMondayOrThursday || f.hijri.noFasting) return a.name;
  final day = weekdays[f.weekday - 1];
  return f.isWhiteDay ? '$day and White Day fast' : '$day fast';
}

String amolLine(String id, DayView v, {required bool done, int said = 0}) {
  final f = v.facts;
  bool before(DateTime t) => v.now.isBefore(t);
  switch (id) {
    case 'fasting':
      if (f.hijri.noFasting) return 'No fasting today';
      if (!f.isMondayOrThursday) {
        return 'Next on ${f.weekday < 4 ? 'Thursday' : 'Monday'}';
      }
      final two = f.isWhiteDay;
      if (done) {
        return two ? 'Kept today, both days counted' : 'Kept today';
      }
      return two ? 'One fast, both days counted' : 'Iftar at ${hm(v.today.maghrib)}';
    case 'white-days':
      if (f.isWhiteDay) {
        return done ? 'Kept today' : '${f.whiteDayName} White Day';
      }
      return '13, 14 and 15 of each lunar month';
    case 'evening':
      if (done) return 'Said for today';
      final all = zikrSet(id).duas.length;
      if (said > 0 && said < all) return '$said of $all said, carry on';
      return before(v.today.asr)
          ? 'Opens at ${hm(v.today.asr)}'
          : '$all short duas, open since Asr';
    case 'witr':
      if (done) return 'Prayed. Sleep well';
      return before(v.today.isha)
          ? 'After Isha at ${hm(v.today.isha)}, before you sleep'
          : 'Isha has passed. Pray it before you sleep';
    case 'duha':
      if (done) return 'Prayed';
      return 'After ${hm(v.today.sunrise)}, before ${hm(v.today.dhuhr)}';
    case 'tahajjud':
      if (done) return 'Prayed';
      return 'Last third from ${hm(v.lastThird)}';
  }
  return amolById(id).when;
}

class _AmolRow extends StatelessWidget {
  const _AmolRow({
    super.key,
    required this.title,
    required this.sub,
    required this.done,
    required this.onTick,
    required this.onOpen,
    this.resting = false,
  });

  final String title, sub;
  final bool done, resting;
  final VoidCallback onTick, onOpen;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final done = this.done && !resting;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 350),
      opacity: resting ? .55 : 1,
      child: AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.only(left: 6, right: 14),
      decoration: BoxDecoration(
        color: done ? c.cardOn : c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: done ? c.fill : c.line),
      ),
      child: Row(
        children: [
          StarButton(
            done: done,
            label: 'Mark $title done',
            onTap: resting ? null : onTick,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Press(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: T.body(16, color: c.ink, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      resting ? 'Resting while you are paused' : sub,
                      style: T.body(13, color: c.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _Tomorrow extends StatelessWidget {
  const _Tomorrow({required this.view, required this.settings});

  final DayView view;
  final Settings settings;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), f = view.tomorrowFacts;
    final fajr = view.tomorrow.fajr;
    final on = settings.suhoorAlarm;
    final title = f.isFriday
        ? 'Tomorrow is Friday'
        : f.isWhiteDay
        ? 'Tomorrow is a White Day'
        : 'Tomorrow is ${weekdays[f.weekday - 1]}';
    final line = f.isFastDay
        ? '${f.isWhiteDay
              ? '${f.whiteDayName} White Day. '
              : f.hijri.isRamadan
              ? 'Ramadan. '
              : ''}Suhoor ends ${hm(fajr)}.'
        : f.isFriday
        ? 'Bathe, go early, more salawat.'
        : 'Fajr at ${hm(fajr)}.';
    return Container(
      padding: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: T.body(14, color: c.ink, weight: FontWeight.w600),
                ),
                Text(line, style: T.body(13, color: c.muted)),
              ],
            ),
          ),
          if (f.isFastDay) ...[
            const SizedBox(width: 12),
            Press(
              key: const Key('alarm'),
              onTap: () =>
                  context.read<SettingsBloc>().add(const SuhoorAlarmToggled()),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: on ? c.cardOn : c.fill,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    on
                        ? 'Alarm ${hm(fajr.subtract(Duration(minutes: settings.suhoorLead)))}'
                        : 'Set alarm',
                    style: T.body(
                      14,
                      color: on ? c.gold : Layl.onFill,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
