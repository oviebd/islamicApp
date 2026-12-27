import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/day_view.dart';
import '../../data/settings.dart';

/// What was done on whole weeks from a Monday, the current week last.
class WeekState extends Equatable {
  const WeekState(this.monday, this.done);
  final DateTime monday;
  final List<Set<String>> done;

  DateTime day(int i) =>
      DateTime.utc(monday.year, monday.month, monday.day + i);

  /// Where the Monday of the current week stands.
  int get thisWeek => done.length - 7;

  /// The set after prayer is marked once for each prayer.
  bool has(String id, int i) => id == 'after'
      ? done[i].any((x) => x.startsWith('after-'))
      : done[i].contains(id);

  /// The same weeks with day [i] read from somewhere fresher.
  WeekState withDay(int i, Set<String> set) => WeekState(monday, [
    for (var n = 0; n < done.length; n++) n == i ? set : done[n],
  ]);

  @override
  List<Object?> get props => [monday, done];
}

/// Reads and corrects past days. Today itself belongs to TodayBloc.
class WeekCubit extends Cubit<WeekState> {
  WeekCubit(this._store, DateTime today) : super(_read(_store, today));
  final Store _store;

  static const weeks = 4;

  static WeekState _read(Store store, DateTime today) {
    final monday = DateTime.utc(
      today.year,
      today.month,
      today.day - today.weekday + 1 - 7 * (weeks - 1),
    );
    return WeekState(monday, [
      for (var i = 0; i < 7 * weeks; i++)
        _day(store, DateTime.utc(monday.year, monday.month, monday.day + i)),
    ]);
  }

  static Set<String> _day(Store store, DateTime d) {
    final s = store.read('done:${dayKeyOf(d)}');
    if (s == null) return {};
    try {
      return (jsonDecode(s) as List).cast<String>().toSet();
    } on Object {
      return {};
    }
  }

  Future<void> correct(String id, int i) {
    final set = {...state.done[i]};
    if (state.has(id, i)) {
      set.removeWhere(
        (x) => x == id || (id == 'after' && x.startsWith('after-')),
      );
    } else {
      set.add(id == 'after' ? 'after-isha' : id);
    }
    emit(state.withDay(i, set));
    return _store.write(
      'done:${dayKeyOf(state.day(i))}',
      jsonEncode(set.toList()),
    );
  }

  void refresh(DateTime today) => emit(_read(_store, today));
}
