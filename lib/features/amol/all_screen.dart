import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/amols.dart';
import '../settings/settings_bloc.dart';
import 'add_amol.dart';

class AllScreen extends StatefulWidget {
  const AllScreen({super.key});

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
    final three = context.watch<SettingsBloc>().state.three;
    final q = _text.text.trim().toLowerCase();
    final list = [
      for (final a in amols)
        if ((_season == null || a.season == _season) &&
            '${a.name} ${a.when} ${a.what}'.toLowerCase().contains(q))
          a,
    ];
    return ScreenBody(
      children: [
        PageHeader(
          title: 'All amols',
          sub: '${amols.length} in the first version',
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
        const SizedBox(height: 12),
        for (final a in list)
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Press(
                    key: Key('open-${a.id}'),
                    onTap: () => context.push('/amol/${a.id}'),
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
                          Text(a.when, style: T.body(13, color: c.muted)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _AddButton(
                  key: Key('add-${a.id}'),
                  on: three.contains(a.id),
                  name: a.name,
                  onTap: () => toggleAmol(context, a.id),
                ),
              ],
            ),
          ),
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
