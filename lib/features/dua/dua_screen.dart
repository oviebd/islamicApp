import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/star.dart';
import '../../data/arabic_text.dart';
import '../../data/duas.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';
import 'dua_header.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

/// Duas for the day: what fits this hour, what the person saved, and the rest
/// by moment.
class DuaScreen extends StatefulWidget {
  const DuaScreen({super.key});

  @override
  State<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends State<DuaScreen> {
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
    final ids = context.watch<SettingsBloc>().state.savedDuas;
    final saved = [for (final id in ids) ?findDua(id)];
    final asked = _search.text.trim().isNotEmpty;
    final found = searchDuas(_search.text);
    return ScreenBody(
      tab: true,
      header: const DuaHeader(zikr: false),
      children: [
        const SizedBox(height: 16),
        LaylField(
          key: const Key('dua-search'),
          hint: context.l10n.duaSearchHint,
          label: context.l10n.searchDuasLabel,
          icon: LaylIcons.search,
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        if (asked) ...[
          const SizedBox(height: 14),
          if (found.isEmpty)
            Text(
              context.l10n.nothingFoundWord,
              style: T.body(16, color: c.soft),
            ),
          Group(children: [for (final d in found) DuaRow(d)]),
        ] else ...[
          const SizedBox(height: 16),
          for (final d in duasNow(v)) ...[
            _Card(dua: d, tag: context.l10n.forThisHour),
            const SizedBox(height: 10),
          ],
          _OfDay(dua: duaOfDay(v)),
          if (saved.isNotEmpty) ...[
            SectionHead(context.l10n.savedHead),
            Group(children: [for (final d in saved) DuaRow(d)]),
          ],
          SectionHead(context.l10n.prayerDuas),
          Group(
            children: [
              for (final g in prayerDuaGroups)
                LinkRow(
                  key: Key('group-${g.id}'),
                  leading: _groupNiche(c, g.id),
                  title: g.name.tx,
                  sub: context.l10n.duaCount(digits(g.duas.length)),
                  onTap: () => context.push('/duas/${g.id}'),
                ),
            ],
          ),
          SectionHead(context.l10n.allDuas),
          _Groups(
            // The Quran group is long to name, and stands by itself below.
            duaGroups.where((g) => g.id != 'from-the-quran').toList(),
          ),
          for (final g in duaGroups)
            if (g.id == 'from-the-quran') ...[
              const SizedBox(height: 10),
              Group(
                children: [
                  LinkRow(
                    key: Key('group-${g.id}'),
                    leading: _groupNiche(c, g.id),
                    title: g.name.tx,
                    sub: context.l10n.duaCount(digits(g.duas.length)),
                    onTap: () => context.push('/duas/${g.id}'),
                  ),
                ],
              ),
            ],
        ],
      ],
    );
  }
}

String duaGroupIcon(String id) => switch (id) {
  'waking-and-night' => LaylIcons.today,
  'bathroom-and-wudu' => LaylIcons.drop,
  'clothes' => LaylIcons.clothes,
  'home' => LaylIcons.home,
  'adhan-and-mosque' => LaylIcons.prayer,
  'food-and-drink' => LaylIcons.food,
  'travel' => LaylIcons.travel,
  'people' => LaylIcons.people,
  'illness-and-loss' => LaylIcons.heart,
  'worry-and-hardship' => LaylIcons.lantern,
  'weather-and-sky' => LaylIcons.rain,
  'from-the-quran' => LaylIcons.book,
  'in-the-prayer' => LaylIcons.prayer,
  'witr-and-more' => LaylIcons.moon,
  _ => LaylIcons.star8,
};

Widget _groupNiche(Layl c, String id) =>
    Niche(child: LineIcon(duaGroupIcon(id), color: c.gold, size: 22));

/// The moments, three arches in a row.
class _Groups extends StatelessWidget {
  const _Groups(this.groups);
  final List<DuaGroup> groups;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < groups.length; i += 3) ...[
          if (i > 0) const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + 3; j++) ...[
                  if (j > i) const SizedBox(width: 10),
                  Expanded(
                    child: j < groups.length
                        ? _tile(context, c, groups[j])
                        : const SizedBox(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _tile(BuildContext context, Layl c, DuaGroup g) => Press(
    key: Key('group-${g.id}'),
    onTap: () => context.push('/duas/${g.id}'),
    child: ArchBox(
      shoulder: 54,
      radius: 14,
      inner: 5,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 142),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(7, 36, 7, 12),
          child: Column(
            children: [
              LineIcon(duaGroupIcon(g.id), size: 28, color: c.gold),
              const SizedBox(height: 7),
              Text(
                g.name.tx,
                textAlign: TextAlign.center,
                style: T.body(
                  14,
                  color: c.ink,
                  weight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.duaCount(digits(g.duas.length)),
                style: T.body(12, color: c.muted),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The dua of the day, under the arch.
class _OfDay extends StatelessWidget {
  const _OfDay({required this.dua});
  final DailyDua dua;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      key: Key('now-${dua.id}'),
      onTap: () => context.push('/dua/${dua.id}'),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          ArchBox(
            shoulder: 112,
            radius: 22,
            inner: 8,
            hero: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 62, 32, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.duaOfDay,
                    textAlign: TextAlign.center,
                    style: T.body(13, color: c.gold, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dua.name.tx,
                    textAlign: TextAlign.center,
                    style: T.display(20, color: c.ink),
                  ),
                  Text(
                    bismillahApart(dua.arabic),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    locale: const Locale('ar'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: T.arabic(23, color: c.ink),
                  ),
                  Text(
                    dua.meaning.tx,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: T.body(14, color: c.soft),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(top: 30, child: StarTip(size: 18)),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.dua, required this.tag});
  final DailyDua dua;
  final String tag;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      key: Key('now-${dua.id}'),
      onTap: () => context.push('/dua/${dua.id}'),
      child: LaylCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: Alignment.centerLeft, child: Tag(tag)),
            const SizedBox(height: 10),
            Text(dua.name.tx, style: T.display(22, color: c.ink)),
            const SizedBox(height: 8),
            Text(
              bismillahApart(dua.arabic),
              textDirection: TextDirection.rtl,
              locale: const Locale('ar'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: T.arabic(24, color: c.ink),
            ),
            const SizedBox(height: 6),
            Text(
              dua.meaning.tx,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: T.body(15, color: c.soft),
            ),
          ],
        ),
      ),
    );
  }
}

class DuaRow extends StatelessWidget {
  DuaRow(this.dua) : super(key: Key('dua-${dua.id}'));
  final DailyDua dua;

  @override
  Widget build(BuildContext context) => LinkRow(
    leading: const Niche(child: StarMark(value: 0, size: 22)),
    title: dua.name.tx,
    sub: dua.when.isEmpty ? null : dua.when.tx,
    onTap: () => context.push('/dua/${dua.id}'),
  );
}

/// The duas of one moment.
class DuaGroupScreen extends StatelessWidget {
  const DuaGroupScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final g = findDuaGroup(id) ?? duaGroups.first;
    return ScreenBody(
      header: PageHeader(
        title: g.name.tx,
        sub: context.l10n.duaCount(digits(g.duas.length)),
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 14),
        for (final (i, d) in g.duas.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _DuaCard(d, icon: duaGroupIcon(g.id)),
        ],
      ],
    );
  }
}

/// One dua of a moment, with its first line of Arabic.
class _DuaCard extends StatelessWidget {
  _DuaCard(this.dua, {required this.icon}) : super(key: Key('dua-${dua.id}'));
  final DailyDua dua;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      onTap: () => context.push('/dua/${dua.id}'),
      child: LaylCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Niche(child: LineIcon(icon, color: c.gold, size: 20)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dua.name.tx,
                        style: T.body(
                          17,
                          color: c.ink,
                          weight: FontWeight.w600,
                        ),
                      ),
                      if (dua.when.isNotEmpty)
                        Text(dua.when.tx, style: T.body(14, color: c.muted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              bismillahApart(dua.arabic),
              textDirection: TextDirection.rtl,
              locale: const Locale('ar'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.arabic(21, color: c.ink),
            ),
            const SizedBox(height: 4),
            Text(
              dua.source.cite,
              style: T.body(13, color: c.gold, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
