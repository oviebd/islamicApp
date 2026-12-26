import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/layl.dart';
import 'star_positions.dart';

/// The sky behind every screen. It never moves when screens change.
class Sky extends StatefulWidget {
  const Sky({super.key, this.deep = false});

  /// A deeper sky for the welcome and counting screens.
  final bool deep;

  @override
  State<Sky> createState() => _SkyState();
}

class _SkyState extends State<Sky> with SingleTickerProviderStateMixin {
  late final _twinkle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still || Layl.of(context).isDay) {
      _twinkle.stop();
    } else if (!_twinkle.isAnimating) {
      _twinkle.repeat();
    }
  }

  @override
  void dispose() {
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final day = Layl.of(context).isDay;
    final still = MediaQuery.disableAnimationsOf(context);
    Widget layer(bool on, CustomPainter painter) => Positioned.fill(
      child: AnimatedOpacity(
        opacity: on ? 1 : 0,
        duration: Duration(milliseconds: still ? 0 : 800),
        curve: Curves.easeInOut,
        child: RepaintBoundary(child: CustomPaint(painter: painter)),
      ),
    );
    return ExcludeSemantics(
      child: Stack(
        children: [
          layer(!day, _NightPainter(false, _twinkle)),
          layer(day, const _DayPainter(false)),
          layer(!day && widget.deep, _NightPainter(true, _twinkle)),
          layer(day && widget.deep, const _DayPainter(true)),
        ],
      ),
    );
  }
}

class _NightPainter extends CustomPainter {
  _NightPainter(this.deep, this.twinkle) : super(repaint: twinkle);

  final bool deep;
  final Animation<double> twinkle;

  @override
  void paint(Canvas canvas, Size s) {
    final m = Matrix4.identity()
      ..translateByDouble(
        s.width * (deep ? .5 : .6),
        s.height * (deep ? .4 : .12),
        0,
        1,
      )
      ..scaleByDouble(
        s.width * (deep ? 1.2 : 1.3),
        s.height * (deep ? .8 : .6),
        1,
        1,
      );
    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [
            deep ? const Color(0xFF2C3878) : const Color(0xFF2A3570),
            const Color(0xFF0B1026),
          ],
          null,
          TileMode.clamp,
          m.storage,
        ),
    );
    final sx = s.width / 390, sy = s.height / 844;
    for (final (x, y, r, tw, delay) in deep ? deepStars : edgeStars) {
      var a = 1.0;
      if (tw && twinkle.value > 0) {
        final p = ((twinkle.value * 6.4 + 6.4 - delay) % 6.4) / 3.2;
        final k = p < 1 ? p : 2 - p;
        a = .25 + .75 * Curves.easeInOut.transform(k.clamp(0, 1));
      }
      canvas.drawCircle(
        Offset(x * sx, y * sy),
        r,
        Paint()..color = const Color(0xFFF3F0E6).withValues(alpha: a),
      );
    }
  }

  @override
  bool shouldRepaint(_NightPainter old) => old.deep != deep;
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.deep);

  final bool deep;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Offset.zero & s;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: deep
              ? const [
                  Color(0xFFA6CBF1),
                  Color(0xFFB4D3F2),
                  Color(0xFFBBD8F4),
                  Color(0xFFDCEAF9),
                  Color(0xFFEDF4FC),
                ]
              : const [Color(0xFFB9D7F5), Color(0xFFD9E9F9), Color(0xFFF1F6FC)],
          stops: deep ? const [0, .45, .64, .84, 1] : const [0, .36, .62],
        ).createShader(rect),
    );
    if (deep) return;
    // The lattice: two squares in each 64 px tile, fading from the top right.
    canvas.saveLayer(rect, Paint()..color = const Color(0xB3FFFFFF));
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final square = Rect.fromCircle(center: Offset.zero, radius: 23);
    for (var y = 0.0; y < 400; y += 64) {
      for (var x = 0.0; x < s.width; x += 64) {
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(x, y, 64, 64));
        canvas.translate(x + 32, y + 32);
        canvas.drawRect(square, p);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(square, p);
        canvas.restore();
      }
    }
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.radial(Offset(s.width - 60, 40), 330, [
          Colors.white,
          Colors.white.withValues(alpha: 0),
        ]),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.deep != deep;
}
