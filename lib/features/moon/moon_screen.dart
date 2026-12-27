import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/moon_disc.dart';
import '../../data/cities.dart';
import '../../data/day_view.dart';
import '../../data/hijri_date.dart';
import '../../data/moon.dart';
import '../../data/stars.dart';
import '../clock/day_cubit.dart';
import '../settings/look_button.dart';
import '../settings/settings_bloc.dart';

const _winds = [
  'north', 'north-northeast', 'northeast', 'east-northeast', 'east', //
  'east-southeast', 'southeast', 'south-southeast', 'south',
  'south-southwest', 'southwest', 'west-southwest', 'west',
  'west-northwest', 'northwest', 'north-northwest',
];

String wind(double azimuth) => _winds[(azimuth / 22.5).round() % 16];

/// The real sky of the chosen city, through the coming night.
class MoonScreen extends StatefulWidget {
  const MoonScreen({super.key});

  @override
  State<MoonScreen> createState() => _MoonScreenState();
}

class _MoonScreenState extends State<MoonScreen>
    with SingleTickerProviderStateMixin {
  /// Where in the night the picture stands, from 0 to 1.
  late final _at = AnimationController(vsync: this);
  MoonNight? _night;
  Crescent? _crescent;
  String _for = '';

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  void _load(DayView v, City city) {
    final key = '${v.dayKey} ${city.id} ${city.lat}';
    if (key == _for) return;
    _for = key;
    final n = _night = MoonNight.of(
      v.today.maghrib,
      // Tomorrow's sunrise.
      context.read<DayCubit>().dayOf(v.tomorrow.date).sunrise,
      city.lat,
      city.lon,
    );
    _crescent = Crescent.next(v.now, city.lat, city.lon);
    final span = n.end.difference(n.start).inSeconds;
    final now = v.now.difference(n.start).inSeconds;
    // Outside the night, open three and a half hours after sunset.
    _at.value = now > 0 && now < span ? now / span : math.min(.9, 12600 / span);
  }

  void _play() {
    if (_at.isAnimating) {
      _at.stop();
      setState(() {});
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _at.value = _at.value >= 1 ? 0 : math.min(1, _at.value + .08);
      return;
    }
    if (_at.value >= .999) _at.value = 0;
    _at
        .animateTo(
          1,
          duration: Duration(milliseconds: (7500 * (1 - _at.value)).round()),
        )
        .whenComplete(() {
          if (mounted) setState(() {});
        });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final days = context.read<DayCubit>();
    _load(v, s.city);
    final n = _night!;
    final span = n.end.difference(n.start);
    String time(DateTime? t) => t == null ? '–' : hm(days.inCity(t));
    final safe = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (_, box) {
        // The sky takes what the panel leaves, up to its height in the design.
        final sky = math.max(300.0, math.min(470.0, box.maxHeight * .557));
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: ColoredBox(
              color: c.sheet,
              child: AnimatedBuilder(
                animation: _at,
                builder: (_, _) {
                  final t = n.start.add(span * _at.value);
                  final m = Moon.position(t, s.city.lat, s.city.lon);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: sky,
                        child: Stack(
                          clipBehavior: Clip.hardEdge,
                          children: [
                            Positioned.fill(
                              child: Semantics(
                                label: 'Sky over ${s.city.name} at ${time(t)}',
                                child: _SkyView(
                                  at: t,
                                  night: n,
                                  moon: m,
                                  city: s.city,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 24,
                              right: 24,
                              top: math.max(54, safe.top + 8),
                              child: PageHeader(
                                title: 'Moon tonight',
                                sub:
                                    // The night belongs to the next Hijri day.
                                    '${v.tomorrowFacts.hijri}, '
                                    '${fullDate(v.today.date)}, '
                                    '${s.city.name}',
                                onBack: () => context.pop(),
                                action: const LookButton(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          0,
                          24,
                          math.max(24, safe.bottom + 12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  time(t),
                                  key: const Key('moon-clock'),
                                  style: T.display(
                                    34,
                                    color: c.ink,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    m.altitude < 0
                                        ? 'Below the horizon'
                                        : '${m.altitude.round()}° up in the ${wind(m.azimuth)}',
                                    textAlign: TextAlign.right,
                                    style: T.body(15, color: c.soft),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Press(
                                  key: const Key('play'),
                                  onTap: _play,
                                  label: _at.isAnimating
                                      ? 'Pause'
                                      : 'Play the night',
                                  excludeChild: true,
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: c.card,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: c.edge),
                                    ),
                                    child: CustomPaint(
                                      painter: _PlayPainter(
                                        _at.isAnimating,
                                        c.ink,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: LaylSlider(
                                    value: _at.value,
                                    max: 1,
                                    label: 'Time of night, ${time(t)}',
                                    onChanged: (x) {
                                      _at.stop();
                                      _at.value = x;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                border: Border(top: BorderSide(color: c.line)),
                              ),
                              child: Row(
                                children: [
                                  for (final (name, x) in [
                                    ('Rises', n.rise),
                                    ('Highest', n.highest),
                                    ('Sets', n.set),
                                  ])
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: T.body(14, color: c.muted),
                                          ),
                                          Text(
                                            time(x),
                                            style: T.display(22, color: c.ink),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (_crescent != null) _CrescentCard(_crescent!),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PlayPainter extends CustomPainter {
  const _PlayPainter(this.playing, this.color);
  final bool playing;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(.75);
    final p = Paint()..color = color;
    if (playing) {
      canvas
        ..drawRect(const Rect.fromLTWH(-5, -7, 4, 14), p)
        ..drawRect(const Rect.fromLTWH(1, -7, 4, 14), p);
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(-4, -7)
          ..lineTo(7, 0)
          ..lineTo(-4, 7)
          ..close(),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_PlayPainter old) =>
      old.playing != playing || old.color != color;
}

class _CrescentCard extends StatelessWidget {
  const _CrescentCard(this.x);
  final Crescent x;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final days = context.read<DayCubit>();
    final s = context.read<SettingsBloc>().state;
    final from = days.inCity(x.from), to = days.inCity(x.to);
    // Three days on is surely inside the month this crescent opens.
    final month = HijriDate.of(
      from.year,
      from.month,
      from.day + 3,
      shift: s.hijriShift,
    );
    return LaylCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: const SizedBox(
                width: 84,
                height: 108,
                child: CustomPaint(painter: _DuskPainter()),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${month.monthName} crescent',
                  style: T.display(18, color: c.ink, height: 1.2),
                ),
                const SizedBox(height: 5),
                Text(
                  '${longDate(from)}, ${hm(from)} to ${hm(to)}. Look low in the '
                  '${wind(x.azimuth)}. ${x.ease}',
                  style: T.body(15, color: c.soft),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your mosque announces the month.',
                  style: T.body(14, color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A thin crescent over the last light of the day.
class _DuskPainter extends CustomPainter {
  const _DuskPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas
      ..drawRect(
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B2658), Color(0xFF7C6C97), Color(0xFFF0B27A)],
            stops: [0, .7, 1],
          ).createShader(r),
      )
      ..save()
      ..translate(40, 56)
      ..rotate(61 * math.pi / 180)
      ..drawPath(
        Path()
          ..moveTo(0, -15)
          ..arcToPoint(const Offset(0, 15), radius: const Radius.circular(15))
          ..arcToPoint(
            const Offset(0, -15),
            radius: const Radius.circular(16.5),
            clockwise: false,
          ),
        Paint()..color = const Color(0xFFFFF6DA),
      )
      ..restore()
      ..drawPath(
        Path()
          ..moveTo(0, 92)
          ..cubicTo(20, 84, 50, 92, 84, 86)
          ..lineTo(84, 108)
          ..lineTo(0, 108)
          ..close(),
        Paint()..color = const Color(0xFF111838),
      );
  }

  @override
  bool shouldRepaint(_DuskPainter old) => false;
}

/// Sky, stars, the moon's way through the night, and the ground.
class _SkyView extends StatelessWidget {
  const _SkyView({
    required this.at,
    required this.night,
    required this.moon,
    required this.city,
  });

  final DateTime at;
  final MoonNight night;
  final MoonPosition moon;
  final City city;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return LayoutBuilder(
      builder: (_, box) {
        final view = _View(box.biggest, moon.azimuth);
        final p = view.at(moon.altitude, moon.azimuth)!;
        final y = math.min(box.maxHeight + 40, p.dy);
        final sun = Sun.position(at, city.lat, city.lon);
        // The texture stands with the pole of the sky; the shadow with the sun.
        final pole = bearing(
          moon,
          MoonPosition(city.lat.abs(), city.lat < 0 ? 180 : 0),
        );
        final phase = Moon.phase(at);
        final limb = bearing(moon, sun) - (phase < 180 ? 90 : 270);
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, .6, 1],
                    colors: c.isDay
                        ? const [
                            Color(0xFF93BEEE),
                            Color(0xFFBFDAF5),
                            Color(0xFFEDF4FC),
                          ]
                        : const [
                            Color(0xFF0B1026),
                            Color(0xFF1A2558),
                            Color(0xFF33458C),
                          ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _StarsPainter(
                  view,
                  at,
                  night,
                  city,
                  c,
                  Offset(p.dx, y),
                ),
              ),
            ),
            Positioned(
              left: p.dx - 62,
              top: y - 62,
              child: Container(
                width: 124,
                height: 124,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [c.glow, c.glow.withValues(alpha: 0)],
                    stops: const [.5, .96],
                  ),
                ),
                child: MoonDisc(
                  size: 72,
                  phase: phase,
                  tilt: city.lat < 0 ? pole + 180 : pole,
                  limb: limb,
                  shadow: c.dark.withValues(alpha: .85),
                ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(painter: _GroundPainter(view, c)),
            ),
          ],
        );
      },
    );
  }
}

/// Turns height and direction into a place on the picture. The moon's direction
/// is always in the middle, and the horizon near the foot.
class _View {
  const _View(this.size, this.middle);
  final Size size;
  final double middle;

  double get horizon => size.height * 420 / 470;

  Offset? at(double altitude, double azimuth) {
    const r = math.pi / 180;
    final d = ((azimuth - middle + 540) % 360 - 180) * r, a = altitude * r;
    final q = 1 + math.cos(a) * math.cos(d);
    if (q < .15) return null;
    final k = size.height * 460 / 470;
    return Offset(
      size.width / 2 + k * math.cos(a) * math.sin(d) / q,
      horizon - k * math.sin(a) / q,
    );
  }
}

class _StarsPainter extends CustomPainter {
  _StarsPainter(this.view, this.at, this.night, this.city, this.c, this.moon);
  final _View view;
  final DateTime at;
  final MoonNight night;
  final City city;
  final Layl c;
  final Offset moon;

  @override
  void paint(Canvas canvas, Size size) {
    final local = siderealTime(julianDay(at)) + city.lon;
    for (final (ra, dec, mag) in brightStars) {
      final h = horizon(ra, dec, local, city.lat);
      if (h.altitude < 1) continue;
      final p = view.at(h.altitude, h.azimuth);
      if (p == null || p.dx < 2 || p.dx > size.width - 2 || p.dy < 0) continue;
      if ((p - moon).distance < 44) continue;
      final (w, a) = mag < 1.3
          ? (4.2, 1.0)
          : mag < 2.6
          ? (2.8, .92)
          : (1.7, .75);
      canvas.drawCircle(p, w / 2, Paint()..color = c.star.withValues(alpha: a));
    }
    final done = Path(), ahead = Paint()..color = c.gold;
    var open = false;
    const step = Duration(minutes: 10);
    for (var t = night.start; !t.isAfter(night.end); t = t.add(step)) {
      final m = Moon.position(t, city.lat, city.lon);
      final p = view.at(m.altitude, m.azimuth);
      if (p == null || (p.dx - size.width / 2).abs() > size.width * .6) {
        open = false;
        continue;
      }
      if (t.isAfter(at)) {
        canvas.drawCircle(p, 1, ahead);
      } else if (open) {
        done.lineTo(p.dx, p.dy);
      } else {
        done.moveTo(p.dx, p.dy);
        open = true;
      }
    }
    if (open) done.lineTo(moon.dx, moon.dy);
    canvas.drawPath(
      done,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = c.gold,
    );
  }

  @override
  bool shouldRepaint(_StarsPainter old) =>
      old.at != at || old.c != c || old.view.size != view.size;
}

class _GroundPainter extends CustomPainter {
  _GroundPainter(this.view, this.c);
  final _View view;
  final Layl c;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    double x(double v) => v * w / 390;
    double y(double v) => h - (470 - v);
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, y(416))
          ..cubicTo(x(60), y(396), x(120), y(408), x(190), y(412))
          ..quadraticBezierTo(x(320), y(392), w, y(408))
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = c.hill,
      )
      ..drawPath(
        Path()
          ..moveTo(0, y(436))
          ..cubicTo(x(80), y(418), x(150), y(432), x(220), y(428))
          ..quadraticBezierTo(x(340), y(420), w, y(432))
          ..lineTo(w, h + 1)
          ..lineTo(0, h + 1)
          ..close(),
        Paint()..color = c.sheet,
      );
    const names = [
      'North', 'North-east', 'East', 'South-east', 'South', 'South-west', //
      'West', 'North-west',
    ];
    for (final (i, n) in names.indexed) {
      final p = view.at(0, i * 45);
      if (p == null || p.dx < -20 || p.dx > w + 20) continue;
      final t = TextPainter(
        text: TextSpan(
          text: n,
          style: T.body(12, color: c.muted, weight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(canvas, Offset(p.dx - t.width / 2, y(437)));
    }
  }

  @override
  bool shouldRepaint(_GroundPainter old) =>
      old.view.middle != view.middle ||
      old.view.size != view.size ||
      old.c != c;
}
