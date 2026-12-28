import 'package:equatable/equatable.dart';

import 'amols.dart';
import 'day_view.dart';
import 'duas.dart';
import 'prayers.dart';
import 'settings.dart';
import 'waits.dart';
import 'zikr.dart';

enum NowKind { prayer, dua, dhikr }

/// One thing that fits this minute, and the screen it opens.
class NowLine extends Equatable {
  const NowLine(this.kind, this.title, this.sub, this.opens);

  final NowKind kind;
  final String title, sub, opens;

  @override
  List<Object?> get props => [kind, title, sub, opens];
}

/// Short dhikr that may be said at any hour, from the list of amols.
const shortDhikr = ['a033', 'a034', 'a035', 'a024'];

/// What fits this minute: a prayer, a dua when one does, and a dhikr. The
/// card of Today, the widget and the reminders all read it from here.
List<NowLine> nowFor(DayView v, Settings s, {Set<String> done = const {}}) {
  final d = v.today;
  final wait = v.wait;

  final NowLine prayer;
  if (v.current case final p?) {
    final end = v.endOf(p);
    prayer = NowLine(
      NowKind.prayer,
      v.nameOf(p),
      v.waitLine ?? (end == null ? 'Time now' : 'Until ${hm(end)}'),
      '/prayer/${guideIdOf(p, v)}',
    );
  } else if (v.isDuha) {
    prayer = NowLine(
      NowKind.prayer,
      'Duha (chasht)',
      'Voluntary, until ${hm(d.dhuhr.subtract(beforeNoon))}',
      '/prayer/duha',
    );
  } else {
    prayer = NowLine(
      NowKind.prayer,
      wait?.kind.label ?? 'Between prayers',
      v.waitLine ?? '${v.nameOf(Prayer.dhuhr)} at ${hm(d.dhuhr)}',
      '/prayer/waits',
    );
  }

  return [prayer, ?_dua(v), _dhikr(v, done)];
}

/// The rarest first. Often nothing fits.
NowLine? _dua(DayView v) {
  final d = v.today;
  bool between(DateTime a, DateTime b) =>
      !v.now.isBefore(a) && v.now.isBefore(b);
  if (v.facts.hijri.isArafah && between(d.dhuhr, d.maghrib)) {
    return const NowLine(
      NowKind.dua,
      'Dua on the Day of Arafah',
      'Today',
      '/amol/a081',
    );
  }
  if (v.facts.isFriday &&
      between(d.maghrib.subtract(const Duration(hours: 1)), d.maghrib)) {
    return NowLine(
      NowKind.dua,
      'The hour of accepted dua',
      'Until Maghrib at ${hm(d.maghrib)}',
      '/amol/hour',
    );
  }
  final dua = duasNow(v).firstOrNull;
  return dua == null
      ? null
      : NowLine(NowKind.dua, dua.name, dua.when, '/dua/${dua.id}');
}

/// The set of this hour while it is not said, or one short dhikr.
NowLine _dhikr(DayView v, Set<String> done) {
  final d = v.today;
  final id = v.zikrNow;
  final open = switch (id) {
    'morning' => !v.now.isBefore(d.fajr),
    'evening' => !v.now.isBefore(d.asr),
    _ => !v.now.isBefore(d.isha),
  };
  if (open && !done.contains(v.slotOf(id))) {
    final set = zikrSet(id);
    return NowLine(
      NowKind.dhikr,
      set.name,
      '${set.duas.length} short duas',
      '/count/$id',
    );
  }
  final a = amolById(shortDhikr[v.now.hour % shortDhikr.length]);
  return NowLine(NowKind.dhikr, a.name, 'A short dhikr', '/amol/${a.id}');
}
