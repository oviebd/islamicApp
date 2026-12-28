import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/star.dart';
import '../../data/amols.dart';

/// Amols of one day with their references. A tap opens each.
class AmolRows extends StatelessWidget {
  const AmolRows(this.amols, {super.key, this.color});
  final List<Amol> amols;
  final Color? color;

  @override
  Widget build(BuildContext context) => Group(
    color: color,
    children: [
      for (final a in amols)
        LinkRow(
          key: Key('of-day-${a.id}'),
          leading: const Niche(child: StarMark(value: 0, size: 22)),
          title: a.name,
          sub:
              '${a.night ? 'From Maghrib the evening before. ' : ''}'
              '${a.sources.join(', ')}',
          onTap: () => context.push('/amol/${a.id}'),
        ),
    ],
  );
}
