import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../core/widgets/room.dart';
import '../../data/settings.dart';
import 'settings_bloc.dart';
import '../../l10n/l10n.dart';

/// Changes between the day and the night look.
class LookButton extends StatelessWidget {
  const LookButton({this.onTab = false, this.inRail = false})
    : super(key: const Key('look'));

  /// At the head of a tab. On a tablet the rail has the button instead.
  final bool onTab;
  final bool inRail;

  @override
  Widget build(BuildContext context) {
    if (onTab && Room.of(context).isTablet) return const SizedBox();
    final day = Layl.of(context).isDay;
    return RoundButton(
      icon: day ? LaylIcons.moon : LaylIcons.sun,
      iconSize: 21,
      inCard: inRail,
      label: day ? context.l10n.nightLook : context.l10n.dayLook,
      onTap: () => context.read<SettingsBloc>().add(
        LookChosen(day ? Look.night : Look.day),
      ),
    );
  }
}
