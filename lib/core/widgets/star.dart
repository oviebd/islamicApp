import 'package:material_ui/material_ui.dart';
import 'package:path_drawing/path_drawing.dart';

import '../theme/layl.dart';

final Path starPath = parseSvgPathData(
  'M15 1.5 19 6h5v5l4.5 4-4.5 4v5h-5l-4 4.5L11 24H6v-5l-4.5-4L6 11V6h5z',
);
final Path _tick = parseSvgPathData('M10 15.3l3.5 3.5 6.5-7');

/// The eight-pointed star. [value] runs from empty (0) to done (1).
class StarMark extends StatelessWidget {
  const StarMark({
    super.key,
    required this.value,
    this.size = 30,
    this.tick = true,
    this.stroke = 1.4,
  });

  final double value, size, stroke;
  final bool tick;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _StarPainter(value, c.gold, c.fill, tick, stroke),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.v, this.edge, this.fill, this.tick, this.stroke);

  final double v, stroke;
  final Color edge, fill;
  final bool tick;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 30);
    if (v > 0) {
      canvas.drawPath(
        starPath,
        Paint()..color = fill.withValues(alpha: fill.a * v),
      );
    }
    canvas.drawPath(
      starPath,
      Paint()
        ..color = Color.lerp(edge, tick ? fill : edge, v)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (tick && v > 0) {
      canvas.drawPath(
        _tick,
        Paint()
          ..color = Layl.onFill.withValues(alpha: v)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.v != v || old.edge != edge || old.fill != fill;
}

/// A 44 x 44 button that fills its star and gives a small turn when done.
class StarButton extends StatelessWidget {
  const StarButton({
    super.key,
    required this.done,
    required this.label,
    required this.onTap,
  });

  final bool done;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      toggled: done,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: done ? 1 : 0),
              duration: Duration(milliseconds: still ? 0 : 450),
              curve: Curves.easeOut,
              builder: (_, v, _) {
                final bump = done ? 4 * v * (1 - v) : 0.0;
                return Transform.rotate(
                  angle: bump * .38,
                  child: Transform.scale(
                    scale: 1 + bump * .25,
                    child: StarMark(value: v),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
