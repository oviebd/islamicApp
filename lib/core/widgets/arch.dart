import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/layl.dart';
import 'line_icon.dart';
import 'star.dart';

/// The pointed arch of the Mihrab look: straight sides up to [shoulder], two
/// curves to the tip, rounded feet. [inset] draws the same shape inside.
Path archPath(
  Size size, {
  required double shoulder,
  double radius = 18,
  double inset = 0,
}) {
  final w = size.width, h = size.height, i = inset, r = radius;
  final s = math.min(shoulder, math.max(0.0, h - r - i));
  final m = w / 2;
  return Path()
    ..moveTo(i, h - r - i)
    ..lineTo(i, s)
    ..cubicTo(i, s * .5, w * .30, s * .36 + i, m, i * 1.4)
    ..cubicTo(w * .70, s * .36 + i, w - i, s * .5, w - i, s)
    ..lineTo(w - i, h - r - i)
    ..quadraticBezierTo(w - i, h - i, w - r - i, h - i)
    ..lineTo(r + i, h - i)
    ..quadraticBezierTo(i, h - i, i, h - r - i)
    ..close();
}

/// The same arch, open at the foot, to travel along from left to right.
Path archTrail(Rect box, double shoulder) {
  final w = box.width, s = shoulder, m = w / 2;
  return (Path()
        ..moveTo(0, box.height)
        ..lineTo(0, s)
        ..cubicTo(0, s * .5, w * .30, s * .36, m, 0)
        ..cubicTo(w * .70, s * .36, w, s * .5, w, s)
        ..lineTo(w, box.height))
      .shift(box.topLeft);
}

class _ArchPainter extends CustomPainter {
  _ArchPainter({
    required this.shoulder,
    required this.radius,
    required this.colors,
    required this.line,
    required this.inset,
    required this.shadow,
  });

  final double shoulder, radius, inset;
  final List<Color> colors;
  final Color? line;
  final BoxShadow? shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final path = archPath(size, shoulder: shoulder, radius: radius);
    if (shadow case final s?) {
      canvas.drawPath(path.shift(s.offset), s.toPaint());
    }
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(Offset.zero & size),
    );
    if (line case final l?) {
      canvas.drawPath(
        archPath(
          size,
          shoulder: shoulder,
          radius: math.max(2, radius - 2),
          inset: inset,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = l,
      );
    }
  }

  @override
  bool shouldRepaint(_ArchPainter old) =>
      old.shoulder != shoulder ||
      old.radius != radius ||
      old.inset != inset ||
      old.line != line ||
      old.colors.first != colors.first ||
      old.colors.last != colors.last;
}

/// An arch behind [child], as large as the child.
class ArchBox extends StatelessWidget {
  const ArchBox({
    super.key,
    required this.shoulder,
    this.radius = 18,
    this.on = false,
    this.hero = false,
    this.colors,
    this.inner = 7,
    this.lift = true,
    this.child,
  });

  final double shoulder, radius;

  /// Lit, as the chosen one.
  final bool on;

  /// The large arch at the head of a screen.
  final bool hero;
  final List<Color>? colors;

  /// How far inside the gold line runs. Zero leaves it out.
  final double inner;
  final bool lift;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return CustomPaint(
      painter: _ArchPainter(
        shoulder: shoulder,
        radius: radius,
        colors:
            colors ??
            (hero
                ? c.hero
                : on
                ? [c.cardOn, c.card]
                : [c.cardTop, c.card]),
        line: inner > 0 ? c.goldline : null,
        inset: inner,
        shadow: lift ? c.shadow : null,
      ),
      child: child,
    );
  }
}

/// The small arch that holds the icon or star at the start of a row.
class Niche extends StatelessWidget {
  const Niche({
    super.key,
    required this.child,
    this.width = 42,
    this.height = 50,
  });

  final Widget child;
  final double width, height;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return SizedBox(
      width: width,
      height: height,
      child: ArchBox(
        shoulder: height * .46,
        radius: 7,
        inner: 0,
        lift: false,
        colors: [c.onCard, c.onCard],
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// The eight-pointed star that marks the tip of a large arch.
class StarTip extends StatelessWidget {
  const StarTip({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _Tip(Layl.of(context).fill),
  );
}

class _Tip extends CustomPainter {
  _Tip(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 30)
      ..drawPath(starPath, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Tip old) => old.color != color;
}

/// Squares turned on each other, the faint lattice behind a centre.
class KhatamPainter extends CustomPainter {
  KhatamPainter(this.color, {this.radius, this.center, this.count = 4});

  final Color color;
  final double? radius;
  final Offset? center;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final at = center ?? size.center(Offset.zero);
    final r = radius ?? size.shortestSide / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    for (var i = 0; i < count; i++) {
      final path = Path();
      for (var k = 0; k < 4; k++) {
        final a = (45 + 90 * k + i * 22.5) * math.pi / 180;
        final p = at + Offset(math.cos(a), math.sin(a)) * r;
        k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path..close(), paint);
    }
  }

  @override
  bool shouldRepaint(KhatamPainter old) =>
      old.color != color || old.radius != radius || old.center != center;
}

/// A niche with a line icon, at the start of a row.
class IconNiche extends StatelessWidget {
  const IconNiche(this.icon, {super.key, this.color});
  final String icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => Niche(
    child: LineIcon(icon, size: 22, color: color ?? Layl.of(context).gold),
  );
}

/// The large arch at the head of a screen, as wide as the screen, with a star
/// at its tip.
class HeroArch extends StatelessWidget {
  const HeroArch({
    super.key,
    required this.child,
    this.shoulder = 120,
    this.padding = const EdgeInsets.fromLTRB(24, 72, 24, 24),
    this.star = 34,
  });

  final Widget child;
  final double shoulder;
  final EdgeInsets padding;

  /// How far down the star stands, or null for no star.
  final double? star;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topCenter,
    children: [
      ArchBox(
        shoulder: shoulder,
        radius: 24,
        inner: 8,
        hero: true,
        child: SizedBox(
          width: double.infinity,
          child: Padding(padding: padding, child: child),
        ),
      ),
      if (star case final top?)
        Positioned(top: top, child: const StarTip(size: 20)),
    ],
  );
}
