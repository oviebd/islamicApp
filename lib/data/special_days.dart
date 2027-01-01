import 'package:equatable/equatable.dart';

import 'amols.dart';
import 'day_plan.dart';
import 'day_view.dart';
import 'hijri_date.dart';
import 'settings.dart';
import '../l10n/l10n.dart';

/// Dated amols that begin and end on the same days, told as one line.
class SpecialDay extends Equatable {
  const SpecialDay(this.first, this.last, this.hijri, this.amols);

  /// The days of daylight of the first and the last Hijri day.
  final DateTime first, last;

  /// The Hijri date of [first].
  final HijriDate hijri;

  /// The rarest first.
  final List<Amol> amols;

  int get length => last.difference(first).inDays + 1;
  bool get wholeMonth => length >= 28;

  /// Every one of them is done in the night, which comes before its day.
  bool get night => amols.every((a) => a.night);

  /// The civil day on which it begins.
  DateTime get starts =>
      night ? DateTime.utc(first.year, first.month, first.day - 1) : first;

  /// Nothing but what comes every month.
  bool get everyMonth => amols.every((a) => a.dates.every((d) => d.month == 0));

  /// Ramadan, and a single fast, are planned by their suhoor.
  bool get fast => amols.any((a) => a.kind == AmolKind.fast) && !wholeMonth;

  /// The one that names the line.
  Amol get main =>
      amols.where((a) => a.kind == AmolKind.fast).firstOrNull ?? amols.first;

  String get title {
    if (wholeMonth && hijri.isRamadan) return tr.ramadan;
    final plan = DayPlan.of(hijri, first.weekday);
    if (length == 1 && plan.mark == DayMark.great) return plan.title;
    return main.title;
  }

  /// The others of the line, the first two by name, or nothing.
  String get others {
    final rest = [
      for (final a in amols)
        if (a.title != title) a.title,
    ];
    return rest.length <= 2
        ? rest.join(', ')
        : tr.andMore(rest.take(2).join(', '), digits(rest.length - 2));
  }

  /// The dua of the new moon alone. It returns every month, so the lists of
  /// what is coming leave it out.
  bool get onlyNewMoon => night && everyMonth;

  @override
  List<Object?> get props => [first, last, amols];
}

/// The dated amols between [from] and [to], both days counted, in order of
/// time. Weekly fasts and Fridays are not among them.
List<SpecialDay> specialDays(DateTime from, DateTime to, Settings s) {
  final dated = [
    for (final a in amols)
      if (a.dates.isNotEmpty && a.kind != AmolKind.note) a,
  ];
  final open = <String, DateTime>{};
  final runs = <(DateTime, DateTime), List<Amol>>{};
  DateTime plus(DateTime d, int n) => DateTime.utc(d.year, d.month, d.day + n);
  // A run may have begun before the first day, and may end after the last.
  final end = plus(to, 31);
  for (var d = plus(from, -31); !d.isAfter(end); d = plus(d, 1)) {
    final facts = DayFacts.of(d, s);
    for (final a in dated) {
      final on = a.fallsOn(facts.hijri) && !facts.rests(a) && d != end;
      final began = open[a.id];
      if (on && began == null) {
        open[a.id] = d;
      } else if (!on && began != null) {
        open.remove(a.id);
        (runs[(began, plus(d, -1))] ??= []).add(a);
      }
    }
  }
  final out = [
    for (final MapEntry(key: (first, last), value: list) in runs.entries)
      if (!last.isBefore(from) && !first.isAfter(to))
        SpecialDay(
          first,
          last,
          HijriDate.of(first.year, first.month, first.day, shift: s.hijriShift),
          list..sort((a, b) => a.span.compareTo(b.span)),
        ),
  ];
  return out..sort((a, b) {
    final n = a.starts.compareTo(b.starts);
    return n != 0 ? n : a.length.compareTo(b.length);
  });
}
