import 'package:equatable/equatable.dart';

import 'amols.dart';
import 'clock_text.dart';
import 'settings.dart';
import '../l10n/l10n.dart';

List<String> get shortDays => [
  tr.shortMon,
  tr.shortTue,
  tr.shortWed,
  tr.shortThu,
  tr.shortFri,
  tr.shortSat,
  tr.shortSun,
];
const everyDay = {1, 2, 3, 4, 5, 6, 7};

/// An amol the person wrote. The app gives it no source and no reward, and it
/// never changes a fast, iftar or suhoor.
class OwnAmol extends Equatable {
  const OwnAmol({
    this.id = '',
    required this.name,
    this.days = everyDay,
    this.note = '',
    this.after = Prayer.isha,
    this.at = 21 * 60,
    this.deleted = false,
  });

  static const maxName = 60, maxNote = 200;

  /// How long after a prayer its reminder comes, the same as for the dhikr.
  static const afterMinutes = 20;

  /// For example own-3. Empty until it is saved.
  final String id;
  final String name, note;

  /// 1 is Monday.
  final Set<int> days;

  /// The reminder follows this prayer, or the clock at [at] when it is null.
  /// Whether it comes at all is kept with the other reminders.
  final Prayer? after;

  /// Minutes from midnight.
  final int at;
  final bool deleted;

  bool get isDaily => days.length == 7;

  String get when => isDaily
      ? tr.everyDay
      : [
          for (var d = 1; d <= 7; d++)
            if (days.contains(d)) shortDays[d - 1],
        ].join(', ');

  String get clock => clock12(at ~/ 60, at % 60);

  String get remindLine => switch (after) {
    final p? => tr.minutesAfter(digits(afterMinutes), p.label),
    null => tr.atClock(clock),
  };

  Amol get asAmol => Amol(
    id,
    name,
    when,
    AmolKind.own,
    isDaily ? Season.daily : Season.weekly,
    what: note,
    why: '',
    sources: const [],
    remind: remindLine,
  );

  OwnAmol copyWith({
    String? id,
    String? name,
    Set<int>? days,
    String? note,
    Prayer? Function()? after,
    int? at,
    bool? deleted,
  }) => OwnAmol(
    id: id ?? this.id,
    name: name ?? this.name,
    days: days ?? this.days,
    note: note ?? this.note,
    after: after == null ? this.after : after(),
    at: at ?? this.at,
    deleted: deleted ?? this.deleted,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'days': days.toList(),
    'note': note,
    'after': after?.name,
    'at': at,
    'deleted': deleted,
  };

  static OwnAmol? fromJson(Object? j) {
    if (j case {'id': final String id, 'name': final String name}) {
      final days = {
        for (final d in j['days'] is List ? j['days'] as List : const [])
          if (d is int && d >= 1 && d <= 7) d,
      };
      final at = j['at'], after = j['after'];
      return OwnAmol(
        id: id,
        name: name,
        days: days.isEmpty ? everyDay : days,
        note: j['note'] is String ? j['note'] as String : '',
        after: Prayer.values.where((p) => p.name == after).firstOrNull,
        at: at is int && at >= 0 && at < 24 * 60 ? at : 21 * 60,
        deleted: j['deleted'] == true,
      );
    }
    return null;
  }

  @override
  List<Object?> get props => [id, name, days, note, after, at, deleted];
}
