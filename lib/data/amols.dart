import 'amol_list.dart';
import 'hijri_date.dart';

/// What kind of deed it is. A fast changes the day, a zikr opens the counter,
/// [words] are remembrance and dua without a counter, a [note] is only read,
/// and [own] is one the person wrote, with no source.
enum AmolKind { fast, prayer, zikr, words, deed, note, own }

enum Season { daily, weekly, monthly, yearly, occasion }

/// Goes by the strongest source, as in the review document.
enum Grade {
  agreed('Found in Bukhari or Muslim'),
  sound('Authentic. Hadith scholars agree'),
  differ('Hadith scholars grade it differently'),
  scholars('Scholars differ');

  const Grade(this.line);
  final String line;
}

/// Days of a Hijri month, with both ends. Month 0 is every month.
class On {
  const On(this.month, this.from, this.to);
  final int month, from, to;

  bool holds(HijriDate h) =>
      (month == 0 || month == h.month) && h.day >= from && h.day <= to;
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
    this.group = '',
    this.bangla = '',
    this.remind = '',
    this.grade = Grade.agreed,
    this.grades = '',
    this.dates = const [],
    this.days = const {},
    this.night = false,
    String? short,
    this.reminds = true,
  }) : short = short ?? name;

  final String id, name, short, when, what, why, remind, group, bangla;
  final AmolKind kind;
  final Season season;
  final List<String> sources;
  final Grade grade;

  /// What each grader said of each source, one source to a line.
  final String grades;

  /// The Hijri days it belongs to. Such an amol shows by itself.
  final List<On> dates;

  /// The weekdays it belongs to, when it does not belong to all.
  final Set<int> days;

  /// It is done in the night, and a Hijri day begins with its night.
  final bool night;

  /// Has a reminder of its own.
  final bool reminds;

  /// Tied to dates: shown on its days, never picked.
  bool get byItself => dates.isNotEmpty;

  /// Can be put on the list.
  bool get canPick => !byItself && kind != AmolKind.note;

  /// Goes on during a pause.
  bool get staysInPause => kind == AmolKind.zikr || kind == AmolKind.words;

  /// How many days it covers, to put the rare ones first.
  int get span => dates.fold(0, (n, d) => n + d.to - d.from + 1);

  /// Whether it belongs to the Hijri day [h].
  bool fallsOn(HijriDate h) =>
      dates.any((d) => d.holds(h)) &&
      (kind != AmolKind.fast ||
          id == 'ramadan' ||
          !(h.noFasting || h.isRamadan));
}

const amols = [...zikrAmols, ...documentAmols];

/// The four sets of the counter. The app put them together.
const zikrAmols = [
  Amol(
    'morning',
    'Morning adhkar',
    'After Fajr',
    AmolKind.zikr,
    Season.daily,
    group: 'Dhikr sets, with a counter',
    what: 'Five short duas said in the morning.',
    why: 'The day begins with remembrance.',
    sources: ['Muslim 2723', 'Bukhari 6306'],
    remind: '20 minutes after Fajr',
  ),
  Amol(
    'evening',
    'Evening adhkar',
    'After Asr, until Maghrib',
    AmolKind.zikr,
    Season.daily,
    group: 'Dhikr sets, with a counter',
    what: 'Six short duas said in the evening.',
    why: 'Protection for the night, and words the Prophet ﷺ said each evening.',
    sources: ['Muslim 2723', 'Muslim 2692'],
    remind: '20 minutes after Asr',
  ),
  Amol(
    'after',
    'Dhikr after prayer',
    'After each salam',
    AmolKind.zikr,
    Season.daily,
    group: 'Dhikr sets, with a counter',
    what: 'Ask forgiveness three times, say a short dua, then say SubhanAllah, Alhamdulillah and Allahu akbar 33 times each.',
    why: 'Your sins are forgiven, even if they are as many as the foam of the sea.',
    sources: ['Muslim 591', 'Muslim 597'],
    remind: 'Comes with the prayer times',
    reminds: false,
  ),
  Amol(
    'sleep',
    'Sleep adhkar',
    'Before sleep',
    AmolKind.zikr,
    Season.daily,
    group: 'Dhikr sets, with a counter',
    what: 'Ayat al-Kursi, the last verses of al-Baqarah, three surahs and tasbih.',
    why: 'Allah protects you until morning.',
    sources: ['Bukhari 2311', 'Bukhari 5009'],
    remind: '1 hour after Isha',
  ),
];

final _byId = {for (final a in amols) a.id: a};

/// One of the app’s own amols, or nothing.
Amol? findAmol(String id) => _byId[id];

Amol amolById(String id) => _byId[id]!;

/// The six of the first open.
final firstAmols = [
  for (final id in const [
    'evening', 'witr', 'fasting', 'duha', 'tahajjud', 'morning', //
  ])
    amolById(id),
];

/// What belongs to a Hijri day by itself, the rarest first.
List<Amol> amolsOn(HijriDate h) {
  final all = [
    for (final a in amols)
      if (a.fallsOn(h)) a,
  ];
  final order = {for (final (i, a) in all.indexed) a.id: i};
  return all..sort((a, b) {
    final n = a.span.compareTo(b.span);
    return n != 0 ? n : order[a.id]!.compareTo(order[b.id]!);
  });
}
