import 'prayer_way.dart';
import '../l10n/l10n.dart';
import '../l10n/content.dart';

/// A posture of the whole body, seen from the side.
enum Pose {
  sides('standing straight, arms at the sides'),
  belowNavel('standing, right hand over the left below the navel'),
  belowChest('standing, right hand over the left above the navel'),
  onChest('standing, right hand over the left on the chest'),
  shoulders('hands raised to the shoulders'),
  ears('hands raised to the ears'),
  dua('standing with the hands raised high in dua'),
  bow('bowing, hands on the knees, back straight'),
  sujud(
    'prostrating, with the forehead, hands, knees and toes on the ground and '
    'the elbows up',
  ),
  foot('sitting on the left foot'),
  hip('sitting on the left hip'),
  bend('sitting and bending forward'),
  bendLow('sitting and bending forward, lower than before'),
  side('lying on the side');

  const Pose(this.says);

  /// What a screen reader says.
  final String says;
}

/// What the figure does on one page of a walk. [none] has no picture: either
/// nothing moves, or a reviewer must first say what the hands do.
enum Play {
  none,
  takbir,
  standing,
  bow,
  rise,
  prostrate,
  sitBetween,
  prostrateAgain,
  rakah,
  restOfRakah,
  standForThird,
  firstSitting,
  lastSitting,
  salam,
  riseAgain,
  bowAgain,
  rakahOfTwoBowings,
  prostrateOnce,
  duaForRain,
  sitToPray,
  bendSitting,
  lieDown,
}

sealed class Picture {
  const Picture();
  String get says;
}

/// The body, going through [poses].
class BodyPicture extends Picture {
  const BodyPicture(this.poses);
  final List<Pose> poses;

  @override
  String get says =>
      tr.figureSays(stills.map((p) => p.says.tx).reduce(tr.thenJoin));

  /// Each posture once, without the times it waits in one.
  List<Pose> get stills => [
    for (final (i, p) in poses.indexed)
      if (i == 0 || p != poses[i - 1]) p,
  ];
}

/// Both feet, seen from behind.
class FeetPicture extends Picture {
  const FeetPicture({required this.hip});
  final bool hip;

  @override
  String get says =>
      (hip
              ? 'The feet from behind. The left foot comes out to the right, the '
                    'right foot stands upright, and the person sits on the ground'
              : 'The feet from behind. The left foot lies flat with the person sitting '
                    'on it, and the right foot stands upright')
          .tx;
}

/// The right hand on the thigh during the tashahhud.
class HandPicture extends Picture {
  const HandPicture(this.finger);
  final Finger finger;

  @override
  String get says => tr.rightHand(finger.title.tx);
}

/// The head from above, turning to the right and then to the left.
class HeadPicture extends Picture {
  const HeadPicture();

  @override
  String get says => 'The head from above, turning right, then left'.tx;
}

/// A picture with what stands under it.
typedef Shown = ({Picture picture, String title, String source});

class PoseSet {
  const PoseSet(
    this.views, {
    this.note = '',
    this.choice = false,
    this.women = false,
  });

  /// What can be looked at, by name. Where a way is not chosen, a view holds
  /// one picture for each.
  final Map<String, List<Shown>> views;

  /// What the picture leaves open.
  final String note;

  /// Whether the person's own way changes it.
  final bool choice;

  /// Whether scholars describe the posture differently for women.
  final bool women;
}

const _ask = 'Raising the hands here is left open. Ask your teacher.';

Shown _body(List<Pose> poses, [String title = '', String source = '']) =>
    (picture: BodyPicture(poses), title: title, source: source);

Pose _handsAt(Hands h) => switch (h) {
  Hands.belowNavel => Pose.belowNavel,
  Hands.belowChest => Pose.belowChest,
  Hands.onChest => Pose.onChest,
  Hands.sides => Pose.sides,
};

Pose _raised(Reach r) => r == Reach.ears ? Pose.ears : Pose.shoulders;

/// The pictures for [play], or null when it has none. [twoSittings] is whether
/// the prayer has a first sitting as well as a last one, null when that is open.
PoseSet? posesFor(Play play, PrayerWay way, {required bool? twoSittings}) {
  final up = _raised(way.reach ?? Reach.shoulders);
  final stand = _handsAt(way.hands ?? Hands.belowChest);
  final oneOfFour = way.hands == null
      ? 'The hands are shown in one of four places.'
      : '';

  // Both ways beside each other when the person has not chosen.
  List<Shown> raising(
    List<Pose> Function(bool) poses, {
    bool Function(Raise) of = _atBowing,
    String source = 'Bukhari 735, 736',
  }) => [
    if (way.raise case final r?)
      _body(
        poses(of(r)),
        of(r) ? 'Hands raised' : 'Hands not raised here',
        of(r) ? source : '',
      )
    else ...[
      _body(poses(true), 'Hands raised', source),
      _body(
        // It waits while the other one raises the hands, so both keep time.
        [
          for (final (i, p) in poses(true).indexed)
            p == up ? poses(true)[i - 1] : p,
        ],
        'Not raised here',
        Raise.opening.source,
      ),
    ],
  ];

  List<Pose> rest(bool raise) => [
    if (raise) up,
    Pose.bow,
    if (raise) up,
    Pose.sides,
    Pose.sujud,
    Pose.foot,
    Pose.sujud,
  ];

  PoseSet sitting({required bool last}) {
    final open =
        twoSittings == null && last && way.sitting == Sitting.hipWhenLong;
    final sit = open
        ? null
        : way.sitting?.hip(last: last, twoSittings: twoSittings ?? false);
    List<Shown> both(Picture Function(bool) of) => [
      for (final hip in sit == null ? const [false, true] : [sit])
        (
          picture: of(hip),
          title: hip ? 'On the left hip' : 'On the left foot',
          // The hadiths have the hip in the last sitting only.
          source: !hip
              ? Sitting.onFoot.source
              : last
              ? Sitting.hipWhenLong.source
              : Sitting.onHip.source,
        ),
    ];
    return PoseSet(
      {
        'Body': both(
          (h) => BodyPicture([Pose.sujud, h ? Pose.hip : Pose.foot]),
        ),
        'Feet': both((h) => FeetPicture(hip: h)),
        'Right hand': [
          for (final f in way.finger == null ? Finger.values : [way.finger!])
            (picture: HandPicture(f), title: f.title, source: f.source),
        ],
      },
      choice: true,
      women: true,
    );
  }

  return switch (play) {
    Play.none => null,
    Play.takbir => PoseSet({
      '': [
        for (final r in way.reach == null ? Reach.values : [way.reach!])
          _body([Pose.sides, _raised(r)], r.title, r.source),
      ],
    }, choice: true),
    Play.standing => PoseSet({
      '': [
        for (final h in way.hands == null ? Hands.values : [way.hands!])
          _body([Pose.sides, _handsAt(h)], h.title, h.source),
      ],
    }, choice: true),
    Play.bow => PoseSet(
      {
        '': raising((r) => [stand, if (r) up, Pose.bow]),
      },
      note: oneOfFour,
      choice: true,
      women: true,
    ),
    Play.rise => PoseSet({
      '': raising((r) => [Pose.bow, if (r) up, Pose.sides]),
    }, choice: true),
    Play.prostrate => PoseSet({
      '': [
        _body([Pose.sides, Pose.sujud]),
      ],
    }, women: true),
    Play.sitBetween => PoseSet(
      {
        '': [
          _body([Pose.sujud, Pose.foot]),
        ],
      },
      note: 'One way to sit here. Ask your teacher for yours.',
      women: true,
    ),
    Play.prostrateAgain => PoseSet({
      '': [
        _body([Pose.foot, Pose.sujud]),
      ],
    }, women: true),
    Play.rakah => PoseSet(
      {
        '': raising((r) => [Pose.sujud, stand, ...rest(r)]),
      },
      note: oneOfFour,
      choice: true,
    ),
    Play.restOfRakah => PoseSet(
      {
        '': raising((r) => [stand, ...rest(r)]),
      },
      note: oneOfFour,
      choice: true,
    ),
    Play.standForThird => PoseSet(
      {
        '': raising(
          (r) => [Pose.foot, if (r) up, stand],
          of: (r) => r.atThird,
          source: Raise.bowingAndThird.source,
        ),
      },
      note: oneOfFour,
      choice: true,
    ),
    Play.firstSitting => sitting(last: false),
    Play.lastSitting => sitting(last: true),
    Play.salam => const PoseSet({
      '': [
        (
          picture: HeadPicture(),
          title: 'The head, from above',
          source: 'The tip shows where the face points',
        ),
      ],
    }),
    Play.riseAgain => PoseSet({
      '': [
        _body([Pose.bow, stand]),
      ],
    }, note: [_ask.tx, if (oneOfFour.isNotEmpty) oneOfFour.tx].join(' ')),
    Play.bowAgain => PoseSet({
      '': [
        _body([stand, Pose.bow]),
      ],
    }, note: [_ask.tx, if (oneOfFour.isNotEmpty) oneOfFour.tx].join(' ')),
    Play.rakahOfTwoBowings => PoseSet({
      '': [
        _body([
          Pose.sujud, stand, Pose.bow, stand, Pose.bow, Pose.sides, //
          Pose.sujud, Pose.foot, Pose.sujud,
        ]),
      ],
    }, note: [_ask.tx, if (oneOfFour.isNotEmpty) oneOfFour.tx].join(' ')),
    Play.prostrateOnce => PoseSet({
      '': [
        _body([Pose.sujud]),
      ],
    }, women: true),
    Play.sitToPray => PoseSet({
      '': [
        _body([Pose.foot]),
      ],
    }, note: 'One way to sit. Sit as you are able.'),
    Play.bendSitting => PoseSet({
      '': [
        _body([Pose.foot, Pose.bend, Pose.bendLow]),
      ],
    }),
    Play.lieDown => PoseSet({
      '': [
        _body([Pose.side]),
      ],
    }, note: 'How to lie is left open. Ask your teacher.'),
    Play.duaForRain => PoseSet({
      '': [
        _body([Pose.sides, Pose.dua]),
      ],
    }),
  };
}

bool _atBowing(Raise r) => r.atBowing;

/// The pictures to choose from for one question.
List<(WayChoice, Shown)> picturesOf(WayPart part) => [
  for (final c in part.choices)
    (
      c,
      (
        picture: switch (c) {
          final Reach r => BodyPicture([Pose.sides, _raised(r)]),
          final Hands h => BodyPicture([Pose.sides, _handsAt(h)]),
          final Raise r => BodyPicture(switch (r) {
            Raise.opening => const [Pose.sides, Pose.bow, Pose.sides],
            Raise.bowing => const [Pose.shoulders, Pose.bow, Pose.shoulders],
            Raise.bowingAndThird => const [
              Pose.foot, Pose.shoulders, Pose.sides, //
            ],
          }),
          final Sitting s => FeetPicture(hip: s != Sitting.onFoot),
          final Finger f => HandPicture(f),
          _ => const HeadPicture(),
        },
        title: c.title,
        source: c.source,
      ),
    ),
];
