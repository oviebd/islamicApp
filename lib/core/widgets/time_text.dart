import 'package:material_ui/material_ui.dart';

import '../../data/day_view.dart';

/// A time in large letters, with a smaller AM or PM. It shrinks before it
/// wraps.
class TimeText extends StatelessWidget {
  const TimeText(
    this.time, {
    super.key,
    required this.style,
    this.align = Alignment.centerRight,
  });

  final DateTime time;
  final TextStyle style;
  final Alignment align;

  @override
  Widget build(BuildContext context) {
    final [clock, half] = hm(time).split('\u00A0');
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: align,
      child: Text.rich(
        TextSpan(
          text: clock,
          children: [
            TextSpan(
              text: '\u00A0$half',
              style: TextStyle(fontSize: style.fontSize! * .62),
            ),
          ],
        ),
        maxLines: 1,
        softWrap: false,
        style: style,
      ),
    );
  }
}
