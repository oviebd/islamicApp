import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/say.dart';
import '../settings/settings_bloc.dart';
import '../../l10n/l10n.dart';

/// Adds an amol to the list, or takes it off with a way back.
void toggleAmol(BuildContext context, String id) {
  final bloc = context.read<SettingsBloc>();
  final place = bloc.state.mine.indexOf(id);
  bloc.add(AmolToggled(id));
  if (place < 0) return say(context, context.l10n.addedToMine);
  say(
    context,
    context.l10n.removedKept,
    undo: () => bloc.add(AmolPutBack(id, place)),
  );
}
