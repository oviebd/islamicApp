import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/layl.dart';

const moonNight = AssetImage('assets/images/moon-night.webp');
const moonDay = AssetImage('assets/images/moon-day.webp');

/// The moon at its real phase. [phase] is in degrees: 0 new, 180 full.
class MoonDisc extends StatelessWidget {
  const MoonDisc({
    super.key,
    required this.size,
    this.phase = 180,
    this.tilt = 0,
    this.pale = false,
    this.shadow,
    this.blur = 0,
    this.limb,
  });

  final double size, phase, tilt;

  /// Softens the edge of the shadow, for the large counting moon.
  final double blur;

  /// Turn of the shadow alone, when it differs from [tilt].
  final double? limb;

  /// The daytime moon, for the large moons on a blue sky.
  final bool pale;
  final Color? shadow;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: tilt * math.pi / 180,
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image(
                image: pale ? moonDay : moonNight,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
              ),
              if ((phase - 180).abs() > .5)
                Transform.rotate(
                  angle: ((limb ?? tilt) - tilt) * math.pi / 180,
                  child: CustomPaint(
                    painter: _ShadowPainter(
                      phase,
                      shadow ?? Layl.of(context).dark,
                      blur,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The unlit part of the disc.
Path moonShadow(double phase, double r) {
  final waxing = phase <= 180;
  final k = math.cos(phase * math.pi / 180);
  final outer = r * 1.4;
  final p = Path()
    ..moveTo(0, -outer)
    ..arcToPoint(
      Offset(0, outer),
      radius: Radius.circular(outer),
      clockwise: !waxing,
    )
    ..lineTo(0, r)
    ..arcToPoint(
      Offset(0, -r),
      radius: Radius.elliptical(math.max(.1, k.abs() * r), r),
      clockwise: waxing ? k <= 0 : k > 0,
    )
    ..close();
  return p;
}

class _ShadowPainter extends CustomPainter {
  _ShadowPainter(this.phase, this.color, this.blur);

  final double phase, blur;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final paint = Paint()..color = color;
    if (blur > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    canvas.drawPath(moonShadow(phase, size.width / 2), paint);
  }

  @override
  bool shouldRepaint(_ShadowPainter old) =>
      old.phase != phase || old.color != color;
}
