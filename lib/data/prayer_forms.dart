import 'prayer_poses.dart';

export 'prayer_poses.dart' show Play;

// Every prayer is a form: the same moves in another order. A move is written
// once, so a correction to it reaches every prayer. No scholar has reviewed them.

/// One page of the walk through a prayer.
class PrayerStep {
  const PrayerStep(
    this.name,
    this.act,
    this.source, {
    this.words = const [],
    this.differ = '',
    this.only = false,
    this.play = Play.none,
  });

  final String name, act, source;

  /// Ids of what is said, the usual words first.
  final List<String> words;

  /// What the schools differ on here.
  final String differ;

  /// It belongs to this prayer alone, and not to an everyday one.
  final bool only;

  /// What the moving figure shows.
  final Play play;
}

/// The moves that prayers share.
abstract final class Moves {
  static const beforeStart = PrayerStep(
    'Before you start',
    'Make wudu, face the qibla (the direction of the Kaaba), and intend in your heart the prayer you are about to pray.',
    'Bukhari 6251, Bukhari 1',
  );

  static const takbir = PrayerStep(
    'Takbir',
    'Stand. Raise both hands to the shoulders or the ears and say Allahu akbar.',
    'Bukhari 735, Muslim 401',
    play: Play.takbir,
  );

  static const openingDua = PrayerStep(
    'Opening dua',
    'Put the right hand over the left. Say one of these quietly.',
    'Bukhari 740, Bukhari 744',
    words: ['p-open', 'p-open-2'],
    differ: 'where the hands rest',
    play: Play.standing,
  );

  static const fatiha = PrayerStep(
    'Al-Fatiha',
    'Recite al-Fatiha, then Amin. Then recite another surah.',
    'Bukhari 756, Bukhari 780, Bukhari 776',
    words: ['q-fatiha'],
    differ: 'Bismillah and Amin aloud, and reciting behind an imam',
    play: Play.standing,
  );

  static const bowing = PrayerStep(
    'Bowing',
    'Say Allahu akbar and bow. Put your hands on your knees, keep your back straight, and stay until your body is still.',
    'Bukhari 789, Bukhari 828',
    words: ['p-ruku', 'p-ruku-2'],
    differ: 'raising the hands before and after bowing',
    play: Play.bow,
  );

  static const standingUp = PrayerStep(
    'Standing up',
    'Say the first words as you rise from bowing. When you are standing straight, say the words of praise.',
    'Bukhari 795',
    words: ['p-rise', 'p-rise-2', 'p-rise-3'],
    play: Play.rise,
  );

  static const prostration = PrayerStep(
    'Prostration',
    'Say Allahu akbar and go down on seven parts: forehead with nose, both '
        'hands, both knees and the toes of both feet. Keep the forearms off '
        'the ground. You are closest to your Lord here, so make dua.',
    'Bukhari 789, Bukhari 812, Bukhari 828, Muslim 482',
    words: ['p-sujud', 'p-sujud-2'],
    play: Play.prostrate,
  );

  static const sittingBetween = PrayerStep(
    'Sitting between',
    'Say Allahu akbar, sit up, and stay sitting until your body is still.',
    'Bukhari 789, Bukhari 6251',
    words: ['p-between', 'p-between-2'],
    differ: 'how to sit',
    play: Play.sitBetween,
  );

  static const prostrateAgain = PrayerStep(
    'Prostrate again',
    'Prostrate a second time, in the same way. This completes one rakah.',
    'Bukhari 6251',
    words: ['p-sujud'],
    play: Play.prostrateAgain,
  );

  static const secondRakah = PrayerStep(
    'Second rakah',
    'Stand up and do the same again, from al-Fatiha with another surah to the '
        'second prostration.',
    'Bukhari 6251, Bukhari 776',
    play: Play.rakah,
  );

  static const restOfRakah = PrayerStep(
    'The rest of the rakah',
    'Bow, stand up straight, prostrate, sit and prostrate again, as in the '
        'first rakah.',
    'Bukhari 6251',
    play: Play.restOfRakah,
  );

  static const firstSitting = PrayerStep(
    'First sitting',
    'After two rakahs, sit and say the tashahhud. Then stand up.',
    'Bukhari 1202',
    words: ['p-tashahhud', 'p-tashahhud-2'],
    differ: 'which of the two is said, and how to sit',
    play: Play.firstSitting,
  );

  static const thirdRakah = PrayerStep(
    'Third rakah',
    'Recite only al-Fatiha. The rest is the same as before.',
    'Bukhari 776',
    play: Play.standForThird,
  );

  static const thirdAndFourth = PrayerStep(
    'Third and fourth rakah',
    'Recite only al-Fatiha. The rest is the same as before.',
    'Bukhari 776',
    play: Play.standForThird,
  );

  static const lastSitting = PrayerStep(
    'Last sitting',
    'Sit and say the tashahhud, then salawat on the Prophet ﷺ. Then ask Allah for protection and make dua.',
    'Bukhari 1202, Bukhari 3370, Muslim 588',
    words: [
      'p-tashahhud',
      'p-tashahhud-2',
      'p-salawat',
      'p-refuge',
      'p-last', //
    ],
    differ: 'which tashahhud is said, and how to sit',
    play: Play.lastSitting,
  );

  static const salam = PrayerStep(
    'Salam',
    'Turn your face to the right and say it, then to the left.',
    'Abu Dawud 996, Muslim 582',
    words: ['p-salam'],
    play: Play.salam,
  );
}

/// What a prayer is made of, in the order it is prayed.
class PrayerForm {
  const PrayerForm({
    required this.count,
    this.before = opening,
    required this.rakahs,
    this.after = ending,
  });

  /// How many rakahs it has, 0 when it has none. [rakahs] can hold fewer
  /// entries, as when the third and the fourth are one step.
  final int count;

  final List<PrayerStep> before, after;

  /// The moves of each rakah. The sitting after a rakah belongs to it.
  final List<List<PrayerStep>> rakahs;

  static const opening = [Moves.beforeStart, Moves.takbir, Moves.openingDua];
  static const ending = [Moves.lastSitting, Moves.salam];

  /// One rakah from al-Fatiha to the second prostration.
  static const rakah = [
    Moves.fatiha,
    Moves.bowing,
    Moves.standingUp,
    Moves.prostration,
    Moves.sittingBetween,
    Moves.prostrateAgain,
  ];

  /// The same rakah without its recitation.
  static const afterReciting = [
    Moves.bowing,
    Moves.standingUp,
    Moves.prostration,
    Moves.sittingBetween,
    Moves.prostrateAgain,
  ];

  static const two = PrayerForm(
    count: 2,
    rakahs: [
      rakah,
      [Moves.secondRakah],
    ],
  );

  static const three = PrayerForm(
    count: 3,
    rakahs: [
      rakah,
      [Moves.secondRakah, Moves.firstSitting],
      [Moves.thirdRakah],
    ],
  );

  static const four = PrayerForm(
    count: 4,
    rakahs: [
      rakah,
      [Moves.secondRakah, Moves.firstSitting],
      [Moves.thirdAndFourth],
    ],
  );

  /// The walk through it, one move on each page.
  List<PrayerStep> get steps => [
    ...before,
    for (final r in rakahs) ...r,
    ...after,
  ];

  /// Whether it has a first sitting as well as a last one. Null in witr, where
  /// that depends on how the person prays it.
  bool? get twoSittings => count == 1 ? null : count > 2;

  /// The rakah that the page [at] of [steps] belongs to, from 1. Null before the
  /// first, after the last, and where there are none.
  int? rakahAt(int at) {
    var end = before.length;
    if (at < end) return null;
    for (final (i, r) in rakahs.indexed) {
      if (at < (end += r.length)) return i + 1;
    }
    return null;
  }

  static const eid = PrayerForm(
    count: 2,
    before: [
      PrayerStep(
        'Before you start',
        'Make wudu and face the qibla. There is no adhan and no iqamah.',
        'Bukhari 6251, Muslim 885',
      ),
      Moves.takbir,
      Moves.openingDua,
    ],
    rakahs: [
      [
        PrayerStep(
          'Extra takbirs',
          'Before reciting, say the extra takbirs with your imam. One hadith '
              'has seven here.',
          'Abu Dawud 1149, Tirmidhi 536',
          differ: _takbirs,
          only: true,
        ),
        PrayerStep(
          'Al-Fatiha',
          'Recite al-Fatiha, then Amin. Then another surah: the Prophet ﷺ '
              'recited Qaf, or al-A’la.',
          'Bukhari 756, Bukhari 780, Muslim 891, Muslim 878',
          words: ['q-fatiha'],
          play: Play.standing,
        ),
        ...afterReciting,
      ],
      [
        PrayerStep(
          'Extra takbirs again',
          'Stand up for the second rakah and say the extra takbirs with your '
              'imam. The same hadith has five here, before reciting.',
          'Abu Dawud 1149, Tirmidhi 536',
          differ: _takbirs,
          only: true,
        ),
        PrayerStep(
          'Al-Fatiha again',
          'Recite al-Fatiha, then another surah: the Prophet ﷺ recited '
              'al-Qamar, or al-Ghashiyah.',
          'Bukhari 756, Muslim 891, Muslim 878',
          words: ['q-fatiha'],
          play: Play.standing,
        ),
        Moves.restOfRakah,
      ],
    ],
    after: [
      ...ending,
      PrayerStep(
        'The khutbah',
        'Stay seated and listen. It comes after the prayer.',
        'Bukhari 956, Bukhari 963',
        only: true,
      ),
    ],
  );

  static const _takbirs =
      'the number of these takbirs, and whether they come before the '
      'recitation in the second rakah. Follow your imam';

  static const janazah = PrayerForm(
    count: 0,
    rakahs: [],
    before: [
      PrayerStep(
        'Stand in rows',
        'Make wudu, face the qibla and stand in rows behind the imam. He '
            'stands by the head of a man, and by the middle of a woman.',
        'Quran 5:6, Bukhari 1318, Tirmidhi 1034',
      ),
      ..._fourTakbirs,
    ],
    after: _endOfJanazah,
  );

  /// For someone who died elsewhere. Nobody lies before the imam.
  static const absent = PrayerForm(
    count: 0,
    rakahs: [],
    before: [
      PrayerStep(
        'Stand in rows',
        'Make wudu, face the qibla and stand in rows behind the imam, as for someone who is there.',
        'Quran 5:6, Bukhari 1318, Tirmidhi 1039',
        differ: 'whether this prayer is prayed, and for whom. Ask your imam',
      ),
      ..._fourTakbirs,
    ],
    after: _endOfJanazah,
  );

  static const _fourTakbirs = [
    PrayerStep(
      'First takbir',
      'Raise your hands and say Allahu akbar. Put the right hand over the '
          'left.',
      'Tirmidhi 1077, graders differ',
      play: Play.takbir,
    ),
    PrayerStep(
      'Al-Fatiha',
      'Recite it quietly.',
      'Nasa’i 1989, Bukhari 1335',
      words: ['q-fatiha'],
      differ: 'al-Fatiha or the opening praise here',
      play: Play.standing,
    ),
    PrayerStep(
      'Three more takbirs',
      'Say Allahu akbar three more times. With them come the salawat on the '
          'Prophet ﷺ and a sincere dua for the person who died.',
      'Nasa’i 1989, Abu Dawud 3199, Muslim 963, Bayhaqi 6962',
      words: ['p-salawat', 'p-janazah', 'p-janazah-2'],
      differ:
          'what is said after which takbir, and raising the hands. Follow '
          'your imam',
      only: true,
    ),
  ];

  static const _endOfJanazah = [
    PrayerStep(
      'A short pause',
      'After the fourth takbir, pause for a moment.',
      'Ibn Majah 1503, graders differ',
      only: true,
    ),
    PrayerStep(
      'Salam',
      'End with the salam.',
      'Nasa’i 1989',
      words: ['p-salam'],
      differ: 'one salam or two. Follow your imam',
    ),
  ];

  static const eclipse = PrayerForm(
    count: 2,
    before: [
      PrayerStep(
        'Before you start',
        'Make wudu and face the qibla. It is prayed together, with the call '
            '“Prayer in congregation”.',
        'Bukhari 6251, Bukhari 1065',
      ),
      Moves.takbir,
      Moves.openingDua,
    ],
    rakahs: [
      [
        PrayerStep(
          'A long recitation',
          'Recite al-Fatiha, then recite the Quran for a long time.',
          'Bukhari 756, Bukhari 1046, Bukhari 1052',
          words: ['q-fatiha'],
          differ: 'reciting it aloud or quietly',
          only: true,
          play: Play.standing,
        ),
        PrayerStep(
          'A long bowing',
          'Say Allahu akbar and bow for a long time.',
          'Bukhari 1046, Bukhari 1052',
          words: ['p-ruku', 'p-ruku-2'],
          only: true,
          play: Play.bow,
        ),
        PrayerStep(
          'Stand and recite again',
          'Say these words as you rise. Do not prostrate yet. Recite again, '
              'shorter than before.',
          'Bukhari 1046, Bukhari 1052',
          words: ['p-rise'],
          differ: _bowings,
          only: true,
          play: Play.riseAgain,
        ),
        PrayerStep(
          'Bow a second time',
          'Say Allahu akbar and bow again, shorter than the first time.',
          'Bukhari 1046, Bukhari 1052',
          words: ['p-ruku', 'p-ruku-2'],
          differ: _bowings,
          only: true,
          play: Play.bowAgain,
        ),
        Moves.standingUp,
        Moves.prostration,
        Moves.sittingBetween,
        Moves.prostrateAgain,
      ],
      [
        PrayerStep(
          'Second rakah',
          'Do the same again: recite, bow, recite, bow, then prostrate twice. '
              'Each standing and bowing is shorter than before.',
          'Bukhari 1046, Bukhari 1052',
          differ: _bowings,
          only: true,
          play: Play.rakahOfTwoBowings,
        ),
      ],
    ],
    after: [
      ...ending,
      PrayerStep(
        'After the prayer',
        'Remember Allah, make dua and ask Him for forgiveness.',
        'Bukhari 1059',
        only: true,
      ),
    ],
  );

  static const _bowings = 'bowing once or twice in each rakah';

  static const rain = PrayerForm(
    count: 2,
    before: [
      PrayerStep(
        'Go out humbly',
        'Make wudu. Go to the place of prayer in simple clothes, humble before '
            'Allah.',
        'Bukhari 6251, Abu Dawud 1165, Tirmidhi 558',
        only: true,
      ),
      PrayerStep(
        'Ask for rain',
        'Face the qibla, raise the hands high and ask Allah for rain.',
        'Bukhari 1025, Bukhari 1031',
        words: ['p-rain'],
        differ: 'whether this dua comes before the prayer or after it',
        only: true,
        play: Play.duaForRain,
      ),
      PrayerStep(
        'Turn the cloak',
        'Put the right side of the cloak on the left.',
        'Bukhari 1025, Bukhari 1027',
        only: true,
      ),
      PrayerStep(
        'Then two rakahs',
        'There is no adhan and no iqamah. The recitation is aloud.',
        'Bukhari 1022, Bukhari 1024',
        differ:
            'extra takbirs as in Eid, the khutbah, and praying it in '
            'congregation. Follow your imam',
      ),
      Moves.takbir,
      Moves.openingDua,
    ],
    rakahs: [
      rakah,
      [Moves.secondRakah],
    ],
  );

  static const istikhara = PrayerForm(
    count: 2,
    rakahs: [
      rakah,
      [Moves.secondRakah],
    ],
    after: [
      ...ending,
      PrayerStep(
        'The dua',
        'Say it after the prayer, and name your matter where it says “this '
            'matter”.',
        'Bukhari 1166, Bukhari 6382',
        words: ['p-istikhara'],
        only: true,
      ),
    ],
  );

  static const repentance = PrayerForm(
    count: 2,
    rakahs: [
      rakah,
      [Moves.secondRakah],
    ],
    after: [
      ...ending,
      PrayerStep(
        'Ask for forgiveness',
        'Ask Allah to forgive you.',
        'Abu Dawud 1521',
        only: true,
      ),
    ],
  );

  static const journey = PrayerForm(
    count: 2,
    before: [
      PrayerStep(
        'Before you start',
        'Make wudu, face the qibla, and know in your heart which prayer you '
            'pray. Dhuhr, Asr and Isha have two rakahs on a journey.',
        'Bukhari 6251, Bukhari 1, Bukhari 1090',
        differ:
            'the distance, and how many days of stay end a journey. Ask your '
            'imam before you travel',
        only: true,
      ),
      Moves.takbir,
      Moves.openingDua,
    ],
    rakahs: [
      rakah,
      [Moves.secondRakah],
    ],
    after: [
      ...ending,
      PrayerStep(
        'Joining two prayers',
        'On a journey the Prophet ﷺ joined Dhuhr with Asr, and Maghrib with '
            'Isha. Maghrib stays three rakahs.',
        'Tirmidhi 553, Bukhari 1111, Bukhari 1092',
        differ: 'joining two prayers on a journey',
        only: true,
      ),
    ],
  );

  static const single = PrayerForm(
    count: 0,
    rakahs: [],
    before: [
      PrayerStep(
        'After a verse of sajdah',
        'Prostrate when you recite such a verse, or hear it recited.',
        'Bukhari 1075',
        differ: 'whether it is required',
      ),
      PrayerStep(
        'Prostrate once',
        'Go down once on seven parts, as in the prayer: forehead with nose, '
            'both hands, both knees and the toes of both feet.',
        'Bukhari 1075, Bukhari 812',
        words: ['p-sajdah'],
        differ: 'wudu, the takbir and the salam for it',
        play: Play.prostrateOnce,
      ),
    ],
    after: [
      PrayerStep(
        'In thanks',
        'When good news comes, prostrate to Allah in thanks.',
        'Abu Dawud 2774, Ibn Majah 1394',
      ),
    ],
  );

  /// The last rakah, which is where witr is its own. With three, the two before
  /// it are like any others.
  static const witr = PrayerForm(
    count: 1,
    before: [
      PrayerStep(
        'Choose an odd number',
        'Pray one, three or five rakahs. This walk is for one or three.',
        'Abu Dawud 1422',
        only: true,
      ),
      PrayerStep(
        'With three, first pray two',
        'Recite al-A’la after al-Fatiha in the first, and al-Kafirun in the second. With one rakah, begin with the takbir and go on to the next step.',
        'Nasa’i 1699, Bukhari 757',
        differ: 'whether all three are joined, or the two end with a salam and one follows',
        only: true,
      ),
    ],
    rakahs: [
      [
        PrayerStep(
          'The last rakah',
          'Recite al-Fatiha. With three, recite al-Ikhlas after it.',
          'Bukhari 756, Nasa’i 1699',
          words: ['q-fatiha'],
          play: Play.standing,
        ),
        PrayerStep(
          'Qunut',
          'Say this dua. One hadith has it before bowing.',
          'Abu Dawud 1425, Nasa’i 1699, Ibn Majah 1182',
          words: ['p-qunut'],
          differ: 'saying it before or after bowing, its words, raising the hands for it, and whether it is said all year',
          only: true,
        ),
        ...afterReciting,
      ],
    ],
    after: [
      ...ending,
      PrayerStep(
        'After the salam',
        'Say this three times, and draw out the last one.',
        'Nasa’i 1699',
        words: ['p-witr-after'],
        only: true,
      ),
    ],
  );

  static const tahajjud = PrayerForm(
    count: 2,
    before: [
      PrayerStep(
        'Rise in the night',
        'Begin with two short rakahs. The last third of the night is the best time for dua.',
        'Muslim 768, Bukhari 1145',
        only: true,
      ),
      ...opening,
    ],
    rakahs: _twice,
    after: [
      ...ending,
      PrayerStep(
        'Go on two by two',
        'Pray as many pairs as you can. The Prophet ﷺ prayed eleven rakahs, with witr in them.',
        'Bukhari 990, Bukhari 1147',
        only: true,
      ),
      _closeWithWitr,
    ],
  );

  static const tarawih = PrayerForm(
    count: 2,
    rakahs: _twice,
    after: [
      ...ending,
      PrayerStep(
        'Go on two by two',
        'The night prayer goes in pairs. Follow your imam until he ends.',
        'Bukhari 990, Bukhari 2012',
        differ: 'the number of rakahs',
        only: true,
      ),
      _closeWithWitr,
    ],
  );

  static const _twice = [
    rakah,
    [Moves.secondRakah],
  ];

  static const _closeWithWitr = PrayerStep(
    'Close with witr',
    'Make witr the last prayer of your night.',
    'Bukhari 998',
    only: true,
  );

  static const duha = PrayerForm(
    count: 2,
    rakahs: _twice,
    after: [
      ...ending,
      PrayerStep(
        'More, if you wish',
        'Two rakahs are enough. The Prophet ﷺ prayed four, or more.',
        'Muslim 720, Muslim 719',
        only: true,
      ),
    ],
  );

  static const ishraq = PrayerForm(
    count: 2,
    before: [
      PrayerStep(
        'Stay after Fajr',
        'Pray Fajr in congregation, then sit and remember Allah until the sun has risen.',
        'Tirmidhi 586, graders differ',
        only: true,
      ),
      ...opening,
    ],
    rakahs: _twice,
  );

  static const mosque = PrayerForm(
    count: 2,
    before: [
      PrayerStep(
        'As you go in',
        'Say this dua. Then pray before you sit down.',
        'Muslim 713, Bukhari 444',
        words: ['mosque-in'],
        differ: 'praying it at the times when voluntary prayer waits',
        only: true,
      ),
      ...opening,
    ],
    rakahs: _twice,
  );

  static const afterWudu = PrayerForm(
    count: 2,
    before: [
      PrayerStep(
        'Finish your wudu',
        'Say these words. Then pray with your heart and your face turned to it.',
        'Muslim 234',
        words: ['after-wudu'],
        only: true,
      ),
      ...opening,
    ],
    rakahs: _twice,
  );

  static const between = PrayerForm(
    count: 2,
    before: [
      PrayerStep(
        'After the adhan',
        'There is a prayer before the iqamah, for whoever wishes. The hadith gives no number. This walk has two rakahs.',
        'Bukhari 624',
        only: true,
      ),
      ...opening,
    ],
    rakahs: _twice,
  );

  static const ill = PrayerForm(
    count: 0,
    rakahs: [],
    before: [
      PrayerStep(
        'Stand, if you can',
        'Pray standing as always. If you cannot, there is an easier way.',
        'Bukhari 1117',
      ),
      PrayerStep(
        'Sit, if you cannot stand',
        'Pray sitting, and say the same words. The Prophet ﷺ was seen praying cross-legged.',
        'Bukhari 1117, Nasa’i 1661, graders differ',
        differ: 'how to sit, and praying on a chair',
        play: Play.sitToPray,
      ),
      PrayerStep(
        'Bend as far as you can',
        'If you cannot bow or prostrate, bend forward, and lower for the prostration than for the bowing. The Prophet ﷺ did so when he prayed on his mount.',
        'Abu Dawud 1227',
        differ: 'how someone who is ill bows and prostrates. Ask your teacher',
        play: Play.bendSitting,
      ),
      PrayerStep(
        'Lie on your side',
        'If you cannot sit either, pray lying on your side.',
        'Bukhari 1117',
        differ: 'how to lie, and how to move for bowing and prostration',
        play: Play.lieDown,
      ),
    ],
    after: [],
  );

  static const forgetting = PrayerForm(
    count: 0,
    rakahs: [],
    before: [
      PrayerStep(
        'Finish the prayer first',
        'Pray the rakahs that are still missing. Stay seated after the last tashahhud, and do not say the salam yet.',
        'Muslim 571, Bukhari 1224',
        differ: 'whether the two prostrations come before the salam or after it. Follow your imam',
      ),
      PrayerStep(
        'First prostration',
        'Say Allahu akbar and prostrate.',
        'Bukhari 1230',
        play: Play.prostrateAgain,
      ),
      PrayerStep(
        'Sit up',
        'Sit until you are calm.',
        'Bukhari 6251',
        play: Play.sitBetween,
      ),
      PrayerStep(
        'Second prostration',
        'Say Allahu akbar and prostrate again.',
        'Bukhari 1230',
        play: Play.prostrateAgain,
      ),
    ],
    after: [
      PrayerStep(
        'Salam',
        'Sit up and end with the salam.',
        'Bukhari 1224, Bukhari 1230',
        words: ['p-salam'],
        differ: 'whether the tashahhud is said again before it',
        play: Play.salam,
      ),
    ],
  );
}
