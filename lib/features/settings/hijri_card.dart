import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/line_icon.dart';
import '../clock/day_cubit.dart';
import 'settings_bloc.dart';

/// Today's Hijri date, with a day earlier and a day later beside it.
class HijriCard extends StatelessWidget {
  const HijriCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final s = context.watch<SettingsBloc>().state;
    final h = context.watch<DayCubit>().state.hijri;
    Widget button(String key, String icon, String label, int by) {
      final to = s.hijriShift + by;
      final can = s.canShiftHijri(to);
      return RoundButton(
        key: Key(key),
        inCard: true,
        icon: icon,
        label: label,
        opacity: can ? 1 : .35,
        onTap: can
            ? () => context.read<SettingsBloc>().add(HijriShifted(to))
            : null,
      );
    }

    return LaylCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hijri date today',
            style: T.body(16, color: c.ink, weight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              button('hijri-less', LaylIcons.minus, 'One day earlier', -1),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    '$h',
                    key: const Key('hijri-today'),
                    textAlign: TextAlign.center,
                    style: T.display(20, color: c.ink, height: 1.3),
                  ),
                ),
              ),
              button('hijri-more', LaylIcons.plus, 'One day later', 1),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Each Hijri month begins with the new moon, so the date can differ '
            'by a day from place to place. Now and then, check it with your '
            'local mosque, and tap − or + to match.',
            style: T.body(14, color: c.soft, height: 1.4),
          ),
        ],
      ),
    );
  }
}
