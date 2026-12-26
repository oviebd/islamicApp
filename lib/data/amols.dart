/// What kind of deed it is. A fast changes the day, a zikr opens the counter.
enum AmolKind { fast, prayer, zikr, deed }

enum Season { daily, weekly, monthly, yearly }

enum Grade {
  agreed('Found in Bukhari or Muslim'),
  sound('Sound. The graders agree'),
  differ('Graders differ. Al-Albani calls it sound, Zubair Ali Zai calls it weak');

  const Grade(this.line);
  final String line;
}

/// One deed: what to do, when, why, and where it is written.
class Amol {
  const Amol(
    this.id,
    this.name,
    this.when,
    this.kind,
    this.season, {
    required this.what,
    required this.why,
    required this.sources,
    required this.remind,
    this.grade = Grade.agreed,
    String? short,
    this.reminds = true,
  }) : short = short ?? name;

  final String id, name, short, when, what, why, remind;
  final AmolKind kind;
  final Season season;
  final List<String> sources;
  final Grade grade;

  /// Has a reminder of its own.
  final bool reminds;
}

const amols = [
  Amol('evening', 'Evening adhkar', 'After Asr, until Maghrib', AmolKind.zikr, Season.daily, what: 'Six short duas said in the evening.', why: 'Protection for the night, and words the Prophet ﷺ said each evening.', sources: ['Muslim 2723', 'Muslim 2692', ], remind: '20 minutes after Asr', ),
  Amol('witr', 'Witr', 'After Isha, until Fajr', AmolKind.prayer, Season.daily, what: 'Make an odd-numbered prayer the last one of the night. Pray it before sleep if you may not wake.', why: 'The prayer that closes the night.', sources: ['Bukhari 998', 'Muslim 755', ], remind: '30 minutes after Isha', ),
  Amol('fasting', 'Monday and Thursday fast', 'Monday and Thursday', AmolKind.fast, Season.weekly, what: 'Fast on Monday and Thursday.', why: 'Deeds are presented on these days. The Prophet ﷺ was born on a Monday.', sources: ['Tirmidhi 747', 'Muslim 1162', ], remind: 'The evening before', short: 'Fasting', ),
  Amol('white-days', 'White Days fast', '13, 14 and 15 of each lunar month', AmolKind.fast, Season.monthly, what: 'Fast the three days when the moon is full.', why: 'Three days a month counts like fasting always.', sources: ['Tirmidhi 761', 'Bukhari 1979', ], remind: 'The evening before', short: 'White Days', ),
  Amol('duha', 'Duha', 'After sunrise, before Dhuhr', AmolKind.prayer, Season.daily, what: 'Pray at least two rakahs in the forenoon.', why: 'It counts as charity for every joint of the body.', sources: ['Muslim 720', 'Bukhari 1981', ], remind: '2 hours after sunrise', ),
  Amol('tahajjud', 'Tahajjud', 'Night, best in the last third', AmolKind.prayer, Season.daily, what: 'Pray after sleeping, in pairs, then make dua.', why: 'The best prayer after the obligatory ones. Dua is answered in the last third of the night.', sources: ['Muslim 1163', 'Bukhari 1145', ], remind: 'At the last third of the night', ),
  Amol('morning', 'Morning adhkar', 'After Fajr', AmolKind.zikr, Season.daily, what: 'Five short duas said in the morning.', why: 'The day begins with remembrance.', sources: ['Muslim 2723', 'Bukhari 6306', ], remind: '20 minutes after Fajr', ),
  Amol('rawatib', '12 rakahs of sunnah', 'Around the five prayers', AmolKind.prayer, Season.daily, what: 'Pray 12 voluntary rakahs over the day and night.', why: 'A house in Paradise.', sources: ['Muslim 728', ], remind: 'Comes with the prayer times', short: '12 rakahs', reminds: false, ),
  Amol('after', 'Zikr after prayer', 'After each salam', AmolKind.zikr, Season.daily, what: 'Istighfar three times, a short dua, then the tasbih of 33.', why: 'Sins forgiven, even if they are like the foam of the sea.', sources: ['Muslim 591', 'Muslim 597', ], remind: 'Comes with the prayer times', reminds: false, ),
  Amol('sleep', 'Sleep adhkar', 'Before sleep', AmolKind.zikr, Season.daily, what: 'Ayat al-Kursi, the last verses of al-Baqarah, three surahs and tasbih.', why: 'A guard from Allah until morning.', sources: ['Bukhari 2311', 'Bukhari 5009', ], remind: '1 hour after Isha', ),
  Amol('friday', 'Friday bath and early arrival', 'Friday, before Jumuah', AmolKind.deed, Season.weekly, what: 'Bathe, use perfume, go early and listen in silence.', why: 'Sins forgiven until the next Friday.', sources: ['Bukhari 883', 'Bukhari 881', ], remind: 'Thursday evening, then 2 hours before Jumuah', short: 'Friday bath', ),
  Amol('salawat', 'More salawat on Friday', 'All of Friday', AmolKind.deed, Season.weekly, what: 'Send more salawat.', why: 'It is presented to the Prophet ﷺ.', sources: ['Abu Dawud 1047', ], remind: 'Friday morning', grade: Grade.differ, short: 'Salawat', ),
  Amol('hour', 'The hour of accepted dua', 'Friday, the last hour before Maghrib', AmolKind.deed, Season.weekly, what: 'Make dua, and ask for what you need.', why: 'Allah gives what is asked in this hour.', sources: ['Bukhari 935', 'Abu Dawud 1048', ], remind: '1 hour before Maghrib on Friday', short: 'Friday dua', ),
  Amol('ashura', 'Ashura, with the 9th', '9 and 10 Muharram', AmolKind.fast, Season.yearly, what: 'Fast both days.', why: 'It expiates the past year.', sources: ['Muslim 1162', 'Muslim 1134', ], remind: 'The evening before, on both days', short: 'Ashura', ),
  Amol('shaban', 'Fasting in Sha’ban', 'Sha’ban', AmolKind.fast, Season.yearly, what: 'Fast often in the month.', why: 'No month outside Ramadan had more of his ﷺ fasts.', sources: ['Bukhari 1969', ], remind: 'The evening the month starts', short: 'Sha’ban', ),
  Amol('ten', 'The last ten nights', '21 to 30 Ramadan', AmolKind.deed, Season.yearly, what: 'Pray more, wake the family, and seek the Night in the odd nights.', why: 'Past sins forgiven.', sources: ['Bukhari 2024', 'Bukhari 1901', ], remind: 'Before each odd night', short: 'Ten nights', ),
  Amol('qdua', 'Dua of Laylat al-Qadr', 'The last ten nights', AmolKind.deed, Season.yearly, what: 'Say the dua taught to Aishah, asking for pardon.', why: 'What the Prophet ﷺ told her to say.', sources: ['Tirmidhi 3513', 'Ibn Majah 3850', ], remind: 'Before each odd night', grade: Grade.differ, short: 'Qadr dua', ),
  Amol('shawwal', 'Six fasts of Shawwal', 'Any six days after Eid', AmolKind.fast, Season.yearly, what: 'Fast six days in the month.', why: 'Like fasting all year.', sources: ['Muslim 1164', ], remind: 'The evening after Eid', short: 'Shawwal', ),
  Amol('dhul', 'First ten days of Dhul Hijjah', '1 to 10 Dhul Hijjah', AmolKind.fast, Season.yearly, what: 'Do more good deeds, and fast the first nine.', why: 'No days have better deeds.', sources: ['Bukhari 969', 'Abu Dawud 2438', ], remind: 'The evening they start', short: 'Dhul Hijjah', ),
  Amol('arafah', 'Day of Arafah fast', '9 Dhul Hijjah', AmolKind.fast, Season.yearly, what: 'Fast, if you are not on Hajj.', why: 'It expiates the year before and the year after.', sources: ['Muslim 1162', ], remind: '2 days before, and the evening before', short: 'Arafah', ),
];

Amol amolById(String id) => amols.firstWhere((a) => a.id == id);

/// The six of the first open.
final firstAmols = amols.take(6).toList();
