import 'package:equatable/equatable.dart';

import 'settings.dart';

/// One answer to a question on which the ways of praying part.
abstract interface class WayChoice implements Enum {
  String get title;

  /// Where it is told, or that this is still open.
  String get source;
}

const _open = 'A reviewer still has to give its source';

enum Reach implements WayChoice {
  shoulders('To the shoulders', 'Bukhari 735'),
  ears('To the ears', 'Muslim 391');

  const Reach(this.title, this.source);
  @override
  final String title, source;
}

enum Hands implements WayChoice {
  belowNavel('Below the navel', 'Abu Dawud 756, 758. Graded weak'),
  belowChest('Above the navel', 'Abu Dawud 757. Graders differ'),
  onChest(
    'On the chest',
    'Abu Dawud 759, told by Tawus, who did not meet the Prophet ﷺ',
  ),
  sides('At the sides', _open);

  const Hands(this.title, this.source);
  @override
  final String title, source;
}

enum Raise implements WayChoice {
  opening('Only at the opening', 'Tirmidhi 257, Abu Dawud 748. Graders differ'),
  bowing('Also before and after bowing', 'Bukhari 735, 736'),
  bowingAndThird(
    'At bowing, and on standing for the third rakah',
    'Bukhari 739',
  );

  const Raise(this.title, this.source);
  @override
  final String title, source;

  bool get atBowing => this != opening;
  bool get atThird => this == bowingAndThird;
}

enum Sitting implements WayChoice {
  onFoot('Always on the left foot', 'Bukhari 827, Muslim 498'),
  hipWhenLong(
    'On the left hip in the last sitting, when the prayer has two sittings',
    'Bukhari 828, Abu Dawud 963',
  ),
  hipAtEnd('On the left hip in every last sitting', 'Bukhari 828'),
  onHip('Always on the left hip', _open);

  const Sitting(this.title, this.source);
  @override
  final String title, source;

  /// Whether the person sits on the hip, and not on the foot.
  bool hip({required bool last, required bool twoSittings}) => switch (this) {
    onFoot => false,
    hipWhenLong => last && twoSittings,
    hipAtEnd => last,
    onHip => true,
  };
}

enum Finger implements WayChoice {
  liftAndLower('Up at “la ilaha”, down at “illa Allah”', _open),
  liftAndStay(
    'Up at “illa Allah”, and it stays up',
    '“He did not move it”: Abu Dawud 989, graded weak',
  ),
  pointAtName('Points at each “Allah”', _open),
  sideToSide(
    'Moves left and right, all through',
    '“I saw him moving it”: Nasa’i 889',
  );

  const Finger(this.title, this.source);
  @override
  final String title, source;
}

enum WayPart {
  raise('Raising the hands', Raise.values),
  reach('How high the hands go', Reach.values),
  hands('Hands while standing', Hands.values),
  sitting('Sitting', Sitting.values),
  finger('The finger in the tashahhud', Finger.values);

  const WayPart(this.title, this.choices);
  final String title;
  final List<WayChoice> choices;
}

/// How this person prays, where the ways part. What is not chosen stays open,
/// and the walk then shows every way beside the others.
class PrayerWay extends Equatable {
  const PrayerWay([this.chosen = const {}]);
  final Map<WayPart, WayChoice> chosen;

  Raise? get raise => chosen[WayPart.raise] as Raise?;
  Reach? get reach => chosen[WayPart.reach] as Reach?;
  Hands? get hands => chosen[WayPart.hands] as Hands?;
  Sitting? get sitting => chosen[WayPart.sitting] as Sitting?;
  Finger? get finger => chosen[WayPart.finger] as Finger?;

  PrayerWay choose(WayPart part, WayChoice? choice) => PrayerWay({
    for (final e in chosen.entries)
      if (e.key != part) e.key: e.value,
    part: ?choice,
  });

  Map<String, String> toJson() => {
    for (final e in chosen.entries) e.key.name: e.value.name,
  };

  factory PrayerWay.fromJson(Object? j) => PrayerWay({
    if (j is Map)
      for (final p in WayPart.values)
        p: ?p.choices.where((c) => c.name == j[p.name]).firstOrNull,
  });

  @override
  List<Object?> get props => [chosen];
}

/// The scholar who signed the way of a school. A school that is not in here is
/// never named beside a way of praying. Nobody has signed one yet.
const signedBy = <School, String>{};

/// What each school is reported to hold, for the reviewer. Read on fatwa sites
/// and NOT reviewed. The app shows a line of it only when [signedBy] has it.
const schoolWays = <School, PrayerWay>{
  School.hanafi: PrayerWay({
    WayPart.raise: Raise.opening,
    WayPart.reach: Reach.ears,
    WayPart.hands: Hands.belowNavel,
    WayPart.sitting: Sitting.onFoot,
    WayPart.finger: Finger.liftAndLower,
  }),
  School.maliki: PrayerWay({
    WayPart.raise: Raise.opening,
    WayPart.reach: Reach.shoulders,
    WayPart.hands: Hands.sides,
    WayPart.sitting: Sitting.onHip,
    WayPart.finger: Finger.sideToSide,
  }),
  School.shafii: PrayerWay({
    WayPart.raise: Raise.bowingAndThird,
    WayPart.reach: Reach.shoulders,
    WayPart.hands: Hands.belowChest,
    WayPart.sitting: Sitting.hipAtEnd,
    WayPart.finger: Finger.liftAndStay,
  }),
  School.hanbali: PrayerWay({
    WayPart.raise: Raise.bowing,
    WayPart.reach: Reach.shoulders,
    WayPart.hands: Hands.belowNavel,
    WayPart.sitting: Sitting.hipWhenLong,
    WayPart.finger: Finger.pointAtName,
  }),
};
