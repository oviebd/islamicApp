import 'package:material_ui/material_ui.dart';
import 'package:path_drawing/path_drawing.dart';

String _circle(double x, double y, double r) =>
    'M${x - r} ${y}a$r $r 0 1 0 ${2 * r} 0a$r $r 0 1 0 ${-2 * r} 0';

/// Stroke icons from the design, drawn on a 24 x 24 grid.
abstract final class LaylIcons {
  static const back = 'M15 5l-7 7 7 7';
  static const next = 'M9 5l7 7-7 7';
  static const bell = 'M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15zM10 21h4';
  static const bellOff = '${bell}M4 4l16 16';
  static final search = '${_circle(11, 11, 6)}M16 16l4 4';
  static const up = 'M12 19V6M6 11l6-6 6 6';
  static const down = 'M12 5v13M6 13l6 6 6-6';
  static const share = 'M12 15V4M8 7l4-4 4 4M6 11H5v9h14v-9h-1';
  static const check = 'M5 12.5l4.5 4.5L19 7.5';
  static const close = 'M7 7l10 10M17 7L7 17';
  static const plus = 'M12 5v14M5 12h14';
  static const minus = 'M5 12h14';
  static const moon = 'M20 14.5A8.5 8.5 0 1 1 11 3.5a6.8 6.8 0 0 0 9 11z';
  static final sun =
      '${_circle(12, 12, 4)}M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6l1.4 1.4'
      'M17 17l1.4 1.4M18.4 5.6L17 7M7 17l-1.4 1.4';
  static final pin =
      'M12 21s7-6.2 7-11a7 7 0 1 0-14 0c0 4.8 7 11 7 11z${_circle(12, 10, 2.5)}';
  static const today =
      'M3 17h18M6 17a6 6 0 0 1 12 0M12 4v3M4.5 8.5l2 2M19.5 8.5l-2 2M8 21h8';
  static const calendar = moon;
  static final zikr =
      _circle(12, 4.5, 2) +
      _circle(6, 7.5, 2) +
      _circle(18, 7.5, 2) +
      _circle(5.5, 14, 2) +
      _circle(18.5, 14, 2) +
      _circle(12, 18, 2.2);
  static const prayer =
      'M4 20.5h16M6 20.5v-8h12v8M6 12.5c0-4 6-4.5 6-8 0 3.5 6 4 6 8'
      'M10 20.5v-2.5a2 2 0 0 1 4 0v2.5';
  static final you = '${_circle(12, 8, 4)}M4.5 20.5a7.5 7.5 0 0 1 15 0';
}

class LineIcon extends StatelessWidget {
  const LineIcon(
    this.data, {
    super.key,
    this.size = 20,
    this.stroke = 1.7,
    this.color,
  });

  final String data;
  final double size, stroke;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(
      data,
      stroke,
      color ?? DefaultTextStyle.of(context).style.color ?? Colors.black,
    ),
  );
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.data, this.stroke, this.color);

  final String data;
  final double stroke;
  final Color color;

  static final _cache = <String, Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      _cache[data] ??= parseSvgPathData(data),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.data != data || old.color != color || old.stroke != stroke;
}
