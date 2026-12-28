import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/room.dart';
import '../../core/widgets/time_text.dart';
import '../../data/day_view.dart';
import '../../data/waits.dart';
import '../../l10n/l10n.dart';

const _ringRadius = 106.0;

/// Noon is at the top, midnight at the bottom. One turn is 24 hours.
class DayRing extends StatefulWidget {
  const DayRing({
    super.key,
    required this.view,
    this.elsewhere,
    required this.onTimes,
    required this.onMoon,
  });

  final DayView view;

  /// The city, when its time is not the time of the phone.
  final String? elsewhere;
  final VoidCallback onTimes, onMoon;

  @override
  State<DayRing> createState() => _DayRingState();
}

class _DayRingState extends State<DayRing> with SingleTickerProviderStateMixin {
  late final _slow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 240),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _slow.stop() : _slow.repeat();
  }

  @override
  void dispose() {
    _slow.dispose();
    super.dispose();
  }

  /// Minutes since the midnight that began the to-do day, by the wall clock.
  static double minutes(DayView v, DateTime t) {
    final next = t.day != v.today.date.day;
    return (next ? 1440 : 0) + t.hour * 60 + t.minute + t.second / 60;
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), v = widget.view, city = widget.elsewhere;
    final still = MediaQuery.disableAnimationsOf(context);
    // Drawn at the size of the design, scaled down on a narrow phone and up on
    // a tablet.
    return FittedBox(
      fit: Room.of(context).isTablet ? BoxFit.contain : BoxFit.scaleDown,
      child: SizedBox(
        width: 350,
        height: 448,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: minutes(v, v.now)),
          duration: Duration(milliseconds: still ? 0 : 1500),
          curve: const Cubic(.45, .05, .2, 1),
          builder: (context, now, _) {
            final a = (now - 720) / 4 * math.pi / 180;
            final marker = Offset(
              175 + _ringRadius * math.sin(a),
              254 - _ringRadius * math.cos(a),
            );
            return Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(
                  child: ArchBox(
                    shoulder: 190,
                    radius: 24,
                    inner: 8,
                    hero: true,
                  ),
                ),
                const Positioned(left: 164, top: 46, child: StarTip()),
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _RingPainter(v, c, now, _slow)),
                  ),
                ),
                Positioned(
                  left: marker.dx - 15,
                  top: marker.dy - 15,
                  child: _Marker(day: v.isDaylight, turn: _slow),
                ),
                Positioned(
                  left: 80,
                  top: 193,
                  width: 190,
                  child: Semantics(
                    button: true,
                    label: context.l10n.ringLabel(
                      hm(v.now),
                      city == null ? '' : context.l10n.ringCity(city),
                      v.currentLine,
                      v.next.lead,
                      countdown(v.left),
                    ),
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: const Key('countdown'),
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onTimes,
                      child: SizedBox(
                        height: 122,
                        // Shrinks as one when the letters are large.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TimeText(
                                v.now,
                                key: const Key('time-now'),
                                style: T.number(
                                  46,
                                  color: c.ink,
                                  weight: FontWeight.w300,
                                ),
                              ),
                              if (city != null)
                                Text(
                                  context.l10n.inCity(city),
                                  style: T.body(12, color: c.muted),
                                ),
                              const SizedBox(height: 2),
                              Text(
                                v.currentLine,
                                key: const Key('current-prayer'),
                                style: T.body(
                                  15,
                                  color: c.gold,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${v.next.lead} ${countdown(v.left)}',
                                style: T.body(14, color: c.soft),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 8,
                  child: Center(
                    child: _MoonPill(view: v, onTap: widget.onMoon),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.day, required this.turn});

  final bool day;
  final Animation<double> turn;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final fade = Duration(milliseconds: still ? 0 : 700);
    return SizedBox.square(
      dimension: 30,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (!still)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: turn,
                builder: (_, _) {
                  final p = (turn.value * 240 / 2.8) % 1;
                  return Transform.scale(
                    scale: .8 + 1.1 * p,
                    child: Opacity(
                      opacity: .6 * (1 - p),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.glow,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          Positioned.fill(
            child: AnimatedOpacity(
              duration: fade,
              opacity: day ? 1 : 0,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      radius: .7,
                      colors: [Color(0xFFFFE9A8), Color(0xFFF2AE2E)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color.fromRGBO(242, 174, 46, .6),
                        blurRadius: 16,
                        spreadRadius: 5,
                      ),
                      BoxShadow(
                        color: Color.fromRGBO(255, 255, 255, .8),
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: AnimatedOpacity(
              duration: fade,
              opacity: day ? 0 : 1,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(246, 223, 164, .45),
                      blurRadius: 16,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: MoonDisc(size: 30),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoonPill extends StatelessWidget {
  const _MoonPill({required this.view, required this.onTap});

  final DayView view;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MoonDisc(
                size: 26,
                phase: view.moonLit > .97 ? 180 : view.moonPhase,
              ),
              const SizedBox(width: 8),
              Text(
                view.moonLine,
                textScaler: TextScaler.noScaling,
                style: T.body(14, color: c.ink, weight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              Text(
                context.l10n.moonLit(digits((view.moonLit * 100).round())),
                textScaler: TextScaler.noScaling,
                style: T.body(14, color: c.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.c, this.now, this.turn) : super(repaint: turn);

  final DayView v;
  final Layl c;
  final double now;
  final Animation<double> turn;

  static const _o = Offset(175, 254);
  static const _r = _ringRadius;

  double _angle(double minutes) => (minutes - 720) / 4 * math.pi / 180;
  Offset _at(double minutes, double r) =>
      _o + Offset(math.sin(_angle(minutes)), -math.cos(_angle(minutes))) * r;

  @override
  void paint(Canvas canvas, Size size) {
    double m(DateTime t) => _DayRingState.minutes(v, t);
    Paint line(Color color, double w) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(_o.dx, _o.dy);
    canvas.rotate(turn.value * 2 * math.pi);
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromCircle(center: Offset.zero, radius: 66),
        line(c.lattice, 1)..strokeCap = StrokeCap.butt,
      );
      canvas.rotate(math.pi / 8);
    }
    canvas.restore();

    canvas.drawCircle(_o, _r, line(c.ring, 2));
    final box = Rect.fromCircle(center: _o, radius: _r);
    void arc(double a, double b, Paint p) {
      if (b <= a) return;
      canvas.drawArc(
        box,
        _angle(a) - math.pi / 2,
        (b - a) / 4 * math.pi / 180,
        false,
        p,
      );
    }

    final rise = m(v.today.sunrise), set = m(v.today.maghrib);
    final end = m(v.tomorrow.fajr);
    arc(rise, set, line(c.blue, 3)..strokeCap = StrokeCap.butt);
    arc(rise, math.min(now, set), line(c.fill, 4));
    arc(set, math.min(now, end), line(c.soft, 4));
    // Where voluntary prayer waits.
    // Inside the ring, so that the dots do not hide them.
    for (final w in waitsOf(v.today)) {
      canvas.drawArc(
        Rect.fromCircle(center: _o, radius: _r - 9),
        _angle(m(w.from)) - math.pi / 2,
        (m(w.to) - m(w.from)) / 4 * math.pi / 180,
        false,
        line(c.off, 5)..strokeCap = StrokeCap.butt,
      );
    }

    final last = m(v.lastThird);
    final points = [
      (
        tr.fajr,
        m(v.today.fajr),
        now >= m(v.today.fajr) && now < m(v.today.isha),
        EventKind.fajr,
      ),
      (tr.dhuhr, m(v.today.dhuhr), null, EventKind.dhuhr),
      (tr.asr, m(v.today.asr), null, EventKind.asr),
      (tr.maghrib, set, null, EventKind.maghrib),
      (tr.isha, m(v.today.isha), null, EventKind.isha),
      (tr.lastThird, last, null, null),
    ];
    for (final (name, at, force, kind) in points) {
      final isNext = kind != null && kind == v.next.kind;
      final past = (force ?? now >= at) && !isNext;
      final p = _at(at, _r);
      final r = isNext ? 7.0 : 5.0;
      canvas.drawCircle(p, r, Paint()..color = past ? c.fill : c.bg);
      canvas.drawCircle(
        p,
        r,
        line(
          isNext
              ? c.gold
              : past
              ? c.fill
              : c.muted,
          2,
        ),
      );
      final t = TextPainter(
        text: TextSpan(
          text: name,
          style: T.body(
            12,
            color: isNext ? c.ink : c.muted,
            weight: isNext ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final l = _at(at, _r + (kind == null ? 15 : 18));
      final dx = l.dx > _o.dx + 17
          ? 0.0
          : l.dx < _o.dx - 17
          ? -t.width
          : -t.width / 2;
      final base = t.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      t.paint(canvas, Offset(l.dx + dx, l.dy + 4 - base));
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.now != now || old.v != v || old.c != c;
}
