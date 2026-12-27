import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/prayer_poses.dart';
import '../../data/prayer_way.dart';
import '../theme/layl.dart';

// The moving figures. A posture is a list of joints, and moving is a blend of
// two lists, so a correction is one number. No face, neither man nor woman.

const _move = 1100, _hold = 600, _word = 620;

/// Where the words of the tashahhud stand, counted from 0, in the text of Ibn
/// Mas'ud: the names of Allah, then "la ilaha", then "illa Allah".
const _allah = [1, 9, 15, 22], _no = 19, _but = 21;
const tashahhudWords = 28;

/// How long a picture moves, in milliseconds.
int poseLength(Picture p) => switch (p) {
  BodyPicture(:final poses) => (poses.length - 1) * (_move + _hold),
  FeetPicture() => _move,
  HeadPicture() => 3 * (_move + _hold),
  HandPicture() => _move + tashahhudWords * _word,
};

/// The word of the tashahhud that is said at [ms], with its fraction.
double wordAt(int ms) => (ms - _move) / _word;

/// Draws [picture] at [ms]. Without [ms] it stands still: the body shows each
/// posture beside the last, and the finger the word on which it is up.
class PosePainter extends CustomPainter {
  const PosePainter(this.picture, this.c, {this.ms, this.back});

  final Picture picture;
  final Layl c;
  final int? ms;

  /// What the picture stands on.
  final Color? back;

  static const size0 = Size(200, 170);

  static int framesOf(Picture p, {required bool still}) =>
      still && p is BodyPicture ? p.stills.length : 1;

  static int columnsOf(int frames) => frames < 4 ? frames : 3;

  /// Width by height of the whole picture.
  static double ratio(Picture p, {required bool still}) {
    final n = framesOf(p, still: still), cols = columnsOf(n);
    return size0.width * cols / (size0.height * (n / cols).ceil());
  }

  @override
  void paint(Canvas canvas, Size size) {
    final still = ms == null, n = framesOf(picture, still: still);
    final cols = columnsOf(n), k = size.width / (size0.width * cols);
    canvas.scale(k);
    for (var i = 0; i < n; i++) {
      canvas.save();
      canvas
        ..translate(size0.width * (i % cols), size0.height * (i ~/ cols))
        ..clipRect(Offset.zero & size0);
      _Draw(canvas, c, back ?? c.onCard).picture(picture, ms, i);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PosePainter old) =>
      old.ms != ms || old.picture != picture || old.c != c || old.back != back;
}

Offset _p(double x, double y) => Offset(x, y);

/// The joints of a body seen from the side, facing right. The right side of the
/// body is the near one.
class _Body {
  const _Body(this.j);

  // head, neck, hip, near knee, ankle and toe, far knee, ankle and toe, near
  // elbow and hand, far elbow and hand.
  final List<Offset> j;

  static _Body _up(Offset ne, Offset nh, Offset fe, Offset fh) => _Body([
    _p(100, 30), _p(99, 47), _p(98, 90), //
    _p(99, 121), _p(97, 152), _p(108, 154), //
    _p(101, 121), _p(99, 152), _p(110, 154), //
    ne, nh, fe, fh,
  ]);

  static final of = <Pose, _Body>{
    Pose.sides: _up(_p(97, 69), _p(100, 91), _p(102, 69), _p(105, 90)),
    Pose.belowNavel: _up(_p(88, 69), _p(110, 83), _p(92, 70), _p(109, 86)),
    Pose.belowChest: _up(_p(88, 68), _p(111, 70), _p(92, 69), _p(110, 73)),
    Pose.onChest: _up(_p(90, 69), _p(111, 57), _p(94, 70), _p(110, 60)),
    Pose.shoulders: _up(_p(107, 67), _p(113, 46), _p(111, 66), _p(117, 46)),
    Pose.ears: _up(_p(109, 62), _p(112, 34), _p(113, 62), _p(116, 34)),
    Pose.dua: _up(_p(114, 44), _p(118, 17), _p(119, 45), _p(124, 18)),
    Pose.bow: _Body([
      _p(151, 85), _p(134, 86), _p(91, 87), //
      _p(96, 119), _p(97, 152), _p(108, 154), //
      _p(98, 119), _p(99, 152), _p(110, 154), //
      _p(117, 103), _p(98, 117), _p(122, 104), _p(101, 117),
    ]),
    Pose.sujud: _Body([
      _p(139, 145), _p(124, 136), _p(84, 113), //
      _p(93, 150), _p(62, 150), _p(66, 157), //
      _p(95, 150), _p(64, 150), _p(68, 157), //
      _p(117, 142), _p(133, 155), _p(123, 140), _p(138, 155),
    ]),
    Pose.foot: _Body([
      _p(88, 75), _p(87, 92), _p(83, 136), //
      _p(117, 146), _p(80, 143), _p(84, 156), //
      _p(119, 148), _p(88, 153), _p(70, 156), //
      _p(91, 115), _p(112, 137), _p(95, 115), _p(114, 138),
    ]),
    Pose.bend: _Body([
      _p(114, 86), _p(106, 100), _p(83, 136), //
      _p(117, 146), _p(80, 143), _p(84, 156), //
      _p(119, 148), _p(88, 153), _p(70, 156), //
      _p(104, 124), _p(118, 138), _p(108, 124), _p(120, 139),
    ]),
    Pose.bendLow: _Body([
      _p(129, 106), _p(116, 114), _p(83, 136), //
      _p(117, 146), _p(80, 143), _p(84, 156), //
      _p(119, 148), _p(88, 153), _p(70, 156), //
      _p(110, 132), _p(124, 140), _p(114, 132), _p(126, 141),
    ]),
    Pose.side: _Body([
      _p(38, 145), _p(55, 147), _p(100, 148), //
      _p(134, 149), _p(163, 151), _p(175, 152), //
      _p(134, 150), _p(163, 152), _p(174, 153), //
      _p(76, 150), _p(96, 146), _p(78, 152), _p(98, 149),
    ]),
    Pose.hip: _Body([
      _p(89, 82), _p(88, 99), _p(84, 144), //
      _p(117, 148), _p(80, 144), _p(84, 156), //
      _p(118, 151), _p(100, 155), _p(116, 157), //
      _p(92, 121), _p(112, 140), _p(96, 121), _p(114, 141),
    ]),
  };

  static _Body mix(_Body a, _Body b, double t) =>
      _Body([for (final (i, o) in a.j.indexed) Offset.lerp(o, b.j[i], t)!]);
}

typedef _HandShape = ({List<Offset> m, List<Offset> b, List<Offset> th});

double _ease(double t) {
  final x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

double _mix(double a, double b, double t) => a + (b - a) * t;

class _Draw {
  _Draw(this.canvas, this.c, this.back);
  final Canvas canvas;
  final Layl c;
  final Color back;

  Color get near => c.fill;
  Color get arm => c.isDay ? const Color(0xFFB9780F) : const Color(0xFFFFF3CF);
  Color get thumb =>
      c.isDay ? const Color(0xFFCB922F) : const Color(0xFFFFE9AE);
  Color get far => Color.lerp(c.fill, back, .45)!;
  Color get cloth => Color.lerp(c.blue, back, .4)!;

  void picture(Picture p, int? ms, int frame) {
    switch (p) {
      case BodyPicture(:final poses):
        if (ms == null) return body(_Body.of[p.stills[frame]]!);
        if (poses.length == 1) return body(_Body.of[poses.first]!);
        final i = (ms ~/ (_move + _hold)).clamp(0, poses.length - 2);
        final t = _ease((ms - i * (_move + _hold)) / _move);
        body(_Body.mix(_Body.of[poses[i]]!, _Body.of[poses[i + 1]]!, t));
      case FeetPicture(:final hip):
        feet(ms == null ? 1 : _ease(ms / _move), hip: hip);
      case HandPicture(:final finger):
        hand(finger, ms == null ? _still(finger) : wordAt(ms));
      case HeadPicture():
        if (ms == null) return head(55);
        const turns = [0.0, 62.0, 0.0, -62.0];
        final i = (ms ~/ (_move + _hold)).clamp(0, 2);
        final t = _ease((ms - i * (_move + _hold)) / _move);
        head(_mix(turns[i], turns[i + 1], t));
    }
  }

  static double _still(Finger f) => switch (f) {
    Finger.liftAndLower => _no + 1,
    Finger.liftAndStay || Finger.pointAtName => _but + 1.0,
    Finger.sideToSide => .6,
  };

  void limb(Color color, double w, List<Offset> p) {
    final path = Path()..moveTo(p.first.dx, p.first.dy);
    for (final o in p.skip(1)) {
      path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void edged(Color color, double w, List<Offset> p) {
    limb(back, w + 3, p);
    limb(color, w, p);
  }

  void shape(Path path, Color color, {double edge = 0}) {
    canvas.drawPath(path, Paint()..color = color);
    if (edge > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = back
          ..style = PaintingStyle.stroke
          ..strokeWidth = edge,
      );
    }
  }

  void floor() => canvas.drawRRect(
    RRect.fromLTRBR(20, 159, 180, 163, const Radius.circular(2)),
    Paint()..color = c.ring.withValues(alpha: .7),
  );

  void body(_Body b) {
    final [h, k, p, nk, na, nt, fk, fa, ft, ne, nh, fe, fh] = b.j;
    Offset on(double t) => Offset.lerp(k, p, t)!;
    floor();
    limb(far, 8, [k, fe, fh]);
    limb(far, 12, [p, fk, fa]);
    limb(c.blue, 6, [fa, ft]);
    limb(near, 19, [on(.18), p]);
    limb(near, 13, [p, nk, na]);
    limb(near, 6, [na, nt]);
    limb(near, 8, [k, on(.1)]);
    canvas.drawCircle(h, 11, Paint()..color = near);
    edged(arm, 8, [on(.15), ne, nh]);
  }

  // From behind, so the right foot is on the right.
  void feet(double t, {required bool hip}) {
    floor();
    final x = _mix(100, hip ? 84 : 96, t), y = _mix(84, hip ? 132 : 112, t);
    final l = Offset(_mix(72, hip ? 158 : 98, t), _mix(133, 150, t));
    final rot = _mix(0, -90, t);
    limb(Color.lerp(c.blue, back, .25)!, 15, [
      _p(x + 16, y + 14),
      l + _p(rot < -45 ? -18 : 0, -4),
    ]);
    _sole(l + _p(0, 9 * math.sin(rot * math.pi / 90)), rot, c.blue, left: true);
    shape(
      Path()
        ..moveTo(x - 27, y - 92)
        ..lineTo(x - 45, y + 16)
        ..quadraticBezierTo(x - 47, y + 26, x - 36, y + 26)
        ..lineTo(x + 36, y + 26)
        ..quadraticBezierTo(x + 47, y + 26, x + 45, y + 16)
        ..lineTo(x + 27, y - 92)
        ..close(),
      cloth,
      edge: 2.5,
    );
    limb(Color.lerp(cloth, back, .4)!, 2.5, [
      _p(x - 41, y + 17),
      _p(x + 41, y + 17),
    ]);
    _sole(_p(_mix(128, hip ? 138 : 140, t), 133), 0, near);
  }

  // The big toe is on the inner side.
  void _sole(Offset at, double rot, Color color, {bool left = false}) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(rot * math.pi / 180)
      ..scale(left ? -1 : 1, 1);
    shape(
      Path()
        ..moveTo(-7, -23)
        ..cubicTo(-11, -12, -10, -4, -10, 8)
        ..cubicTo(-10, 20, -6, 24, 1, 24)
        ..cubicTo(9, 24, 12, 18, 11, 8)
        ..cubicTo(10, -2, 9, -12, 7, -22)
        ..cubicTo(4, -28, -4, -28, -7, -23)
        ..close(),
      color,
      edge: 2.5,
    );
    for (final (i, x) in const [-7.0, -2.5, 2.0, 6.3, 10.0].indexed) {
      shape(
        Path()..addOval(
          Rect.fromCircle(
            center: _p(x, 23 - i * i * .35),
            radius: 3.4 - i * .3,
          ),
        ),
        color,
        edge: 1.2,
      );
    }
    canvas.restore();
  }

  static final _HandShape _open = (
    m: [_p(98, 107), _p(76, 112), _p(56, 121)],
    b: [_p(102, 112), _p(82, 119), _p(64, 126)],
    th: [_p(128, 122), _p(104, 131), _p(86, 135)],
  );
  static final _HandShape _ring = (
    m: [_p(98, 107), _p(74, 110), _p(80, 130)],
    b: [_p(103, 117), _p(88, 125), _p(104, 130)],
    th: [_p(128, 122), _p(104, 133), _p(83, 132)],
  );
  static final _HandShape _fist = (
    m: [_p(98, 109), _p(82, 118), _p(98, 128)],
    b: [_p(104, 118), _p(92, 127), _p(108, 131)],
    th: [_p(128, 120), _p(108, 119), _p(88, 117)],
  );

  void hand(Finger way, double w) {
    // Up from one word to another, 0 to 1.
    double at(num from, num to) =>
        _ease((w - from + .35) / .7) * (1 - _ease((w - to + .35) / .7));
    double lift(double t) => _mix(-16, 26, t);
    switch (way) {
      case Finger.sideToSide:
        _handTop(_ease(w + 1), w < 0 ? 0 : 11 * math.sin(w * 2.6));
      case Finger.liftAndLower:
        _handSide(_ring, at(_no - 1, 99), lift(at(_no, _but)));
      case Finger.liftAndStay:
        _handSide(_fist, _ease(w + 1), lift(at(_but, 99)));
      case Finger.pointAtName:
        final up = [for (final i in _allah) at(i, i + 1)].reduce(math.max);
        _handSide(_ring, _ease(w + 1), lift(up));
    }
  }

  /// On the thigh, seen from the thumb side, so the fingers point left.
  void _handSide(_HandShape to, double shut, double degrees) {
    List<Offset> mix(List<Offset> a, List<Offset> b) => [
      for (final (i, o) in a.indexed) Offset.lerp(o, b[i], shut)!,
    ];
    final r = degrees * math.pi / 180;
    final k = _p(99, 103);
    final j = k - _p(25 * math.cos(r), 25 * math.sin(r));
    final e = j - _p(23 * math.cos(r - .06), 23 * math.sin(r - .06));
    shape(
      Path()
        ..moveTo(200, 134)
        ..lineTo(40, 134)
        ..cubicTo(16, 134, 10, 150, 14, 170)
        ..lineTo(200, 170)
        ..close(),
      cloth,
    );
    edged(Color.lerp(near, back, .3)!, 12, mix(_open.b, to.b));
    edged(near, 12, mix(_open.m, to.m));
    limb(arm, 27, [_p(196, 96), _p(150, 108)]);
    limb(arm, 33, [_p(146, 110), _p(116, 113)]);
    edged(arm, 11.5, [k, j, e]);
    limb(arm, 16, [_p(112, 106), k]);
    edged(thumb, 12, mix(_open.th, to.th));
  }

  /// Seen from above, fingers away from the person, the thumb on the left.
  void _handTop(double shut, double degrees) {
    final r = degrees * math.pi / 180, k = _p(80, 94);
    shape(
      Path()
        ..moveTo(44, 170)
        ..lineTo(44, 52)
        ..cubicTo(44, 24, 156, 24, 156, 52)
        ..lineTo(156, 170)
        ..close(),
      cloth,
    );
    for (final (x, y, l) in const [
      (96.0, 90.0, 54.0),
      (111.0, 92.0, 48.0),
      (125.0, 97.0, 38.0),
    ]) {
      edged(near, 13, [_p(x, y), _p(x, y - _mix(l, 13, shut))]);
    }
    limb(arm, 28, [_p(106, 176), _p(103, 150)]);
    limb(arm, 50, [_p(101, 118), _p(103, 124)]);
    edged(arm, 13, [k, k + _p(50 * math.sin(r), -50 * math.cos(r))]);
    limb(arm, 16, [_p(86, 104), k]);
    edged(thumb, 13, [_p(78, 128), _p(62, 112), _p(54, 96)]);
  }

  /// From above, facing up.
  void head(double turn) {
    canvas.drawOval(
      Rect.fromCenter(center: _p(100, 108), width: 124, height: 48),
      Paint()..color = near,
    );
    canvas
      ..save()
      ..translate(100, 96)
      ..rotate(turn * math.pi / 180)
      ..translate(-100, -96);
    shape(
      Path()
        ..moveTo(88, 64)
        ..lineTo(100, 40)
        ..lineTo(112, 64)
        ..close(),
      c.blue,
    );
    shape(
      Path()..addOval(Rect.fromCircle(center: _p(100, 92), radius: 29)),
      arm,
      edge: 3,
    );
    canvas.restore();
  }
}
