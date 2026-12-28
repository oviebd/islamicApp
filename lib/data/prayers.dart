import 'day_view.dart';
import 'duas.dart';
import 'prayer_forms.dart';
import 'settings.dart';
import 'waits.dart';
import '../l10n/l10n.dart';
import '../l10n/content.dart';

export 'prayer_forms.dart';

// The content is docs/content/prayers.md in short sentences. No scholar has
// reviewed it. Where the schools differ, the app says on what, and never which
// school holds which view, until a named scholar has signed it.

/// One thing to do, and where it is written.
class Line {
  const Line(this.text, this.source);
  final String text, source;
}

enum GuideGroup {
  five('The five prayers'),
  night('Night and day'),
  friday('Friday and Eid'),
  occasion('On occasion'),
  learn('Learn');

  const GuideGroup(this._label);
  final String _label;
  String get label => _label.tx;
}

/// Rakahs that belong together, in the order they are prayed.
typedef Rakahs = ({String name, String count, bool fard});

class PrayerGuide {
  const PrayerGuide(
    this.id,
    this.name,
    this.group, {
    required this.about,
    required this.when,
    this.rakahs = const [],
    this.lines = const [],
    this.words = const [],
    this.differ = '',
    this.unlike = '',
    this.form,
    this.also = '',
  });

  final String id, name, about;
  final GuideGroup group;

  /// When it is prayed, with its source.
  final Line when;
  final List<Rakahs> rakahs;
  final List<Line> lines;

  /// Ids of the duas that belong to this prayer alone.
  final List<String> words;
  final String differ;

  /// How it differs from an everyday prayer, for whoever knows that one.
  final String unlike;

  /// The walk through it, or null when it has none.
  final PrayerForm? form;

  /// Other names and spellings, for the search alone.
  final String also;

  /// A prayer that the dhikr after prayer follow.
  bool get fard => form?.count != 0 && rakahs.any((r) => r.fard);

  List<String> get sources => {
    when.source,
    for (final l in lines) l.source,
    for (final w in words) findDua(w)!.source,
  }.toList();
}

PrayerGuide? findGuide(String id) =>
    prayerGuides.where((g) => g.id == id).firstOrNull;

/// Guides with this text in their name, another name or what they are about. A
/// name comes before the rest.
List<PrayerGuide> searchGuides(String text) {
  final words = text.toLowerCase().split(RegExp('[\\s’\'-]+'))
    ..removeWhere((w) => w.isEmpty);
  if (words.isEmpty) return const [];
  bool has(String all) => words.every(all.toLowerCase().contains);
  final named = [
    for (final g in prayerGuides)
      if (has('${g.name} ${g.name.tx} ${g.also}')) g,
  ];
  return [
    ...named,
    for (final g in prayerGuides)
      if (!named.contains(g) &&
          has('${g.name} ${g.name.tx} ${g.also} ${g.about} ${g.about.tx}'))
        g,
  ];
}

/// The guide for a prayer of the day. On Friday, Dhuhr leads to Jumuah.
String guideIdOf(Prayer p, DayView v) =>
    p == Prayer.dhuhr && v.facts.isFriday ? 'jumuah' : p.name;

const prayerGuides = [
  PrayerGuide(
    'fajr',
    'Fajr',
    GuideGroup.five,
    about: 'Two rakahs before sunrise. The Quran is recited aloud.',
    when: Line('From dawn until sunrise.', 'Muslim 612, Muslim 614'),
    rakahs: [
      (name: 'Sunnah', count: '2', fard: false),
      (name: 'Fard', count: '2', fard: true),
    ],
    lines: [
      Line('The Quran is recited aloud.', 'Bukhari 773'),
      Line(
        'If you pray one rakah before sunrise, you have caught Fajr in its time.',
        'Bukhari 579',
      ),
      Line(
        'Of all voluntary prayers, the Prophet ﷺ was most careful about the two rakahs before Fajr.',
        'Bukhari 1163',
      ),
    ],
    form: PrayerForm.two,
    also: 'subh dawn morning fojor fazr',
  ),
  PrayerGuide(
    'dhuhr',
    'Dhuhr',
    GuideGroup.five,
    about: 'Four rakahs after midday. The Quran is recited quietly.',
    when: Line(
      'From when the sun passes its highest point until Asr begins.',
      'Muslim 612, Muslim 614',
    ),
    rakahs: [
      (name: 'Sunnah', count: '4 or 2', fard: false),
      (name: 'Fard', count: '4', fard: true),
      (name: 'Sunnah', count: '2', fard: false),
    ],
    lines: [
      Line('The Quran is recited quietly.', 'Bukhari 760'),
      Line('One hadith mentions four sunnah rakahs before it.', 'Tirmidhi 415'),
      Line('Another hadith mentions two before it.', 'Bukhari 1180'),
      Line(
        'On a journey the obligatory (fard) prayer is two rakahs.',
        'Muslim 687',
      ),
    ],
    differ: 'how many sunnah rakahs come before it',
    form: PrayerForm.four,
    also: 'zuhr duhr johor noon midday',
  ),
  PrayerGuide(
    'asr',
    'Asr',
    GuideGroup.five,
    about: 'Four rakahs in the afternoon. The Quran is recited quietly.',
    when: Line(
      'From the end of Dhuhr until the sun turns yellow.',
      'Muslim 612, Muslim 614',
    ),
    rakahs: [
      (name: 'If you wish', count: '4', fard: false),
      (name: 'Fard', count: '4', fard: true),
    ],
    lines: [
      Line('The Quran is recited quietly.', 'Bukhari 760'),
      Line(
        'If you pray one rakah before sunset, you have caught Asr in its time.',
        'Bukhari 579',
      ),
      Line('Four rakahs before it are recommended.', 'Tirmidhi 430'),
      Line(
        'On a journey the obligatory (fard) prayer is two rakahs.',
        'Muslim 687',
      ),
    ],
    differ: 'when Asr begins. You can choose it in Adjust times',
    form: PrayerForm.four,
    also: 'asar afternoon',
  ),
  PrayerGuide(
    'maghrib',
    'Maghrib',
    GuideGroup.five,
    about: 'Three rakahs after sunset.',
    when: Line(
      'From sunset until the light in the sky (twilight) is gone.',
      'Muslim 612, Muslim 614',
    ),
    rakahs: [
      (name: 'Fard', count: '3', fard: true),
      (name: 'Sunnah', count: '2', fard: false),
    ],
    lines: [
      Line(
        'The Prophet ﷺ was heard reciting the Quran in this prayer.',
        'Bukhari 765',
      ),
      Line('It is still three rakahs on a journey.', 'Bukhari 1092'),
      Line('Two sunnah rakahs after it.', 'Tirmidhi 415'),
    ],
    differ: 'which twilight ends it, the red or the white',
    form: PrayerForm.three,
    also: 'magrib sunset',
  ),
  PrayerGuide(
    'isha',
    'Isha',
    GuideGroup.five,
    about: 'Four rakahs at night. Witr comes after it.',
    when: Line(
      'It begins when the twilight is gone. The hadith mentions half of the night as its end.',
      'Muslim 612, Muslim 614',
    ),
    rakahs: [
      (name: 'Fard', count: '4', fard: true),
      (name: 'Sunnah', count: '2', fard: false),
      (name: 'Witr', count: 'odd', fard: false),
    ],
    lines: [
      Line('The Quran is recited aloud.', 'Bukhari 766'),
      Line('Two sunnah rakahs after it.', 'Tirmidhi 415'),
      Line(
        'On a journey the obligatory (fard) prayer is two rakahs.',
        'Muslim 687',
      ),
    ],
    differ: 'when its time ends',
    form: PrayerForm.four,
    also: 'esha night',
  ),
  PrayerGuide(
    'witr',
    'Witr',
    GuideGroup.night,
    about: 'An odd number of rakahs, prayed last at night.',
    when: Line('At the end of the night prayer, before Fajr.', 'Muslim 754'),
    rakahs: [(name: 'Odd', count: '1, 3, 5 or more', fard: false)],
    lines: [
      Line('Make witr your last prayer of the night.', 'Bukhari 998'),
      Line('One, three or five rakahs, as you wish.', 'Abu Dawud 1422'),
      Line(
        'With three, recite al-A’la, al-Kafirun and al-Ikhlas.',
        'Nasa’i 1699',
      ),
    ],
    words: ['p-qunut', 'p-witr-after'],
    differ:
        'whether witr is required, how three are joined, and when the qunut is '
        'said',
    unlike: 'Its number is odd, and its last rakah has a dua, the qunut.',
    form: PrayerForm.witr,
    also: 'vitr bitir qunut odd',
  ),
  PrayerGuide(
    'tahajjud',
    'Tahajjud',
    GuideGroup.night,
    about: 'The night prayer. It is the best prayer after the obligatory ones.',
    when: Line(
      'In the night. In its last third, dua is answered.',
      'Bukhari 1145',
    ),
    rakahs: [(name: 'In pairs', count: '2 by 2', fard: false)],
    lines: [
      Line('The best prayer after the obligatory ones.', 'Muslim 1163'),
      Line('Begin with two short rakahs.', 'Muslim 768'),
      Line('The Prophet ﷺ prayed eleven with witr.', 'Bukhari 1147'),
    ],
    unlike: 'Like any two rakahs, prayed in pairs in the night and closed with witr.',
    form: PrayerForm.tahajjud,
    also: 'qiyam al-layl night prayer',
  ),
  PrayerGuide(
    'tarawih',
    'Tarawih',
    GuideGroup.night,
    about: 'The night prayer of Ramadan.',
    when: Line('In the nights of Ramadan.', 'Bukhari 37'),
    rakahs: [(name: 'In pairs', count: '2 by 2', fard: false)],
    lines: [
      Line(
        'Whoever prays in Ramadan with faith, hoping for reward, is forgiven '
            'his past sins.',
        'Bukhari 2009',
      ),
      Line(
        'The Prophet ﷺ prayed it in the mosque, and people prayed behind him.',
        'Bukhari 2012',
      ),
    ],
    differ: 'the number of rakahs. Follow your mosque',
    unlike: 'Like any two rakahs, prayed in pairs, often in the mosque.',
    form: PrayerForm.tarawih,
    also: 'taraweeh tarabi ramadan',
  ),
  PrayerGuide(
    'duha',
    'Duha (chasht)',
    GuideGroup.night,
    about: 'A morning prayer. It counts as the charity due for every joint of your body.',
    when: Line(
      'In the morning after sunrise. It is best when the day has grown hot.',
      'Muslim 748',
    ),
    rakahs: [(name: 'In pairs', count: '2, 4 or more', fard: false)],
    lines: [
      Line('Two rakahs are enough.', 'Muslim 720'),
      Line('The Prophet ﷺ prayed four, or more.', 'Muslim 719'),
    ],
    unlike: 'Like any two rakahs. Only the time is its own.',
    form: PrayerForm.duha,
    also: 'chasht forenoon awwabin',
  ),
  PrayerGuide(
    'ishraq',
    'After sunrise',
    GuideGroup.night,
    about: 'Two rakahs for those who stay after Fajr.',
    when: Line('Once the sun has risen.', 'Tirmidhi 586'),
    rakahs: [(name: 'Voluntary', count: '2', fard: false)],
    lines: [
      Line(
        'Pray Fajr in congregation, stay and remember Allah until the sun has risen, then pray. Hadith scholars grade this hadith differently.',
        'Tirmidhi 586',
      ),
    ],
    unlike: 'Like any two rakahs. You stay in your place after Fajr until the sun is up.',
    form: PrayerForm.ishraq,
    also: 'shuruq sunrise',
  ),
  PrayerGuide(
    'mosque',
    'Entering the mosque',
    GuideGroup.night,
    about: 'Two rakahs before you sit.',
    when: Line('Whenever you enter a mosque.', 'Bukhari 444'),
    rakahs: [(name: 'Voluntary', count: '2', fard: false)],
    lines: [Line('Pray them before sitting down.', 'Bukhari 444')],
    words: ['mosque-in'],
    differ: 'praying it at the times when voluntary prayer waits',
    unlike: 'Like any two rakahs. You pray them before you sit.',
    form: PrayerForm.mosque,
    also: 'tahiyyat al-masjid masjid',
  ),
  PrayerGuide(
    'after-wudu',
    'After wudu',
    GuideGroup.night,
    about: 'Two rakahs that follow wudu.',
    when: Line('After making wudu, day or night.', 'Bukhari 1149'),
    rakahs: [(name: 'Voluntary', count: '2', fard: false)],
    lines: [
      Line(
        'Pray them with your heart and your face turned to it.',
        'Muslim 234',
      ),
    ],
    words: ['after-wudu'],
    unlike: 'Like any two rakahs. They follow your wudu.',
    form: PrayerForm.afterWudu,
    also: 'tahiyyat al-wudu ablution',
  ),
  PrayerGuide(
    'between',
    'Between adhan and iqamah',
    GuideGroup.night,
    about: 'A prayer for whoever wishes.',
    when: Line('Between the adhan and the iqamah.', 'Bukhari 624'),
    lines: [Line('It is for whoever wishes.', 'Bukhari 624')],
    unlike: 'Like any two rakahs, for whoever wishes.',
    form: PrayerForm.between,
    also: 'nafl voluntary iqama azan',
  ),
  PrayerGuide(
    'jumuah',
    'Jumuah',
    GuideGroup.friday,
    about: 'Two rakahs on Friday after the khutbah, in place of Dhuhr.',
    when: Line('On Friday, just after midday.', 'Quran 62:9, Bukhari 904'),
    rakahs: [
      (name: 'Fard', count: '2', fard: true),
      (name: 'After', count: '4 or 2', fard: false),
    ],
    lines: [
      Line('It is two rakahs.', 'Nasa’i 1420'),
      Line('Take a full bath (ghusl) before it.', 'Bukhari 877'),
      Line('Come early.', 'Bukhari 929'),
      Line(
        'Pray as many rakahs as you can, then listen to the khutbah in silence.',
        'Muslim 857',
      ),
      Line('After it, pray four rakahs.', 'Muslim 881'),
      Line('Or pray two rakahs at home.', 'Bukhari 937'),
    ],
    differ: 'who must attend, and how many people it needs',
    form: PrayerForm.two,
    also: 'juma jummah friday',
  ),
  PrayerGuide(
    'eid',
    'Eid',
    GuideGroup.friday,
    about: 'The prayer of both Eids, with the khutbah after it.',
    when: Line(
      'On the day of both Eids. Your mosque gives the time.',
      'Bukhari 956',
    ),
    rakahs: [(name: 'Eid', count: '2', fard: false)],
    lines: [
      Line('There is no adhan and no iqamah.', 'Muslim 885'),
      Line('The prayer comes first, then the khutbah.', 'Bukhari 963'),
      Line('Extra takbirs are said in both rakahs.', 'Abu Dawud 1149'),
      Line('Women and girls come out too.', 'Bukhari 974'),
      Line('Go by one road and come back by another.', 'Bukhari 986'),
    ],
    differ: 'the number of extra takbirs. Follow your imam',
    unlike: 'Like any two rakahs, but with extra takbirs in both.',
    form: PrayerForm.eid,
    also: 'eid al-fitr eid al-adha takbir',
  ),
  PrayerGuide(
    'janazah',
    'Janazah',
    GuideGroup.occasion,
    about: 'The prayer for someone who died, in rows behind the imam.',
    when: Line('When a Muslim has died.', 'Bukhari 1333'),
    rakahs: [(name: 'Takbirs', count: '4', fard: true)],
    lines: [
      Line('Stand in rows. There are four takbirs.', 'Bukhari 1333'),
      Line('After the first, recite al-Fatiha quietly.', 'Nasa’i 1989'),
      Line('Then three more takbirs. Make dua for the person.', 'Muslim 963'),
      Line('End with the salam.', 'Nasa’i 1989'),
    ],
    words: ['p-janazah', 'p-janazah-2'],
    differ:
        'what is said after each takbir, raising the hands, and one salam or '
        'two. Follow your imam',
    unlike: 'It is prayed standing, with four takbirs and a dua for the person who died.',
    form: PrayerForm.janazah,
    also: 'funeral death jenaza',
  ),
  PrayerGuide(
    'absent',
    'Janazah for someone absent',
    GuideGroup.occasion,
    about: 'For someone who died and is not here with you.',
    when: Line('When the news of the death has come.', 'Bukhari 1333'),
    rakahs: [(name: 'Takbirs', count: '4', fard: false)],
    lines: [
      Line(
        'The Prophet ﷺ prayed it for an-Najashi, the ruler of Abyssinia.',
        'Muslim 951',
      ),
      Line('Stand in rows. There are four takbirs.', 'Bukhari 1318'),
      Line('Pray as for someone who is there.', 'Tirmidhi 1039'),
    ],
    words: ['p-janazah', 'p-janazah-2'],
    differ: 'whether this prayer is prayed, and for whom. Ask your imam',
    unlike: 'The same steps as janazah. Only the person who died is not there.',
    form: PrayerForm.absent,
    also: 'gaib ghaib funeral najashi far away jenaza',
  ),
  PrayerGuide(
    'istikhara',
    'Istikhara',
    GuideGroup.occasion,
    about: 'Before a decision, ask Allah to choose what is best for you.',
    when: Line('Before you decide on something.', 'Bukhari 1166'),
    rakahs: [(name: 'Voluntary', count: '2', fard: false)],
    lines: [
      Line('Pray two voluntary rakahs, then say the dua.', 'Bukhari 1166'),
      Line('Name your matter in it.', 'Bukhari 6382'),
    ],
    words: ['p-istikhara'],
    unlike: 'Like any two rakahs. The dua comes after them.',
    form: PrayerForm.istikhara,
    also: 'decision guidance choice',
  ),
  PrayerGuide(
    'repentance',
    'Repentance',
    GuideGroup.occasion,
    about: 'Two rakahs to turn back to Allah after a sin.',
    when: Line('After a sin.', 'Abu Dawud 1521'),
    rakahs: [(name: 'Voluntary', count: '2', fard: false)],
    lines: [
      Line(
        'Make wudu, pray two rakahs, and ask Allah to forgive you.',
        'Abu Dawud 1521',
      ),
    ],
    unlike: 'Like any two rakahs. After them, ask Allah to forgive you.',
    form: PrayerForm.repentance,
    also: 'tawbah tawba sin forgiveness',
  ),
  PrayerGuide(
    'eclipse',
    'Eclipse',
    GuideGroup.occasion,
    about: 'Two long rakahs while the sun or moon is eclipsed.',
    when: Line('While the eclipse lasts.', 'Bukhari 1046'),
    rakahs: [(name: 'Long', count: '2', fard: false)],
    lines: [
      Line('Bow twice in each rakah.', 'Bukhari 1051'),
      Line('Stand, bow and prostrate for long.', 'Muslim 901'),
    ],
    differ: 'bowing once or twice in each rakah',
    unlike: 'Like any two rakahs, but you recite and bow twice in each, and all of it is long.',
    form: PrayerForm.eclipse,
    also: 'kusuf khusuf sun moon',
  ),
  PrayerGuide(
    'rain',
    'Rain',
    GuideGroup.occasion,
    about: 'A dua and two rakahs to ask Allah for rain.',
    when: Line('When you ask Allah for rain.', 'Bukhari 1012'),
    rakahs: [(name: 'Aloud', count: '2', fard: false)],
    lines: [
      Line('Face the qibla, make dua and turn the cloak.', 'Bukhari 1025'),
      Line('Then two rakahs, recited aloud.', 'Bukhari 1024'),
    ],
    words: ['p-rain'],
    differ:
        'the order of dua and prayer, extra takbirs, the khutbah, and praying '
        'it in congregation. Follow your imam',
    unlike: 'A dua with raised hands comes first, and the cloak is turned. The two rakahs are like any other.',
    form: PrayerForm.rain,
    also: 'istisqa drought',
  ),
  PrayerGuide(
    'travel',
    'On a journey',
    GuideGroup.occasion,
    about: 'While travelling, prayers of four rakahs become two.',
    when: Line('While you travel.', 'Muslim 686'),
    rakahs: [
      (name: 'Dhuhr, Asr, Isha', count: '2', fard: true),
      (name: 'Maghrib', count: '3', fard: true),
      (name: 'Fajr', count: '2', fard: true),
    ],
    lines: [
      Line('Prayers of four are shortened to two.', 'Bukhari 1090'),
      Line('Maghrib is still three rakahs.', 'Bukhari 1092'),
      Line('The Prophet ﷺ joined Dhuhr with Asr.', 'Bukhari 1111'),
      Line('And Maghrib with Isha.', 'Bukhari 1092'),
    ],
    words: ['travel'],
    differ:
        'the distance, how many days of stay end a journey, and joining two '
        'prayers. Ask your imam before you travel',
    unlike: 'Each rakah is the same as at home. Only their number changes.',
    form: PrayerForm.journey,
    also: 'qasr safar musafir travel shorten join jam',
  ),
  PrayerGuide(
    'sajdah',
    'Single prostrations',
    GuideGroup.occasion,
    about: 'For a verse of sajdah, or for good news.',
    when: Line('When you recite or hear such a verse.', 'Bukhari 1075'),
    rakahs: [(name: 'Prostration', count: '1', fard: false)],
    lines: [
      Line('Prostrate once after a verse of sajdah.', 'Bukhari 1075'),
      Line('Prostrate in thanks when good news comes.', 'Abu Dawud 2774'),
    ],
    words: ['p-sajdah'],
    differ: 'whether it is required, and wudu, takbir and salam for it',
    unlike: 'One prostration by itself, not a whole prayer.',
    form: PrayerForm.single,
    also: 'sujud tilawah shukr thanks sejda',
  ),
  PrayerGuide(
    'wudu',
    'Wudu',
    GuideGroup.learn,
    about: 'What you wash before prayer, in order.',
    when: Line('Before prayer, when you do not have it.', 'Quran 5:6'),
    lines: [
      Line('Wash both hands three times.', 'Bukhari 159'),
      Line('Rinse the mouth and the nose.', 'Bukhari 159'),
      Line('Wash the face three times.', 'Bukhari 159'),
      Line('Wash the arms to the elbows three times.', 'Bukhari 159'),
      Line('Wipe the head.', 'Bukhari 159'),
      Line('Wash the feet to the ankles three times.', 'Bukhari 159'),
    ],
    words: ['after-wudu'],
    also: 'ablution wash ozu',
  ),
  PrayerGuide(
    'ill',
    'Praying when ill',
    GuideGroup.learn,
    about: 'How to pray sitting or lying down, when you cannot stand.',
    when: Line('When you cannot pray standing.', 'Bukhari 1117'),
    lines: [
      Line('Stand if you can. If not, sit.', 'Bukhari 1117'),
      Line('If you cannot sit, lie on your side.', 'Bukhari 1117'),
    ],
    differ:
        'how to sit or lie, praying on a chair, and how to bow and prostrate. '
        'Ask your teacher',
    unlike: 'The words are the same. The body does what it is able to do.',
    form: PrayerForm.ill,
    also: 'sick illness chair sitting lying pain pregnant old',
  ),
  PrayerGuide(
    'forgetting',
    'Forgetting in prayer',
    GuideGroup.learn,
    about: 'Two prostrations that make up for a mistake in prayer.',
    when: Line('When you added, left out or doubted something.', 'Muslim 572'),
    rakahs: [(name: 'Prostrations', count: '2', fard: false)],
    lines: [
      Line(
        'If you are not sure whether you prayed three rakahs or four, count the number you are sure of. Then prostrate twice before the salam.',
        'Muslim 571',
      ),
      Line(
        'Another hadith: decide what is most likely right, finish the prayer, say the salam, then prostrate twice.',
        'Abu Dawud 1020',
      ),
      Line(
        'The Prophet ﷺ once stood up without the first sitting. He prostrated twice before the salam.',
        'Bukhari 1224',
      ),
      Line(
        'Once he prayed one rakah too many. He prostrated twice after the salam.',
        'Bukhari 1226',
      ),
      Line(
        'Once he ended two rakahs early. He prayed them, then prostrated twice.',
        'Bukhari 1227',
      ),
    ],
    differ:
        'whether they come before the salam or after it, and which mistakes '
        'need them. Follow your imam',
    unlike: 'Not a whole prayer. Two prostrations at the end of the one you are in.',
    form: PrayerForm.forgetting,
    also: 'sujud sahw sajdah sahu forgot mistake doubt extra rakah',
  ),
  PrayerGuide(
    'mistakes',
    'Mistakes and missed prayers',
    GuideGroup.learn,
    about: 'What to do if you are unsure, forget, miss a prayer or are ill.',
    when: Line(
      'If you missed a prayer because you slept or forgot, pray it as soon as you remember.',
      'Bukhari 597',
    ),
    lines: [
      Line(
        'If you are not sure whether you prayed three rakahs or four, count the number you are sure of. Then prostrate twice before the salam.',
        'Muslim 571',
      ),
      Line(
        'If you forgot the first sitting and are already standing straight, carry on.',
        'Abu Dawud 1036',
      ),
      Line('Then prostrate twice at the end.', 'Bukhari 1224'),
      Line(
        'If you cannot stand, pray sitting. If you cannot sit, pray lying on your side.',
        'Bukhari 1117',
      ),
      Line(
        'During a period there is no prayer, and none to make up.',
        'Bukhari 321',
      ),
    ],
    also: 'missed qada doubt forgot',
  ),
  PrayerGuide(
    'waits',
    'Times without voluntary prayer',
    GuideGroup.learn,
    about: 'Times of the day when voluntary prayers are not prayed.',
    when: Line(
      'While the sun rises, at its highest point, and while it sets.',
      'Muslim 831',
    ),
    lines: [
      Line('Also after Fajr until sunrise.', 'Bukhari 581'),
      Line('And after Asr until sunset.', 'Bukhari 581'),
    ],
    differ: 'prayers that have a cause, such as entering the mosque',
    also: 'forbidden makruh times',
  ),
];

/// The time of a prayer on this to-do day, where the app can work it out.
String? guideTime(String id, DayView v) {
  final d = v.today, fajr = v.tomorrow.fajr;
  final high = d.sunrise.add(afterSunrise);
  final before = d.dhuhr.subtract(beforeNoon);
  return switch (id) {
    'isha' => tr.fromTime(hm(d.isha)),
    'fajr' || 'dhuhr' || 'asr' || 'maghrib' => tr.fromTo(
      hm(d.of(Prayer.values.byName(id))),
      hm(v.endOf(Prayer.values.byName(id))!),
    ),
    'witr' => tr.fromTo(hm(d.isha), hm(fajr)),
    'tahajjud' => tr.bestFromTo(hm(v.lastThird), hm(fajr)),
    'tarawih' when v.hijri.isRamadan => tr.tonightFrom(hm(d.isha)),
    'duha' => tr.fromTo(hm(high), hm(before)),
    'ishraq' => tr.about(hm(high)),
    'jumuah' when v.facts.isFriday => tr.mosqueOwn(hm(d.dhuhr)),
    _ => null,
  };
}

/// Prayers that belong to this day and not to every day.
List<PrayerGuide> guidesOfToday(DayView v) => [
  if (v.facts.hijri.isEid && v.now.isBefore(v.today.dhuhr)) findGuide('eid')!,
  if (v.facts.isFriday && v.now.isBefore(v.today.asr)) findGuide('jumuah')!,
  if (v.hijri.isRamadan) findGuide('tarawih')!,
];
