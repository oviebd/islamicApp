import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/amol_duas.dart';
import '../../data/amols.dart';
import '../../data/day_view.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../dua/dua_text.dart';
import '../settings/settings_bloc.dart';
import '../you/past_days.dart';
import 'add_amol.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// One deed, fully explained and fully sourced.
class AmolScreen extends StatelessWidget {
  const AmolScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    final s = context.watch<SettingsBloc>().state;
    final a = s.amol(id), own = a.kind == AmolKind.own;
    final mine = s.mine.contains(id);
    void toggle() => toggleAmol(context, id);
    final season = switch (a) {
      _ when own => l.yours,
      Amol(kind: AmolKind.note) => l.goodToKnow,
      _ => switch (a.season) {
        Season.daily => l.daily,
        Season.weekly => l.weekly,
        Season.monthly => l.monthly,
        Season.yearly => l.yearly,
        Season.occasion => l.onOccasion,
      },
    };
    return ScreenBody(
      bottom: !a.canPick
          ? null
          : mine
          ? OutlineButton(l.onListRemove, onTap: toggle)
          : GoldButton(l.addToMine, onTap: toggle),
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RoundButton(
            icon: LaylIcons.back,
            iconSize: 22,
            label: l.back,
            onTap: () => context.pop(),
          ),
          if (own)
            ChoiceChipButton(
              l.edit,
              on: false,
              onTap: () => context.push('/own/$id'),
            )
          else
            RoundButton(
              icon: LaylIcons.share,
              label: l.share,
              onTap: () => context.push('/share/$id'),
            ),
        ],
      ),
      children: [
        const SizedBox(height: 14),
        HeroArch(
          shoulder: 96,
          star: 30,
          padding: const EdgeInsets.fromLTRB(24, 68, 24, 22),
          child: Column(
            children: [
              Tag(season),
              const SizedBox(height: 10),
              Text(
                a.title,
                textAlign: TextAlign.center,
                style: T.display(28, color: c.ink, height: 1.18),
              ),
              const SizedBox(height: 6),
              Text(
                a.when.tx,
                textAlign: TextAlign.center,
                style: T.body(16, color: c.soft),
              ),
            ],
          ),
        ),
        if (a.what.isNotEmpty || a.why.isNotEmpty) ...[
          const SizedBox(height: 14),
          LaylCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (a.what.isNotEmpty)
                  Text(a.what.tx, style: T.body(17, color: c.ink, height: 1.5)),
                if (a.why.isNotEmpty) ...[
                  if (a.what.isNotEmpty) const SizedBox(height: 8),
                  Text(a.why.tx, style: T.body(17, color: c.soft, height: 1.5)),
                ],
              ],
            ),
          ),
        ],
        if (a.kind == AmolKind.zikr) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: ChoiceChipButton(
              l.openCounter,
              on: false,
              onTap: () => context.push(
                '/count/${context.read<DayCubit>().state.slotOf(id)}',
              ),
            ),
          ),
        ],
        if (amolDuas[id] case final duas?) ...[
          SectionHead(l.whatToSay),
          if (noFixedWords.contains(id)) ...[
            Text(l.noFixedWords, style: T.body(16, color: c.soft)),
            const SizedBox(height: 10),
          ],
          for (final (i, d) in duas.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            DuaText(d.dua, named: true, times: d.times),
          ],
          if (duas.any((d) => d.dua.ayat.isNotEmpty)) ...[
            const SizedBox(height: 10),
            Text(l.translationFrom, style: T.body(14, color: c.muted)),
          ],
        ],
        if (a.byItself) ...[const SizedBox(height: 14), _OnItsDays(a)],
        const SizedBox(height: 22),
        if (!own) ...[..._proof(context, a, s), const SizedBox(height: 18)],
        FourWeeks(id),
        const SizedBox(height: 10),
        Group(
          children: [
            // What comes by itself is reminded of with the special days.
            if (a.remind.isNotEmpty && (a.canPick || a.byItself))
              LinkRow(
                leading: const IconNiche(LaylIcons.bell),
                title: l.remindMe,
                sub: a.byItself
                    ? l.comesItself
                    : own && !mine
                    ? l.restsUntil
                    : own
                    ? a.remind
                    : a.remind.tx,
                trailing: a.reminds && a.canPick && (mine || !own)
                    ? LaylSwitch(
                        key: const Key('remind'),
                        on: s.reminders.contains(id),
                        label: l.remindMeOf(a.title),
                        onTap: () => context.read<SettingsBloc>().add(
                          ReminderToggled(id),
                        ),
                      )
                    : const SizedBox(),
              ),
            if (!own)
              LinkRow(
                leading: const IconNiche(LaylIcons.flag),
                title: l.reportError,
                onTap: () => context.push('/report?amol=$id'),
              ),
          ],
        ),
      ],
    );
  }

  /// Where it is written, and what the schools say. Own amols have neither.
  List<Widget> _proof(BuildContext context, Amol a, Settings s) {
    final c = Layl.of(context), l = context.l10n;
    return [
      Text(
        l.sourcesHead,
        style: T.body(16, color: c.ink, weight: FontWeight.w600),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final r in a.sources)
            Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.edge),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  r.cite,
                  style: T.body(15, color: c.ink, weight: FontWeight.w500),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        a.grade.line,
        style: a.grade == Grade.differ || a.grade == Grade.scholars
            ? T.body(15, color: c.gold, weight: FontWeight.w600)
            : T.body(15, color: c.muted),
      ),
      for (final g in a.grades.split('\n'))
        if (g.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(g.cite, style: T.body(14, color: c.muted)),
          ),
      const SizedBox(height: 16),
      Group(
        children: [
          LinkRow(
            leading: const IconNiche(LaylIcons.scale),
            title: l.yourSchool,
            sub: s.school == School.notSure
                ? l.allFour
                : l.oneSchool(s.school.label),
            onTap: () => context.push('/schools?amol=$id'),
          ),
        ],
      ),
    ];
  }
}

/// When an amol with dates comes next. It opens that day in the calendar.
class _OnItsDays extends StatelessWidget {
  const _OnItsDays(this.amol);
  final Amol amol;

  @override
  Widget build(BuildContext context) {
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final today = v.facts.has(amol.id);
    final d = today ? v.today.date : nextDayOf(amol.id, v.today.date, s);
    // The night belongs to the Hijri day that follows it.
    final page = d == null
        ? null
        : DateTime.utc(d.year, d.month, d.day + (amol.night ? 1 : 0));
    return Group(
      children: [
        LinkRow(
          key: const Key('its-day'),
          leading: const IconNiche(LaylIcons.calendar),
          title: context.l10n.showsItself,
          sub: d == null
              ? context.l10n.noNeedAdd
              : '${today ? context.l10n.today : context.l10n.nextOn(longDate(d))}'
                    '${amol.night ? context.l10n.afterMaghribSuffix : ''}',
          onTap: page == null
              ? null
              : () => context.push('/day/${dayKeyOf(page)}'),
        ),
      ],
    );
  }
}
