import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/screen.dart';
import '../../data/amols.dart';
import '../../data/day_view.dart';
import '../../data/moon.dart';
import '../../data/prayer_repository.dart';
import '../../data/settings.dart';
import '../clock/day_cubit.dart';
import '../settings/settings_bloc.dart';

/// Honest differences side by side, without picking a winner.
class SchoolsScreen extends StatefulWidget {
  const SchoolsScreen({super.key, this.amol});
  final String? amol;

  @override
  State<SchoolsScreen> createState() => _SchoolsScreenState();
}

class _SchoolsScreenState extends State<SchoolsScreen> {
  late int _topic = widget.amol == null ? 0 : 1;
  double? _minute;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    final v = context.watch<DayCubit>().state;
    final s = context.watch<SettingsBloc>().state;
    final repo = context.read<PrayerRepository>();
    final amol = amolById(widget.amol ?? 'witr');
    final d = v.today.date;
    PrayerDay raw({required bool later}) => repo.day(
      s.copyWith(laterAsr: later),
      d.year,
      d.month,
      d.day,
      adjusted: false,
    );
    final early = raw(later: false), late = raw(later: true);
    final asr = _topic == 0;

    // The shortest shadow of the day marks true noon.
    double shadow(DateTime t) => Sun.shadow(t, s.city.lat, s.city.lon);
    var noon = early.dhuhr.subtract(const Duration(minutes: 20));
    for (var i = 1; i <= 30; i++) {
      final t = early.dhuhr.subtract(Duration(minutes: 20 - i));
      if (shadow(t) < shadow(noon)) noon = t;
    }
    final span = math
        .max(60, early.maghrib.difference(noon).inMinutes - 25)
        .toDouble();
    final minute = (_minute ?? early.asr.difference(noon).inMinutes.toDouble())
        .clamp(0, span)
        .toDouble();
    final at = noon.add(Duration(minutes: minute.round()));
    final short = shadow(noon), long = shadow(at);
    final order = [
      if (s.school != School.notSure) s.school,
      for (final x in School.values)
        if (x != s.school && x != School.notSure) x,
    ];
    final long1 = '${long.toStringAsFixed(1)} times the stick';
    return ScreenBody(
      children: [
        PageHeader(
          title: 'Four schools',
          sub: asr ? '${s.city.name}, ${longDate(d)}' : amol.name,
          onBack: () => context.pop(),
        ),
        const SizedBox(height: 18),
        Segments(
          labels: ['Asr time', amol.short],
          index: _topic,
          onChanged: (i) => setState(() => _topic = i),
        ),
        const SizedBox(height: 14),
        if (asr) ...[
          Text(
            'Same prayer, two starting points. It depends on how long a shadow has grown.',
            style: T.body(15, color: c.soft),
          ),
          const SizedBox(height: 12),
          LaylCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(19),
                  ),
                  child: Semantics(
                    label: 'The shadow at ${hm(at)} is $long1.',
                    child: AspectRatio(
                      aspectRatio: 2,
                      child: CustomPaint(
                        painter: _ShadowPainter(
                          c,
                          noon: short,
                          now: long,
                          fall: minute / span,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 16, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: LaylSlider(
                          key: const Key('shadow'),
                          value: minute,
                          max: span,
                          label: '${hm(at)}, $long1',
                          onChanged: (x) => setState(() => _minute = x),
                        ),
                      ),
                      SizedBox(
                        width: 62,
                        child: Text(
                          hm(at),
                          textAlign: TextAlign.right,
                          style: T.display(22, color: c.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        for (final (i, x) in order.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          _SchoolCard(
            name: x.label,
            yours: x == s.school,
            time: !asr ? null : hm(x == School.hanafi ? late.asr : early.asr),
            line: !asr
                ? 'Waiting for a reviewer. No ruling shown yet'
                : x == School.hanafi
                ? 'Noon shadow plus twice the object'
                : 'Noon shadow plus once the object',
            on: asr && !at.isBefore(x == School.hanafi ? late.asr : early.asr),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          asr
              ? 'Calculated times. The wording still needs a reviewer’s signature.'
              : 'We would rather show nothing than guess.',
          style: T.body(13, color: c.muted),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextLink(
            'Who reviews this?',
            onTap: () => context.push('/sources'),
          ),
        ),
      ],
    );
  }
}

class _SchoolCard extends StatelessWidget {
  const _SchoolCard({
    required this.name,
    required this.yours,
    required this.line,
    required this.time,
    required this.on,
  });

  final String name, line;
  final String? time;
  final bool yours, on;

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: on ? c.cardOn : c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: on ? c.fill : c.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: name,
                    children: [
                      if (yours)
                        TextSpan(
                          text: '  Yours',
                          style: T.body(
                            12,
                            color: c.gold,
                            weight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  style: T.body(16, color: c.ink, weight: FontWeight.w600),
                ),
                const SizedBox(height: 1),
                Text(line, style: T.body(13, color: c.muted)),
              ],
            ),
          ),
          if (time != null) Text(time!, style: T.display(22, color: c.ink)),
        ],
      ),
    );
  }
}

class _ShadowPainter extends CustomPainter {
  _ShadowPainter(
    this.c, {
    required this.noon,
    required this.now,
    required this.fall,
  });
  final Layl c;

  /// Shadow lengths, in heights of the stick.
  final double noon, now;

  /// From 0 at noon to 1 before sunset.
  final double fall;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 340);
    final k = 250 / (noon + 3.4);
    double x(double shadow) => 60 + shadow * k;
    canvas
      ..drawCircle(
        Offset(60 - fall * 34, 28 + fall * 34),
        13,
        Paint()..color = const Color(0xFFF2AE2E),
      )
      ..drawRect(
        const Rect.fromLTRB(0, 132, 340, 170),
        Paint()..color = c.hill,
      );
    final end = math.min(340.0, x(now));
    canvas
      ..drawPath(
        Path()
          ..moveTo(58, 132)
          ..lineTo(end, 132)
          ..lineTo(math.min(340, end + 5), 139)
          ..lineTo(62, 139)
          ..close(),
        Paint()..color = c.star.withValues(alpha: .42),
      )
      ..drawLine(
        const Offset(60, 132),
        const Offset(60, 92),
        Paint()
          ..color = c.ink
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
    for (final n in [1, 2]) {
      final at = x(noon + n);
      final dash = Paint()
        ..color = c.gold
        ..strokeWidth = 2;
      for (var y = 106.0; y < 148; y += 8) {
        canvas.drawLine(Offset(at, y), Offset(at, math.min(148, y + 4)), dash);
      }
      final t = TextPainter(
        text: TextSpan(
          text: '+$n',
          style: T.body(12, color: c.gold, weight: FontWeight.w600, height: 1),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(canvas, Offset(at - t.width / 2, 88));
    }
  }

  @override
  bool shouldRepaint(_ShadowPainter old) =>
      old.noon != noon || old.now != now || old.fall != fall || old.c != c;
}
