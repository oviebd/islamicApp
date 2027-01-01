import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'amols.dart';
import 'cities.dart';
import 'hijri_date.dart';
import 'jamaah.dart';
import 'own_amol.dart';
import 'prayer_way.dart';
import '../l10n/l10n.dart';

enum Prayer {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha;

  String get label => switch (this) {
    fajr => tr.fajr,
    dhuhr => tr.dhuhr,
    asr => tr.asr,
    maghrib => tr.maghrib,
    isha => tr.isha,
  };
}

enum Method {
  moonsighting,
  worldLeague,
  northAmerica,
  egypt,
  karachi,
  ummAlQura;

  String get label => switch (this) {
    moonsighting => tr.methodMoonsighting,
    worldLeague => tr.methodWorldLeague,
    northAmerica => tr.methodNorthAmerica,
    egypt => tr.methodEgypt,
    karachi => tr.methodKarachi,
    ummAlQura => tr.methodUmmAlQura,
  };
}

enum School {
  hanafi,
  maliki,
  shafii,
  hanbali,
  notSure;

  String get label => switch (this) {
    hanafi => tr.hanafi,
    maliki => tr.maliki,
    shafii => tr.shafii,
    hanbali => tr.hanbali,
    notSure => tr.notSure,
  };
}

enum Look { auto, day, night }

/// Time off, for a reason that stays on the phone and may be left out.
class Pause extends Equatable {
  const Pause({required this.from, this.days = 0, this.why = ''});

  /// What to know about Ramadan fasts missed for [why], or null. Muslim 335
  /// for a period, Quran 2:185 for illness and travel.
  static String? makeUp(String why) => switch (why) {
    'Period' => tr.makeUpPeriod,
    'Illness' || 'Travel' => tr.makeUpIllness,
    _ => null,
  };

  /// The first to-do day of the pause, for example 2027-01-21.
  final String from;

  /// 0 means until the person ends it.
  final int days;
  final String why;

  bool covers(String day) {
    final n = DateTime.parse('${day}T00:00:00Z')
        .difference(DateTime.parse('${from}T00:00:00Z'))
        .inDays;
    return n >= 0 && (days == 0 || n < days);
  }

  Map<String, dynamic> toJson() => {'from': from, 'days': days, 'why': why};

  static Pause? fromJson(Object? j) {
    if (j
        case {
          'from': final String from,
          'days': final int days,
          'why': final String why,
        }
        when DateTime.tryParse(from) != null) {
      return Pause(from: from, days: days, why: why);
    }
    return null;
  }

  @override
  List<Object?> get props => [from, days, why];
}

/// The language of the app. [phone] follows the phone.
enum AppLanguage {
  phone(null),
  english('en'),
  bangla('bn');

  const AppLanguage(this.code);
  final String? code;
}

/// Everything the person has chosen. Kept on the phone only.
class Settings extends Equatable {
  const Settings({
    this.onboarded = false,
    this.city = london,
    this.method = Method.moonsighting,
    this.school = School.shafii,
    this.laterAsr = false,
    this.adjust = const {},
    this.jamaah = const {},
    this.mine = const ['fasting', 'evening', 'witr'],
    this.retired = const [],
    this.own = const [],
    this.look = Look.auto,
    this.reminders = const {
      'fajr', 'dhuhr', 'asr', 'maghrib', 'isha', 'evening-before', //
      'morning', 'evening', 'fasting', 'special',
    },
    this.suhoorAlarm = false,
    this.suhoorLead = 45,
    this.earlyLead = 20,
    this.jamaahLead = 20,
    this.dhikrTimes = 0,
    this.hijriChosen,
    this.arabicSize = 2,
    this.pause,
    this.days = const {},
    this.vibrate = true,
    this.savedDuas = const [],
    this.way = const PrayerWay(),
    this.poses = true,
    this.language = AppLanguage.phone,
  });

  /// How many minutes ahead an early reminder can come.
  static const leads = [5, 10, 15, 20, 30, 45, 60];

  final bool onboarded, laterAsr, suhoorAlarm, vibrate;

  /// How the person prays, where the ways part. Never touches the Asr time.
  final PrayerWay way;

  /// Whether the steps of a prayer have a moving figure.
  final bool poses;
  final AppLanguage language;
  final City city;
  final Method method;
  final School school;

  /// Minutes added to each prayer, from -30 to 30.
  final Map<Prayer, int> adjust;

  /// When the person's mosque starts. Empty until they say so.
  final Map<Gathering, Jamaah> jamaah;

  /// The amols on the list, in order. There is no limit.
  final List<String> mine;

  /// Taken off the list, the latest first, so they can be put back.
  final List<String> retired;

  /// What the person wrote, with deleted ones, so an id is never used twice.
  final List<OwnAmol> own;
  final Look look;
  final Set<String> reminders;
  final int suhoorLead;

  /// Minutes before a prayer or sunrise, and before a congregation.
  final int earlyLead, jamaahLead;

  /// How many reminders of a short dhikr a day, from none to three.
  final int dhikrTimes;

  /// The person's own Hijri correction in days, or null to follow the city.
  final int? hijriChosen;

  int get hijriShift => hijriChosen ?? usualHijriShift(city.country);

  /// By at most one day either way from what is usual in the city.
  bool canShiftHijri(int days) =>
      (days - usualHijriShift(city.country)).abs() <= 1;

  /// 0 smallest, 2 normal, 4 largest.
  final int arabicSize;
  final Pause? pause;

  /// Single days the person asked to hear about, or not to, by day key.
  final Map<String, bool> days;

  /// Duas kept for later, the latest first.
  final List<String> savedDuas;

  int adjustOf(Prayer p) => adjust[p] ?? 0;

  OwnAmol? ownOf(String id) => own.where((o) => o.id == id).firstOrNull;

  /// Any amol, from the app or the person's own. Never fails, because an id may
  /// come from an older or newer version of the app.
  Amol amol(String id) =>
      ownOf(id)?.asAmol ??
      findAmol(id) ??
      Amol(
        id,
        tr.anAmol,
        '',
        AmolKind.own,
        Season.daily,
        what: '',
        why: '',
        sources: const [],
        remind: '',
      );

  Settings copyWith({
    bool? onboarded,
    City? city,
    Method? method,
    School? school,
    bool? laterAsr,
    Map<Prayer, int>? adjust,
    Map<Gathering, Jamaah>? jamaah,
    List<String>? mine,
    List<String>? retired,
    List<OwnAmol>? own,
    Look? look,
    Set<String>? reminders,
    bool? suhoorAlarm,
    int? suhoorLead,
    int? earlyLead,
    int? dhikrTimes,
    int? jamaahLead,
    int? Function()? hijriChosen,
    int? arabicSize,
    Pause? Function()? pause,
    Map<String, bool>? days,
    bool? vibrate,
    List<String>? savedDuas,
    PrayerWay? way,
    bool? poses,
    AppLanguage? language,
  }) => Settings(
    onboarded: onboarded ?? this.onboarded,
    city: city ?? this.city,
    method: method ?? this.method,
    school: school ?? this.school,
    laterAsr: laterAsr ?? this.laterAsr,
    adjust: adjust ?? this.adjust,
    jamaah: jamaah ?? this.jamaah,
    mine: mine ?? this.mine,
    retired: retired ?? this.retired,
    own: own ?? this.own,
    look: look ?? this.look,
    reminders: reminders ?? this.reminders,
    suhoorAlarm: suhoorAlarm ?? this.suhoorAlarm,
    suhoorLead: suhoorLead ?? this.suhoorLead,
    earlyLead: earlyLead ?? this.earlyLead,
    dhikrTimes: dhikrTimes ?? this.dhikrTimes,
    jamaahLead: jamaahLead ?? this.jamaahLead,
    hijriChosen: hijriChosen == null ? this.hijriChosen : hijriChosen(),
    arabicSize: arabicSize ?? this.arabicSize,
    pause: pause == null ? this.pause : pause(),
    days: days ?? this.days,
    vibrate: vibrate ?? this.vibrate,
    savedDuas: savedDuas ?? this.savedDuas,
    way: way ?? this.way,
    poses: poses ?? this.poses,
    language: language ?? this.language,
  );

  Map<String, dynamic> toJson() => {
    'onboarded': onboarded,
    'city': city.toJson(),
    'method': method.name,
    'school': school.name,
    'laterAsr': laterAsr,
    'adjust': {for (final e in adjust.entries) e.key.name: e.value},
    'jamaah': {for (final e in jamaah.entries) e.key.name: e.value.toJson()},
    // The key is older than the open list. Renaming it would lose the list.
    'three': mine,
    'retired': retired,
    'own': [for (final o in own) o.toJson()],
    'look': look.name,
    'reminders': reminders.toList(),
    'suhoorAlarm': suhoorAlarm,
    'suhoorLead': suhoorLead,
    'earlyLead': earlyLead,
    'dhikrTimes': dhikrTimes,
    'jamaahLead': jamaahLead,
    'hijriChosen': hijriChosen,
    'arabicSize': arabicSize,
    'pause': pause?.toJson(),
    'days': days,
    'vibrate': vibrate,
    'savedDuas': savedDuas,
    'way': way.toJson(),
    'poses': poses,
    'language': language.name,
  };

  factory Settings.fromJson(Map<String, dynamic> j) {
    const d = Settings();
    V pick<V extends Enum>(List<V> all, Object? name, V or) =>
        all.firstWhere((v) => v.name == name, orElse: () => or);
    Map<Prayer, int> times(Object? m, Map<Prayer, int> or) => m is Map
        ? {
            for (final p in Prayer.values)
              if (m[p.name] is int) p: m[p.name] as int,
          }
        : or;
    int lead(Object? n, int or) => n is int && leads.contains(n) ? n : or;
    final own = [
      for (final o in j['own'] as List? ?? const []) ?OwnAmol.fromJson(o),
    ];
    // An amol this version does not know is left out, not shown empty. One that
    // belongs to dates shows by itself now, so it leaves an older list.
    final known = {
      for (final a in amols)
        if (a.canPick) a.id,
      for (final o in own)
        if (!o.deleted) o.id,
    };
    List<String> ids(Object? l, List<String> or) =>
        l is List ? l.whereType<String>().where(known.contains).toList() : or;
    return Settings(
      onboarded: j['onboarded'] as bool? ?? d.onboarded,
      city: City.fromJson(j['city']) ?? d.city,
      method: pick(Method.values, j['method'], d.method),
      school: pick(School.values, j['school'], d.school),
      laterAsr: j['laterAsr'] as bool? ?? d.laterAsr,
      adjust: times(j['adjust'], d.adjust),
      jamaah: Jamaah.mapFromJson(j['jamaah']),
      mine: ids(j['three'], d.mine),
      retired: ids(j['retired'], d.retired),
      own: own,
      look: pick(Look.values, j['look'], d.look),
      reminders: _reminders(j['reminders'] as List?) ?? d.reminders,
      suhoorAlarm: j['suhoorAlarm'] as bool? ?? d.suhoorAlarm,
      suhoorLead: j['suhoorLead'] as int? ?? d.suhoorLead,
      earlyLead: lead(j['earlyLead'], d.earlyLead),
      dhikrTimes: switch (j['dhikrTimes']) {
        final int n when n >= 0 && n <= 3 => n,
        _ => d.dhikrTimes,
      },
      jamaahLead: lead(j['jamaahLead'], d.jamaahLead),
      // Older versions kept 0 also for people who never touched it.
      hijriChosen: switch (j) {
        {'hijriChosen': final int? days} => days,
        {'hijriShift': final int days} when days != 0 => days,
        _ => null,
      },
      arabicSize: j['arabicSize'] as int? ?? d.arabicSize,
      pause: Pause.fromJson(j['pause']),
      days: (j['days'] as Map?)?.cast<String, bool>() ?? d.days,
      vibrate: j['vibrate'] as bool? ?? d.vibrate,
      savedDuas: [...?(j['savedDuas'] as List?)?.whereType<String>()],
      way: PrayerWay.fromJson(j['way']),
      poses: j['poses'] as bool? ?? d.poses,
      language: pick(AppLanguage.values, j['language'], d.language),
    );
  }

  /// Special days had a switch each before. They have one together now.
  static Set<String>? _reminders(List? saved) {
    if (saved == null) return null;
    final all = saved.cast<String>().toSet();
    const old = {
      'white-days', 'friday', 'salawat', 'hour', 'ashura', 'shaban', 'ten', //
      'shawwal', 'dhul', 'arafah', 'dua-now',
    };
    final had = all.any(old.contains);
    return {...all.difference(old), if (had) 'special'};
  }

  @override
  List<Object?> get props => [
    onboarded, city, method, school, laterAsr, adjust, jamaah, mine, look, //
    retired,
    own,
    reminders,
    suhoorAlarm,
    suhoorLead,
    earlyLead,
    jamaahLead,
    dhikrTimes,
    hijriChosen,
    arabicSize,
    pause,
    days,
    vibrate,
    savedDuas,
    way,
    poses,
    language,
  ];
}

/// Small key-value storage, so blocs never touch a plugin directly.
abstract interface class Store {
  String? read(String key);
  Future<void> write(String key, String value);
}

class PrefsStore implements Store {
  PrefsStore(this._p);
  final SharedPreferences _p;

  static Future<PrefsStore> open() async =>
      PrefsStore(await SharedPreferences.getInstance());

  @override
  String? read(String key) => _p.getString(key);
  @override
  Future<void> write(String key, String value) => _p.setString(key, value);
}

class MemoryStore implements Store {
  MemoryStore([Map<String, String>? start]) : _m = {...?start};
  final Map<String, String> _m;

  @override
  String? read(String key) => _m[key];
  @override
  Future<void> write(String key, String value) async => _m[key] = value;
}

class SettingsRepository {
  SettingsRepository(this._store);
  final Store _store;
  static const _key = 'settings';

  Settings load() {
    final s = _store.read(_key);
    if (s == null) return const Settings();
    try {
      return Settings.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } on Object {
      return const Settings();
    }
  }

  Future<void> save(Settings s) => _store.write(_key, jsonEncode(s.toJson()));
}
