import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/settings.dart';

sealed class TodayEvent {
  const TodayEvent();
}

/// The to-do day changed at Fajr, or the screen opened.
class DayOpened extends TodayEvent {
  const DayOpened(this.day);
  final String day;
}

class AmolTicked extends TodayEvent {
  const AmolTicked(this.id);
  final String id;
}

class TodayState extends Equatable {
  const TodayState({this.day = '', this.done = const {}});

  /// For example 2027-01-21.
  final String day;
  final Set<String> done;

  @override
  List<Object?> get props => [day, done];
}

/// Which amols are done today. Each day is stored under its own key, so This
/// week can read the past later.
class TodayBloc extends Bloc<TodayEvent, TodayState> {
  TodayBloc(this._store) : super(const TodayState()) {
    on<DayOpened>((e, emit) {
      if (e.day == state.day) return;
      final s = _store.read(_key(e.day));
      emit(
        TodayState(
          day: e.day,
          done: s == null ? {} : (jsonDecode(s) as List).cast<String>().toSet(),
        ),
      );
    });
    on<AmolTicked>((e, emit) async {
      final d = {...state.done};
      if (!d.remove(e.id)) d.add(e.id);
      emit(TodayState(day: state.day, done: d));
      await _store.write(_key(state.day), jsonEncode(d.toList()));
    });
  }

  final Store _store;
  static String _key(String day) => 'done:$day';
}
