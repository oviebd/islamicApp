import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/settings.dart';
import '../../data/zikr.dart';

sealed class ZikrEvent {
  const ZikrEvent();
}

/// The to-do day changed at Fajr, or the app opened.
class ZikrDayOpened extends ZikrEvent {
  const ZikrDayOpened(this.day);
  final String day;
}

/// Opens a set. A finished one starts again, a half-said one goes on.
class SetOpened extends ZikrEvent {
  const SetOpened(this.slot, {this.done = false});
  final String slot;
  final bool done;
}

class Counted extends ZikrEvent {
  const Counted(this.slot);
  final String slot;
}

class CountUndone extends ZikrEvent {
  const CountUndone(this.slot);
  final String slot;
}

/// Moves on, also before the count is full.
class DuaPassed extends ZikrEvent {
  const DuaPassed(this.slot);
  final String slot;
}

/// Returns to the dua before.
class DuaBack extends ZikrEvent {
  const DuaBack(this.slot);
  final String slot;
}

class FreeCounted extends ZikrEvent {
  const FreeCounted();
}

class PhraseChosen extends ZikrEvent {
  const PhraseChosen(this.index);
  final int index;
}

class TargetChosen extends ZikrEvent {
  const TargetChosen(this.target);
  final int target;
}

class FreeReset extends ZikrEvent {
  const FreeReset();
}

/// Where a set stands: which dua, and how often it was said.
class ZikrCount extends Equatable {
  const ZikrCount([this.dua = 0, this.said = 0, this.kept = const {}]);
  final int dua, said;

  /// The counts of the other duas of the set, so that going back and forth
  /// loses none.
  final Map<int, int> kept;

  /// The same set, standing at dua [to].
  ZikrCount at(int to) {
    final all = {...kept, if (said > 0) dua: said};
    final there = all.remove(to) ?? 0;
    return ZikrCount(to, there, all);
  }

  @override
  List<Object?> get props => [dua, said, kept];
}

class ZikrState extends Equatable {
  const ZikrState({
    this.day = '',
    this.sets = const {},
    this.phrase = 0,
    this.target = 33,
    this.free = 0,
    this.totals = const {},
  });

  final String day;

  /// By slot: 'evening', or 'after-asr' for the set after one prayer.
  final Map<String, ZikrCount> sets;
  final int phrase, free;

  /// 33, 100, or 0 for an open count.
  final int target;

  /// What the free counter counted today, by phrase.
  final Map<int, int> totals;

  ZikrCount of(String slot) => sets[slot] ?? const ZikrCount();
  bool get freeFull => target > 0 && free >= target;

  /// How much of a set is said, from 0 to 1.
  double part(String slot) {
    final c = of(slot), duas = setOf(slot).duas;
    if (c.dua >= duas.length) return 1;
    return (c.dua + c.said / duas[c.dua].times) / duas.length;
  }

  static ZikrSet setOf(String slot) => zikrSet(slot.split('-').first);

  ZikrState copyWith({
    Map<String, ZikrCount>? sets,
    int? phrase,
    int? target,
    int? free,
    Map<int, int>? totals,
  }) => ZikrState(
    day: day,
    sets: sets ?? this.sets,
    phrase: phrase ?? this.phrase,
    target: target ?? this.target,
    free: free ?? this.free,
    totals: totals ?? this.totals,
  );

  Map<String, dynamic> toJson() => {
    'sets': {
      for (final e in sets.entries)
        e.key: [
          e.value.dua,
          e.value.said,
          {for (final k in e.value.kept.entries) '${k.key}': k.value},
        ],
    },
    'phrase': phrase,
    'target': target,
    'free': free,
    'totals': {for (final e in totals.entries) '${e.key}': e.value},
  };

  factory ZikrState.fromJson(String day, Map<String, dynamic> j) => ZikrState(
    day: day,
    sets: {
      for (final e in (j['sets'] as Map).entries)
        e.key as String: ZikrCount(
          (e.value as List)[0] as int,
          (e.value as List)[1] as int,
          {
            // A count saved before this was kept has no third part.
            if ((e.value as List).length > 2)
              for (final k in ((e.value as List)[2] as Map).entries)
                int.parse(k.key as String): k.value as int,
          },
        ),
    },
    phrase: j['phrase'] as int,
    target: j['target'] as int,
    free: j['free'] as int,
    totals: {
      for (final e in (j['totals'] as Map).entries)
        int.parse(e.key as String): e.value as int,
    },
  );

  @override
  List<Object?> get props => [day, sets, phrase, target, free, totals];
}

/// Every count of the day. Saved at each tap, so leaving keeps it.
class ZikrBloc extends Bloc<ZikrEvent, ZikrState> {
  ZikrBloc(this._store) : super(const ZikrState()) {
    on<ZikrDayOpened>((e, emit) {
      if (e.day == state.day) return;
      emit(_load(e.day));
    });
    on<SetOpened>((e, emit) {
      final c = state.of(e.slot);
      if (e.done || c.dua >= ZikrState.setOf(e.slot).duas.length) {
        return _put(emit, e.slot, const ZikrCount());
      }
    });
    on<Counted>((e, emit) {
      final c = state.of(e.slot), duas = ZikrState.setOf(e.slot).duas;
      if (c.dua >= duas.length || c.said >= duas[c.dua].times) return null;
      return _put(emit, e.slot, ZikrCount(c.dua, c.said + 1, c.kept));
    });
    on<CountUndone>((e, emit) {
      final c = state.of(e.slot);
      if (c.said == 0) return null;
      return _put(emit, e.slot, ZikrCount(c.dua, c.said - 1, c.kept));
    });
    on<DuaPassed>((e, emit) {
      final c = state.of(e.slot);
      if (c.dua >= ZikrState.setOf(e.slot).duas.length) return null;
      return _put(emit, e.slot, c.at(c.dua + 1));
    });
    on<DuaBack>((e, emit) {
      final c = state.of(e.slot);
      if (c.dua == 0) return null;
      return _put(emit, e.slot, c.at(c.dua - 1));
    });
    on<FreeCounted>((e, emit) {
      if (state.freeFull) return null;
      return _save(
        emit,
        state.copyWith(
          free: state.free + 1,
          totals: {
            ...state.totals,
            state.phrase: (state.totals[state.phrase] ?? 0) + 1,
          },
        ),
      );
    });
    on<PhraseChosen>(
      (e, emit) => _save(emit, state.copyWith(phrase: e.index, free: 0)),
    );
    on<TargetChosen>(
      (e, emit) => _save(emit, state.copyWith(target: e.target)),
    );
    on<FreeReset>((e, emit) => _save(emit, state.copyWith(free: 0)));
  }

  final Store _store;
  static String _key(String day) => 'zikr:$day';

  ZikrState _load(String day) {
    // Phrase and target stay as they were. The counts start again.
    final fresh = ZikrState(
      day: day,
      phrase: state.phrase,
      target: state.target,
    );
    final s = _store.read(_key(day));
    if (s == null) return fresh;
    try {
      return ZikrState.fromJson(day, jsonDecode(s) as Map<String, dynamic>);
    } on Object {
      return fresh;
    }
  }

  Future<void> _put(Emitter<ZikrState> emit, String slot, ZikrCount c) =>
      _save(emit, state.copyWith(sets: {...state.sets, slot: c}));

  Future<void> _save(Emitter<ZikrState> emit, ZikrState s) {
    emit(s);
    return _store.write(_key(s.day), jsonEncode(s.toJson()));
  }
}
