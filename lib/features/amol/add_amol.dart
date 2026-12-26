import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/say.dart';
import '../../data/amols.dart';
import '../settings/settings_bloc.dart';

/// Adds an amol to the three, or takes it out. When three are chosen already,
/// it asks which one rests.
Future<void> toggleAmol(BuildContext context, String id) async {
  final bloc = context.read<SettingsBloc>();
  final three = bloc.state.three;
  if (three.contains(id) || three.length < 3) {
    bloc.add(AmolToggled(id));
    say(
      context,
      three.contains(id) ? 'Taken out of your three' : 'Added to your three',
    );
    return;
  }
  final c = Layl.of(context);
  final out = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: c.sheet,
    barrierColor: const Color(0x8C0B1026),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (x) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Which one rests?', style: T.display(24, color: c.ink)),
            const SizedBox(height: 6),
            Text(
              'You have three. ${amolById(id).name} takes the place of the one you tap.',
              style: T.body(15, color: c.soft),
            ),
            const SizedBox(height: 16),
            for (final t in three) ...[
              PickTile(
                key: Key('rest-$t'),
                title: amolById(t).name,
                sub: amolById(t).when,
                on: false,
                onTap: () => Navigator.of(x).pop(t),
              ),
              const SizedBox(height: 8),
            ],
            Center(
              child: TextLink(
                'Keep my three',
                onTap: () => Navigator.of(x).pop(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (out == null || !context.mounted) return;
  bloc.add(AmolSwapped(out: out, add: id));
  say(context, 'Added to your three');
}
