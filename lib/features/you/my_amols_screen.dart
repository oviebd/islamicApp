import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/screen.dart';
import '../../core/widgets/star.dart';
import '../../data/amols.dart';
import '../amol/add_amol.dart';
import '../settings/settings_bloc.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

class MyAmolsScreen extends StatelessWidget {
  const MyAmolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), l = context.l10n;
    final s = context.watch<SettingsBloc>().state;
    final bloc = context.read<SettingsBloc>();
    return ScreenBody(
      header: PageHeader(
        title: l.myAmols,
        sub: l.myAmolsSub,
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 22),
        for (final (i, id) in s.mine.indexed)
          Padding(
            key: ValueKey(id),
            padding: const EdgeInsets.only(bottom: 10),
            child: Rise(
              order: i,
              child: LaylCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Niche(child: StarMark(value: 0, size: 22)),
                        const SizedBox(width: 12),
                        Expanded(child: _Name(s.amol(id))),
                        if (i > 0)
                          RoundButton(
                            key: Key('up-$id'),
                            icon: LaylIcons.up,
                            inCard: true,
                            label: l.moveUp(s.amol(id).title),
                            onTap: () => bloc.add(AmolMovedUp(id)),
                          ),
                        if (i < s.mine.length - 1) ...[
                          const SizedBox(width: 8),
                          RoundButton(
                            key: Key('down-$id'),
                            icon: LaylIcons.down,
                            inCard: true,
                            label: l.moveDown(s.amol(id).title),
                            onTap: () => bloc.add(AmolMovedDown(id)),
                          ),
                        ],
                      ],
                    ),
                    Transform.translate(
                      offset: const Offset(-12, 0),
                      child: Wrap(
                        children: [
                          TextLink(
                            l.open,
                            size: 14,
                            onTap: () => context.push('/amol/$id'),
                          ),
                          if (s.amol(id).kind == AmolKind.own)
                            TextLink(
                              l.edit,
                              size: 14,
                              onTap: () => context.push('/own/$id'),
                            ),
                          TextLink(
                            l.replace,
                            size: 14,
                            onTap: () => context.push('/all?swap=$id'),
                          ),
                          TextLink(
                            l.remove,
                            size: 14,
                            color: c.muted,
                            onTap: () => toggleAmol(context, id),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        OutlineButton(
          l.addAmol,
          icon: LaylIcons.plus,
          onTap: () => context.push('/all'),
        ),
        const SizedBox(height: 10),
        OutlineButton(l.writeOwn, onTap: () => context.push('/own/new')),
        const SizedBox(height: 18),
        Text(l.asMany, style: T.body(15, color: c.muted)),
        if (s.retired.isNotEmpty) ...[
          SectionHead(l.removedList),
          Group(
            children: [
              for (final id in s.retired)
                LinkRow(
                  leading: const Niche(child: StarMark(value: 0, size: 22)),
                  title: s.amol(id).title,
                  sub: s.amol(id).kind == AmolKind.own
                      ? l.yoursLine(s.amol(id).when)
                      : s.amol(id).when.tx,
                  onTap: () => context.push('/amol/$id'),
                  trailing: RoundButton(
                    key: Key('back-$id'),
                    icon: LaylIcons.plus,
                    inCard: true,
                    label: l.putBack(s.amol(id).title),
                    onTap: () => toggleAmol(context, id),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Name extends StatelessWidget {
  const _Name(this.a);
  final Amol a;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            a.title,
            style: T.body(17, color: c.ink, weight: FontWeight.w600),
          ),
          Text(
            a.kind == AmolKind.own ? context.l10n.yoursLine(a.when) : a.when.tx,
            style: T.body(14, color: c.muted),
          ),
        ],
      ),
    );
  }
}
