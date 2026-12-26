import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/moon_disc.dart';

/// Stands in for a screen that a later phase builds.
class SoonScreen extends StatelessWidget {
  const SoonScreen({super.key, required this.name, this.tab = false});

  final String name;
  final bool tab;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MoonDisc(size: 96, phase: 50),
            const SizedBox(height: 24),
            Text(name, style: T.display(26, color: c.ink)),
            const SizedBox(height: 8),
            Text('Being built', style: T.body(15, color: c.soft)),
            // You holds the way to Pause. The rest of it comes later.
            if (name == 'You') ...[
              const SizedBox(height: 24),
              OutlineButton('Pause', onTap: () => context.push('/pause')),
            ],
            if (!tab) ...[
              const SizedBox(height: 24),
              OutlineButton('Back', onTap: () => context.pop()),
            ],
          ],
        ),
      ),
    );
  }
}
