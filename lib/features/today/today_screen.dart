import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/room.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/star.dart';
import '../../data/amols.dart';
import '../../data/day_view.dart';
import '../../data/now.dart';
import '../../data/settings.dart';
import '../../data/special_days.dart';
import '../../data/zikr.dart';
import '../calendar/special_rows.dart';
import '../clock/day_cubit.dart';
import '../fasting/fast_times.dart';
import '../prayers/prayers_screen.dart' show prayerIcon;
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';
import '../zikr/zikr_bloc.dart';
import 'day_ring.dart';
import 'today_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final l = context.l10n, room = Room.of(context);
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${v.hijri}',
                style: T.display(room.isTablet ? 32 : 26, color: c.ink),
              ),
              const SizedBox(height: 4),
              Text(v.dateLine, style: T.body(15, color: c.muted)),
            ],
          ),
        ),
        // On a tablet both are at the foot of the rail.
        if (!room.isTablet) ...[
          const SizedBox(width: 8),
          const LookButton(onTab: true),
          const SizedBox(width: 8),
          RoundButton(
            icon: LaylIcons.bell,
            label: l.reminders,
            onTap: () => context.push('/centre'),
          ),
        ],
      ],
    );
    final ring = DayRing(
      view: v,
      elsewhere: context.read<DayCubit>().elsewhere,
      onTimes: () => context.go('/prayers'),
      onMoon: () => context.push('/moon'),
    );
    // A pause hides fasting, unless it is a Ramadan day still fasted.
    final fast = [
      if (!v.fastFacts.resting || v.fastFacts.isFastDay) ...[
        const SizedBox(height: 12),
        FastTimes.now(v, key: const Key('fast-times')),
      ],
    ];
    final columns = room.isTablet ? 2 : 1;
    final amols = [
      if (v.facts.resting) ...[const SizedBox(height: 12), const _Paused()],
      Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l.amolsToday,
                style: T.display(20, color: c.ink, height: 1.2),
              ),
            ),
            RoundButton(
              key: const Key('add-amol'),
              icon: LaylIcons.plus,
              label: l.addAmol,
              onTap: () => context.push('/all'),
            ),
          ],
        ),
      ),
      _DayAmols(columns: columns),
      if (s.mine.isEmpty)
        OutlineButton(
          l.addAmol,
          icon: LaylIcons.plus,
          onTap: () => context.push('/all'),
        ),
      const SizedBox(height: 14),
      _Tomorrow(view: v, settings: s),
      _Ahead(view: v),
    ];
    return switch (room) {
      Room.phone => ScreenBody(
        tab: true,
        header: header,
        children: [
          const SizedBox(height: 12),
          ring,
          const SizedBox(height: 12),
          _Now(view: v, settings: s),
          const SizedBox(height: 12),
          _PrayerArches(view: v),
          ...fast,
          ...amols,
        ],
      ),
      Room.upright => ScreenBody(
        tab: true,
        wide: true,
        header: header,
        children: [
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(flex: 4, child: ring),
              const SizedBox(width: 20),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Now(view: v, settings: s),
                    ...fast,
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _PrayerArches(view: v),
          ...amols,
        ],
      ),
      Room.side => TwoPanes(
        header: header,
        left: [
          const SizedBox(height: 18),
          ring,
          const SizedBox(height: 14),
          _PrayerArches(view: v),
        ],
        right: [
          const SizedBox(height: 18),
          _Now(view: v, settings: s, columns: 2),
          ...fast,
          ...amols,
        ],
      ),
    };
  }
}

/// Said while the extra deeds rest, with the way back.
class _Paused extends StatelessWidget {
  const _Paused();

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    return LaylCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      color: c.cardOn,
      child: Row(
        children: [
          Niche(child: LineIcon(LaylIcons.pause, color: c.gold)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.paused,
                  style: T.body(17, color: c.ink, weight: FontWeight.w600),
                ),
                Text(
                  v.facts.makeUp ?? context.l10n.pausedSub,
                  style: T.body(14, color: c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ChoiceChipButton(
            context.l10n.endPause,
            on: true,
            onTap: () => context.read<SettingsBloc>().add(const PauseEnded()),
          ),
        ],
      ),
    );
  }
}

/// What fits this minute: a prayer, a dua when one does, and a dhikr.
class _Now extends StatelessWidget {
  const _Now({required this.view, required this.settings, this.columns = 1});

  final DayView view;
  final Settings settings;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final done = context.watch<TodayBloc>().state.done;
    return Group(
      key: const Key('now-card'),
      columns: columns,
      children: [
        for (final line in nowFor(view, settings, done: done))
          LinkRow(
            key: Key('now-${line.kind.name}'),
            leading: Niche(
              child: LineIcon(
                switch (line.kind) {
                  NowKind.prayer =>
                    view.wait == null ? LaylIcons.prayer : LaylIcons.hourglass,
                  NowKind.dua => LaylIcons.book,
                  NowKind.dhikr => LaylIcons.zikr,
                },
                color: c.gold,
                size: 22,
              ),
            ),
            title: line.title,
            sub: line.sub,
            onTap: () => context.push(line.opens),
          ),
      ],
    );
  }
}

/// The five prayers as small arches, the one of this hour lit.
class _PrayerArches extends StatelessWidget {
  const _PrayerArches({required this.view});
  final DayView view;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), tablet = Room.of(context).isTablet;
    Widget sized(Widget child) => tablet
        ? SizedBox(height: 100, child: child)
        : AspectRatio(aspectRatio: 65 / 92, child: child);
    return Row(
      children: [
        for (final (i, p) in Prayer.values.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Press(
              key: Key('arch-${p.name}'),
              onTap: () => context.go('/prayers'),
              label: '${p.label} ${hm(view.today.of(p))}',
              selected: p == view.current,
              excludeChild: true,
              child: sized(
                ArchBox(
                  shoulder: 36,
                  radius: 10,
                  inner: 0,
                  colors: p == view.current ? [c.fill, c.fill] : null,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(3, tablet ? 26 : 30, 3, 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomCenter,
                      child: Column(
                        children: [
                          if (tablet) ...[
                            LineIcon(
                              prayerIcon(p),
                              size: 20,
                              color: p == view.current ? Layl.onFill : c.gold,
                            ),
                            const SizedBox(height: 4),
                          ],
                          Text(
                            p.label,
                            style: T.body(
                              13,
                              color: p == view.current ? Layl.onFill : c.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            hm(view.today.of(p)),
                            style: T.number(
                              12,
                              color: p == view.current ? Layl.onFill : c.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One amol of today, with its star.
class _TodayAmol extends StatelessWidget {
  _TodayAmol(this.id, {this.special = false}) : super(key: ValueKey(id));

  /// It is here because of the date.
  final bool special;
  final String id;

  @override
  Widget build(BuildContext context) {
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final marks = context.watch<TodayBloc>().state.done;
    final zikr = context.watch<ZikrBloc>().state;
    final a = s.amol(id), slot = v.slotOf(id), done = marks.contains(slot);
    // One fast on a day with two reasons counts for both.
    final all = id == 'fasting' && v.facts.has(id)
        ? {id, ...v.facts.fastReasons}
        : {slot};
    final line = amolLine(
      id,
      v,
      s,
      done: done,
      next: nextDayOf(id, v.today.date, s),
      said: a.kind == AmolKind.zikr ? zikr.of(slot).dua : 0,
    );
    return _AmolRow(
      key: Key('amol-$id'),
      title: amolTitle(id, v, s),
      sub: special ? '${context.l10n.specialTag} · $line' : line,
      done: done,
      resting: v.facts.rests(a),
      onTick: () {
        if (s.vibrate) HapticFeedback.lightImpact();
        context.read<TodayBloc>().add(AmolsMarked(all, done: !done));
      },
      onOpen: () => context.push(switch (a.kind) {
        AmolKind.zikr => '/count/$slot',
        _ when id == 'fasting' => '/fasting',
        AmolKind.prayer when _voluntary.contains(id) => '/voluntary?open=$id',
        _ => '/amol/$id',
      }),
    );
  }
}

/// The prayers that have a window on the Voluntary screen.
const _voluntary = {'tahajjud', 'witr', 'duha', 'rawatib'};

/// The amols of today in one list: first what belongs to this date, which
/// nobody has to pick, then what the person chose.
class _DayAmols extends StatefulWidget {
  const _DayAmols({required this.columns});
  final int columns;

  @override
  State<_DayAmols> createState() => _DayAmolsState();
}

class _DayAmolsState extends State<_DayAmols> {
  static const _few = 3;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final facts = context.watch<DayCubit>().state.facts;
    final mine = context.watch<SettingsBloc>().state.mine;
    final special = facts.byItself(mine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (special.isNotEmpty)
          Rise(
            order: 0,
            child: Group(
              columns: widget.columns,
              children: [
                for (final a in special.take(_all ? special.length : _few))
                  _TodayAmol(a.id, special: true),
              ],
            ),
          ),
        if (special.length > _few)
          Align(
            alignment: Alignment.centerLeft,
            child: Transform.translate(
              offset: const Offset(-12, 0),
              child: TextLink(
                _all
                    ? context.l10n.showFewer
                    : context.l10n.showAll(digits(special.length)),
                size: 14,
                onTap: () => setState(() => _all = !_all),
              ),
            ),
          )
        else if (special.isNotEmpty)
          const SizedBox(height: 10),
        Rise(
          order: 1,
          child: Group(
            columns: widget.columns,
            children: [for (final id in mine) _TodayAmol(id)],
          ),
        ),
      ],
    );
  }
}

/// "Thursday and White Day fast" when two reasons meet on one day.
String amolTitle(String id, DayView v, Settings s) {
  final a = s.amol(id);
  // The name in the list stays as the review document has it.
  if (id == 'duha') return tr.duhaName;
  if (id != 'fasting') return a.title;
  final f = v.facts;
  if (!f.has(id)) return a.title;
  final day = weekdays[f.weekday - 1];
  return f.isWhiteDay ? tr.weekdayWhiteFast(day) : tr.weekdayFast(day);
}

String amolLine(
  String id,
  DayView v,
  Settings s, {
  required bool done,
  int said = 0,
  DateTime? next,
}) {
  final f = v.facts;
  bool before(DateTime t) => v.now.isBefore(t);
  switch (id) {
    case 'fasting':
      if (f.hijri.noFasting) return tr.noFastingToday;
      if (f.hijri.isRamadan) return tr.afterRamadanFast;
      if (!f.isMondayOrThursday) {
        return tr.nextOn(f.weekday < 4 ? tr.thursday : tr.monday);
      }
      final two = f.isWhiteDay;
      if (done) return two ? tr.keptTodayBoth : tr.keptToday;
      return two ? tr.oneFastBoth : tr.iftarAt(hm(v.today.maghrib));
    case 'white-days':
      if (f.isWhiteDay) {
        return done ? tr.keptToday : tr.whiteDayLine(f.whiteDayName);
      }
      return tr.whiteDaysRule;
    case 'evening' || 'morning' || 'sleep' || 'after':
      if (done) {
        return id == 'after' ? tr.saidAfter(v.latest.label) : tr.saidToday;
      }
      final all = zikrSet(id).duas.length;
      if (id == 'after' && said == 0) {
        return tr.afterSteps(v.latest.label, digits(all));
      }
      final opens = switch (id) {
        'evening' => v.today.asr,
        'sleep' => v.today.isha,
        _ => v.today.fajr,
      };
      if (said > 0 && said < all) return tr.saidSome(digits(said), digits(all));
      final since = switch (id) {
        'evening' => tr.asr,
        'sleep' => tr.isha,
        _ => tr.fajr,
      };
      return before(opens)
          ? tr.opensAt(hm(opens))
          : tr.shortDuasSince(digits(all), since);
    case 'witr':
      if (done) return tr.witrPrayed;
      return before(v.today.isha)
          ? tr.witrAfterIsha(hm(v.today.isha))
          : tr.witrNow;
    case 'duha':
      if (done) return tr.prayed;
      return tr.duhaWindow(hm(v.today.sunrise), hm(v.today.dhuhr));
    case 'tahajjud':
      if (done) return tr.prayed;
      return tr.lastThirdFrom(hm(v.lastThird));
  }
  if (s.amol(id).kind == AmolKind.own) {
    final line = done
        ? tr.doneToday
        : f.has(id) || next == null
        ? (s.amol(id).kind == AmolKind.own
              ? s.amol(id).when
              : s.amol(id).when.tx)
        : tr.nextOn(longDate(next));
    return tr.yoursLine(line);
  }
  if (done) {
    return s.amol(id).kind == AmolKind.fast ? tr.keptToday : tr.doneToday;
  }
  if (s.amol(id).night) return tr.tonightAfterMaghrib;
  if (!f.has(id)) {
    return next == null ? s.amol(id).when.tx : tr.nextOn(longDate(next));
  }
  if (id == 'friday') return tr.fridayLine(hm(v.today.dhuhr));
  if (id == 'hour') {
    return tr.fromTo(
      hm(v.today.maghrib.subtract(const Duration(hours: 1))),
      hm(v.today.maghrib),
    );
  }
  return s.amol(id).when.tx;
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
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
        color: done ? c.cardOn : c.cardOn.withValues(alpha: 0),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                const Niche(width: 46, height: 54, child: SizedBox()),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: StarButton(
                    done: done,
                    label: context.l10n.markDone(title),
                    onTap: resting ? null : onTick,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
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
                        style: T.body(
                          17,
                          color: c.ink,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        resting ? context.l10n.pausedForNow : sub,
                        style: T.body(14, color: c.muted),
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

/// The next three special days, the ones of today apart.
class _Ahead extends StatelessWidget {
  const _Ahead({required this.view});
  final DayView view;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsBloc>().state;
    final t = view.today.date;
    final today = DateTime.utc(t.year, t.month, t.day);
    final next = DateTime.utc(t.year, t.month, t.day + 1);
    final list = specialDays(today, today.add(const Duration(days: 120)), s)
        // Tonight's are already among today's.
        .where(
          (d) =>
              d.first.isAfter(today) &&
              !(d.night && d.first == next) &&
              !d.onlyNewMoon,
        )
        .take(3)
        .toList();
    if (list.isEmpty) return const SizedBox();
    return Column(
      key: const Key('coming-up'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHead(context.l10n.comingUp),
        Group(
          children: [
            for (final d in list)
              SpecialRow(
                d,
                today: today,
                onTap: () => context.push('/day/${dayKeyOf(d.first)}'),
              ),
          ],
        ),
      ],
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
    final l = context.l10n;
    final title = f.isFriday
        ? l.tomorrowFriday
        : f.isWhiteDay
        ? l.tomorrowWhite
        : l.tomorrowIs(weekdays[f.weekday - 1]);
    final line = f.isFastDay
        ? l.suhoorEndsLine(
            f.isWhiteDay
                ? l.whiteDayPrefix(f.whiteDayName)
                : f.hijri.isRamadan
                ? l.ramadanPrefix
                : '',
            hm(fajr),
          )
        : f.isFriday
        ? l.fridayTip
        : l.fajrAt(hm(fajr));
    return LaylCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Press(
              onTap: () => context.push('/day/${dayKeyOf(view.tomorrow.date)}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: T.body(15, color: c.ink, weight: FontWeight.w600),
                  ),
                  Text(line, style: T.body(14, color: c.muted)),
                ],
              ),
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
                        ? l.alarmAt(
                            hm(
                              fajr.subtract(
                                Duration(minutes: settings.suhoorLead),
                              ),
                            ),
                          )
                        : l.setAlarm,
                    style: T.body(
                      15,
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
