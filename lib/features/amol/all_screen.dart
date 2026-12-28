import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/say.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/star.dart';
import '../../data/amols.dart';
import '../settings/settings_bloc.dart';
import 'add_amol.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

class AllScreen extends StatefulWidget {
  const AllScreen({super.key, this.swap});

  /// The amol to take the place of. It stays until another one is tapped.
  final String? swap;

  @override
  State<AllScreen> createState() => _AllScreenState();
}

class _AllScreenState extends State<AllScreen> {
  final _text = TextEditingController();
  Season? _season;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    final s = context.watch<SettingsBloc>().state;
    final swap = widget.swap;
    final q = _text.text.trim().toLowerCase();
    final list = [
      for (final a in [
        for (final o in s.own)
          if (!o.deleted) o.asAmol,
        ...amols,
      ])
        if ((swap == null || a.canPick && !s.mine.contains(a.id)) &&
            (_season == null || a.season == _season) &&
            '${a.name} ${a.bangla} ${a.when} ${a.when.tx} ${a.what} '
                    '${a.what.tx} ${a.group} ${a.group.tx} '
                    '${a.sources.join(' ')}'
                .toLowerCase()
                .contains(q))
          a,
    ];
    void pick(String id) {
      if (swap == null) return toggleAmol(context, id);
      context.read<SettingsBloc>().add(AmolSwapped(out: swap, add: id));
      say(context, l.replaced);
      context.pop();
    }

    final groups = <(String, List<Amol>)>[];
    for (final a in list) {
      final name = a.kind == AmolKind.own ? l.yours : a.group.tx;
      groups.lastOrNull?.$1 == name
          ? groups.last.$2.add(a)
          : groups.add((name, [a]));
    }
    return ScreenBody(
      header: PageHeader(
        title: swap == null ? l.allAmols : l.replace,
        sub: swap == null
            ? l.withRefs(digits(amols.length))
            : l.chooseReplace(s.amol(swap).title),
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 18),
        LaylField(
          key: const Key('amol-search'),
          hint: l.search,
          label: l.searchAmols,
          icon: LaylIcons.search,
          controller: _text,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: OverflowBox(
            maxWidth: MediaQuery.sizeOf(context).width,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                for (final (name, v) in [
                  (l.all, null),
                  (l.daily, Season.daily),
                  (l.weekly, Season.weekly),
                  (l.monthly, Season.monthly),
                  (l.yearly, Season.yearly),
                  (l.onOccasion, Season.occasion),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChipButton(
                      name,
                      on: _season == v,
                      onTap: () => setState(() => _season = v),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        OutlineButton(
          l.writeOwn,
          icon: LaylIcons.plus,
          onTap: () =>
              context.push(swap == null ? '/own/new' : '/own/new?swap=$swap'),
        ),
        const SizedBox(height: 8),
        for (final (name, rows) in groups) ...[
          SectionHead(name),
          Group(
            children: [
              for (final a in rows)
                LinkRow(
                  key: Key('open-${a.id}'),
                  leading: const Niche(child: StarMark(value: 0, size: 22)),
                  title: a.title,
                  sub: a.byItself
                      ? l.showsByItself(a.when.tx)
                      : a.kind == AmolKind.own
                      ? l.yoursLine(a.when)
                      : a.when.tx,
                  onTap: () =>
                      swap == null ? context.push('/amol/${a.id}') : pick(a.id),
                  trailing: a.canPick
                      ? _AddButton(
                          key: Key('add-${a.id}'),
                          on: s.mine.contains(a.id),
                          name: a.title,
                          onTap: () => pick(a.id),
                        )
                      : null,
                ),
            ],
          ),
        ],
        if (list.isEmpty) ...[
          const SizedBox(height: 50),
          Text(
            l.nothingMatches,
            textAlign: TextAlign.center,
            style: T.body(16, color: c.soft),
          ),
          Center(
            child: TextLink(
              l.clearSearch,
              onTap: () => setState(() {
                _text.clear();
                _season = null;
              }),
            ),
          ),
        ],
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    super.key,
    required this.on,
    required this.name,
    required this.onTap,
  });

  final bool on;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Press(
      onTap: onTap,
      label: on ? context.l10n.removeName(name) : context.l10n.addName(name),
      selected: on,
      excludeChild: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? c.fill : c.onCard,
          shape: BoxShape.circle,
        ),
        child: LineIcon(
          on ? LaylIcons.check : LaylIcons.plus,
          stroke: 2,
          color: on ? Layl.onFill : c.ink,
        ),
      ),
    );
  }
}
