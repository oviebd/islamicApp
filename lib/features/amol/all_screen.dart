import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/say.dart';
import '../../core/widgets/screen.dart';
import '../../data/amols.dart';
import '../settings/settings_bloc.dart';
import 'add_amol.dart';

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
    final c = Layl.of(context);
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
            '${a.name} ${a.bangla} ${a.when} ${a.what} ${a.group} '
                    '${a.sources.join(' ')}'
                .toLowerCase()
                .contains(q))
          a,
    ];
    void pick(String id) {
      if (swap == null) return toggleAmol(context, id);
      context.read<SettingsBloc>().add(AmolSwapped(out: swap, add: id));
      say(context, 'Swapped');
      context.pop();
    }

    return ScreenBody(
      children: [
        PageHeader(
          title: swap == null ? 'All amols' : 'Swap',
          sub: swap == null
              ? '${amols.length} with references, and your own'
              : 'What takes the place of ${s.amol(swap).name}?',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 18),
        LaylField(
          key: const Key('amol-search'),
          hint: 'Search',
          label: 'Search amols',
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
                  ('All', null),
                  ('Daily', Season.daily),
                  ('Weekly', Season.weekly),
                  ('Monthly', Season.monthly),
                  ('Yearly', Season.yearly),
                  ('On occasion', Season.occasion),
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
          'Write your own',
          icon: LaylIcons.plus,
          onTap: () =>
              context.push(swap == null ? '/own/new' : '/own/new?swap=$swap'),
        ),
        const SizedBox(height: 8),
        for (final (i, a) in list.indexed) ...[
          if (i == 0 || list[i - 1].group != a.group)
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 4),
              child: Text(
                a.kind == AmolKind.own ? 'Yours' : a.group,
                style: T.body(14, color: c.gold, weight: FontWeight.w600),
              ),
            ),
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Press(
                    key: Key('open-${a.id}'),
                    onTap: () => swap == null
                        ? context.push('/amol/${a.id}')
                        : pick(a.id),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 62),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            a.name,
                            style: T.body(
                              15,
                              color: c.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            a.byItself
                                ? 'Shows by itself. ${a.when}'
                                : a.kind == AmolKind.own
                                ? 'Yours. ${a.when}'
                                : a.when,
                            style: T.body(13, color: c.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (a.canPick) ...[
                  const SizedBox(width: 4),
                  _AddButton(
                    key: Key('add-${a.id}'),
                    on: s.mine.contains(a.id),
                    name: a.name,
                    onTap: () => pick(a.id),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (list.isEmpty) ...[
          const SizedBox(height: 50),
          Text(
            'Nothing matches that.',
            textAlign: TextAlign.center,
            style: T.body(15, color: c.soft),
          ),
          Center(
            child: TextLink(
              'Clear the search',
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
      label: on ? 'Take out $name' : 'Add $name',
      selected: on,
      excludeChild: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? c.fill : c.card,
          shape: BoxShape.circle,
          border: Border.all(color: on ? c.fill : c.edge),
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
