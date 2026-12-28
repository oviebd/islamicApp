import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/layl.dart';
import '../../core/widgets/arch.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/moon_disc.dart';
import '../../core/widgets/screen.dart';
import '../../data/amols.dart';
import '../../data/share_repository.dart';
import '../clock/day_cubit.dart';
import '../../l10n/l10n.dart';
import '../../l10n/content.dart';

class _Look {
  const _Look(
    this.name,
    this.top,
    this.foot,
    this.ink,
    this.line,
    this.dark,
    this.glow,
  );
  final String name;
  final Color top, foot, ink, line, dark, glow;
}

/// The stored [name] of a look, in the language of the app.
String lookName(String name) => switch (name) {
  'Night' => tr.lookNight,
  'Day' => tr.lookDay,
  _ => tr.lookDawn,
};

const _looks = [
  _Look(
    'Night',
    Color(0xFF1C2860),
    Color(0xFF0B1026),
    Color(0xFFF3F0E6),
    Color(0x4D7FA8E8),
    Color(0xFF1B2450),
    Color(0x66F6DFA4),
  ),
  _Look(
    'Day',
    Color(0xFFA6CBF1),
    Color(0xFFEDF4FC),
    Color(0xFF17204A),
    Color(0xCCFFFFFF),
    Color(0xFF33437F),
    Color(0xE6FFFFFF),
  ),
  _Look(
    'Dawn',
    Color(0xFF5B5E9C),
    Color(0xFFF0B27A),
    Color(0xFF14183A),
    Color(0x66FFFFFF),
    Color(0xFF3A3F78),
    Color(0xB3FFF0D2),
  ),
];

/// A card with the moon of that day and one line, for family and friends.
class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key, required this.id});
  final String id;

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  final _card = GlobalKey();
  int _look = 0;
  bool _busy = false;

  Future<void> _share(Amol a) async {
    setState(() => _busy = true);
    try {
      final box =
          _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final share = context.read<ShareRepository>();
      final image = await box.toImage(pixelRatio: 3.6);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await share.picture(
        data!.buffer.asUint8List(),
        name: 'sunnah-${a.id}.png',
        text: '${a.title}. ${a.sources.first.cite}',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Layl.of(context), a = amolById(widget.id);
    final v = context.watch<DayCubit>().state;
    return ScreenBody(
      bottom: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, l) in _looks.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Press(
                    key: Key('look-${l.name}'),
                    onTap: () => setState(() => _look = i),
                    label: lookName(l.name),
                    selected: i == _look,
                    excludeChild: true,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [l.top, l.foot],
                        ),
                        border: Border.all(
                          width: 3,
                          color: i == _look ? c.gold : c.sheet,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          GoldButton(context.l10n.share, onTap: _busy ? null : () => _share(a)),
        ],
      ),
      header: PageHeader(
        title: context.l10n.share,
        sub: context.l10n.shareCard,
        onBack: () => context.pop(),
      ),
      children: [
        const SizedBox(height: 28),
        Center(
          child: RepaintBoundary(
            key: _card,
            child: ShareCard(
              amol: a,
              look: _look,
              // The White Days card always shows their own moon.
              phase: a.id == 'white-days' ? 176 : v.moonPhase,
            ),
          ),
        ),
      ],
    );
  }
}

class ShareCard extends StatelessWidget {
  const ShareCard({
    super.key,
    required this.amol,
    required this.look,
    required this.phase,
  });

  final Amol amol;
  final int look;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final l = _looks[look];
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: 300,
        height: 400,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [l.top, l.foot],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _SquaresPainter(l.line)),
            ),
            Positioned(
              left: 14,
              top: 14,
              right: 14,
              bottom: 14,
              child: CustomPaint(painter: _FramePainter(l.line)),
            ),
            Positioned(
              left: 85,
              top: 52,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: l.glow, blurRadius: 40, spreadRadius: 6),
                  ],
                ),
                child: MoonDisc(
                  size: 130,
                  phase: phase,
                  shadow: l.dark.withValues(alpha: .93),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    amol.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: T.display(
                      amol.title.length > 30 ? 22 : 29,
                      color: l.ink,
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    amol.what.tx,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: T.body(15, color: l.ink),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    amol.sources.first.cite,
                    style: T.body(12, color: l.ink.withValues(alpha: .85)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    archPath(size, shoulder: 130),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color,
  );

  @override
  bool shouldRepaint(_FramePainter old) => old.color != color;
}

class _SquaresPainter extends CustomPainter {
  const _SquaresPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color;
    canvas.translate(150, 117);
    for (final a in [74.0, 90.0]) {
      for (final r in [0, 22.5, 45, 67.5]) {
        canvas
          ..save()
          ..rotate(r * math.pi / 180)
          ..drawRect(Rect.fromCircle(center: Offset.zero, radius: a), p)
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(_SquaresPainter old) => old.color != color;
}
