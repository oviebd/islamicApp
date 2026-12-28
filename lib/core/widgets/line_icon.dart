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
  static final clock = '${_circle(12, 12, 8.5)}M12 7.5V12l3 2';
  static const save = 'M7 4h10v16l-5-4-5 4z';
  static const chevron = 'M6 9l6 6 6-6';
  static const less = 'M6 15l6-6 6 6';
  static const pause = 'M9 6v12M15 6v12';
  static const hourglass =
      'M7 4h10M7 20h10M8 4c0 5 8 6 8 8s-8 3-8 8M16 4c0 5-8 6-8 8s8 3 8 8';
  static final tune =
      'M4 7h9M17 7h3M4 17h3M11 17h9${_circle(15, 7, 2)}${_circle(9, 17, 2)}';
  static const flag = 'M6 21V4h11l-2.5 4L17 12H6';
  static const play = 'M8.5 6v12l9-6z';
  static const scale = 'M12 4v16M8 20h8M5 7h14M5 7l-2.5 6h5zM19 7l-2.5 6h5z';
  static const book =
      'M12 6.5C10 5 7 4.5 4 5v13c3-.5 6 0 8 1.5 2-1.5 5-2 8-1.5V5c-3-.5-6 0-8 1.5z'
      'M12 6.5v13';
  static const drop =
      'M12 3.5c3.5 4.4 5.5 7.2 5.5 10a5.5 5.5 0 0 1-11 0c0-2.8 2-5.6 5.5-10z'
      'M9.5 14a2.5 2.5 0 0 0 2.5 2.5';
  static const heart =
      'M12 20s-7.5-4.6-7.5-10A4.2 4.2 0 0 1 12 7.5 4.2 4.2 0 0 1 19.5 10'
      'c0 5.4-7.5 10-7.5 10z';
  static final travel = '${_circle(12, 12, 8.5)}M15.5 8.5l-2 5-5 2 2-5z';
  static final people =
      '${_circle(9, 8, 3)}M3.5 19a5.5 5.5 0 0 1 11 0M16 5.3a3 3 0 0 1 0 5.4'
      'M17 14a5.5 5.5 0 0 1 3.5 5';
  static final figure =
      '${_circle(12, 5, 2)}M12 8v7M12 15l-2.5 6M12 15l2.5 6M8 11h8';
  static const pen = 'M4 20l1-4.5L16.5 4l3.5 3.5L8.5 19zM14 6.5L17.5 10';
  static const buzz = 'M8.5 4h7v16h-7zM5 9v6M19 9v6M2.5 10.5v3M21.5 10.5v3';
  static const home = 'M4 11l8-7 8 7M6 9.5V20h12V9.5M10 20v-5h4v5';
  static final bed =
      'M3 18v-9M3 14h18v4M21 14v-1a3 3 0 0 0-3-3h-8v4${_circle(6.5, 11, 1.6)}';
  static const sunup =
      'M3 18h18M7 18a5 5 0 0 1 10 0M12 5v5M9.5 7.5L12 5l2.5 2.5';
  static const sundown =
      'M3 18h18M7 18a5 5 0 0 1 10 0M12 4v5M9.5 6.5L12 9l2.5-2.5';
  static final shadow = '${_circle(9, 8, 3.5)}M9 14v7M9 21l9-4M18 17h3';
  static final ring = '${_circle(12, 12, 8)}${_circle(12, 4, 1.6)}';
  static const clothes =
      'M9 4l-5.5 3 1.8 4L7.5 10v10h9V10l2.2 1 1.8-4L15 4a3 3 0 0 1-6 0z';
  static const food =
      'M4 12h16a8 8 0 0 1-5 7.4v.6H9v-.6A8 8 0 0 1 4 12zM9 8.5c0-1.5 1.5-1.5 1.5-3'
      'M13 8.5c0-1.5 1.5-1.5 1.5-3';
  static const lantern =
      'M9 8h6l1.5 3v6L15 20H9l-1.5-3v-6zM12 8V5.5M10 5.5h4'
      'M12 12.2c1.2 1.4 1.2 3.6 0 3.6s-1.2-2.2 0-3.6z';
  static const rain =
      'M7 15a4 4 0 0 1 .5-8 5 5 0 0 1 9.6 1.3A3.4 3.4 0 0 1 17 15z'
      'M9 18l-.8 2M13 18l-.8 2M17 18l-.8 2';
  static const star8 =
      'M12 3l2.6 3.4H18v3.4l3 2.2-3 2.6V18h-3.4L12 21l-2.6-3H6v-3.4L3 12l3-2.2V6.4h3.4z';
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
