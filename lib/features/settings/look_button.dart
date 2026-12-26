import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../../data/settings.dart';
import 'settings_bloc.dart';

/// Changes between the day and the night look.
class LookButton extends StatelessWidget {
  const LookButton() : super(key: const Key('look'));

  @override
  Widget build(BuildContext context) {
    final day = Layl.of(context).isDay;
    return RoundButton(
      icon: day ? LaylIcons.moon : LaylIcons.sun,
      iconSize: 21,
      label: day ? 'Switch to the night look' : 'Switch to the day look',
      onTap: () => context.read<SettingsBloc>().add(
        LookChosen(day ? Look.night : Look.day),
      ),
    );
  }
}
