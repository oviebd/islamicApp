import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../data/duas.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';
import 'dua_header.dart';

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
      children: [
        const DuaHeader(zikr: false),
        LaylField(
          key: const Key('dua-search'),
          hint: 'Search, for example travel',
          label: 'Search duas',
          icon: LaylIcons.search,
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        if (asked) ...[
          const SizedBox(height: 14),
          if (found.isEmpty)
            Text(
              'Nothing found. Try one English word.',
              style: T.body(16, color: c.soft),
            ),
          Group(children: [for (final d in found) DuaRow(d)]),
        ] else ...[
          const SizedBox(height: 16),
          for (final d in duasNow(v)) ...[
            _Card(dua: d, tag: 'For this hour'),
            const SizedBox(height: 10),
          ],
          _Card(dua: duaOfDay(v), tag: 'Dua of the day'),
          if (saved.isNotEmpty) ...[
            const SectionHead('Saved'),
            Group(children: [for (final d in saved) DuaRow(d)]),
          ],
          const SectionHead('All duas'),
          Group(
            children: [
              for (final g in duaGroups)
                LinkRow(
                  key: Key('group-${g.id}'),
                  title: g.name,
                  value: '${g.duas.length}',
                  onTap: () => context.push('/duas/${g.id}'),
                ),
            ],
          ),
        ],
      ],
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
            Text(dua.name, style: T.display(22, color: c.ink)),
            const SizedBox(height: 8),
            Text(
              dua.arabic,
              textDirection: TextDirection.rtl,
              locale: const Locale('ar'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: T.arabic(24, color: c.ink),
            ),
            const SizedBox(height: 6),
            Text(
              dua.meaning,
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
    title: dua.name,
    sub: dua.when.isEmpty ? null : dua.when,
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
      children: [
        PageHeader(
          title: g.name,
          sub: '${g.duas.length} duas',
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 14),
        Group(children: [for (final d in g.duas) DuaRow(d)]),
      ],
    );
  }
}
