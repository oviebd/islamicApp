import 'day_view.dart';
import 'dua_list.dart';
import 'quran.dart';
import '../l10n/content.dart';

export 'dua_list.dart';

/// A dua for one moment, or words said in prayer. It is read, not counted: the
/// counted sets are in zikr.dart.
class DailyDua {
  const DailyDua({
    required this.id,
    required this.name,
    this.when = '',
    required this.arabic,
    required this.meaning,
    required this.source,
    this.grades = '',
    this.note = '',
  });

  final String id, name, when, arabic, meaning, source, grades, note;

  /// Where the ayat end, for words of the Quran.
  List<Sura> get ayat => duaAyat[id] ?? const [];

  /// What goes to a friend.
  String get asText =>
      '${name.tx}\n\n${markedArabic(arabic, ayat)}\n\n'
      '${meaning.tx}\n\n${source.cite}';
}

class DuaGroup {
  const DuaGroup(this.id, this.name, this.duas);

  final String id, name;
  final List<DailyDua> duas;
}

List<DailyDua> _words(bool Function(String id) pick) => [
  for (final d in prayerWords)
    if (pick(d.id)) d,
];

/// The words of the prayer pages, as groups of the Dua tab.
final prayerDuaGroups = [
  DuaGroup('in-the-prayer', 'In the prayer', _words((id) => !_apart(id))),
  DuaGroup('witr-and-more', 'Witr, janazah and more', _words(_apart)),
];

bool _apart(String id) => const [
  'p-qunut', 'p-witr', 'p-janazah', 'p-istikhara', 'p-sajdah', 'p-rain', //
].any(id.startsWith);

final _byId = {
  for (final g in duaGroups)
    for (final d in g.duas) d.id: d,
  for (final d in prayerWords) d.id: d,
};

/// Null for an id from another version of the app.
DailyDua? findDua(String id) => _byId[id];

DuaGroup? findDuaGroup(String id) =>
    [...duaGroups, ...prayerDuaGroups].where((g) => g.id == id).firstOrNull;

/// Duas with this text in their name, moment, meaning, source or group.
List<DailyDua> searchDuas(String text) {
  final words = text.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((w) => w.isEmpty);
  if (words.isEmpty) return const [];
  return [
    for (final g in [...duaGroups, ...prayerDuaGroups])
      for (final d in g.duas)
        if ('${g.name} ${d.name} ${d.when} ${d.meaning} ${d.source} '
                    '${g.name.tx} ${d.name.tx} ${d.when.tx} ${d.meaning.tx} '
                    '${d.source.cite}'
                .toLowerCase()
            case final all when words.every(all.contains))
          d,
  ];
}

final _anyTime = [
  for (final g in duaGroups)
    for (final d in g.duas)
      if (d.when == 'Any time') d,
];

/// The one for every hour of this day. It changes with the to-do day.
DailyDua duaOfDay(DayView v) {
  final d = v.today.date;
  final n = DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch;
  return _anyTime[n ~/ Duration.millisecondsPerDay % _anyTime.length];
}

/// What fits this very hour, the rarest first. Often nothing does. The times
/// only choose what to show. They say nothing about when a dua may be said.
List<DailyDua> duasNow(DayView v) {
  final d = v.today;
  bool between(DateTime a, DateTime b) =>
      !v.now.isBefore(a) && v.now.isBefore(b);
  const half = Duration(minutes: 30);
  return [
    for (final (id, fits) in [
      (
        'iftar',
        v.facts.isFastDay &&
            between(d.maghrib.subtract(half), d.maghrib.add(half)),
      ),
      ('crescent', v.hijri.day == 1 && between(d.maghrib, d.isha)),
      (
        'qadr',
        v.hijri.isRamadan &&
            v.hijri.day > 20 &&
            between(d.maghrib, v.tomorrow.fajr),
      ),
      ('night-wake', between(v.lastThird, v.tomorrow.fajr)),
      ('wake', between(d.fajr, d.sunrise.add(const Duration(hours: 1)))),
    ])
      if (fits) findDua(id)!,
  ];
}
