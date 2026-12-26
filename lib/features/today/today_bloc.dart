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

/// Marks something done, and leaves it done if it already was.
class AmolDone extends TodayEvent {
  const AmolDone(this.id);
  final String id;
}

/// Marks or clears several at once: one fast can count for two reasons.
class AmolsMarked extends TodayEvent {
  const AmolsMarked(this.ids, {required this.done});
  final Set<String> ids;
  final bool done;
}

/// A tap that may belong to another day, from a widget on the home screen.
class DayTicked extends TodayEvent {
  const DayTicked(this.day, this.id);
  final String day, id;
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
    on<AmolTicked>((e, emit) => _flip(emit, e.id));
    on<AmolsMarked>(
      (e, emit) => _save(
        emit,
        e.done ? {...state.done, ...e.ids} : state.done.difference(e.ids),
      ),
    );
    on<DayTicked>((e, emit) {
      if (e.day == state.day) return _flip(emit, e.id);
      final s = _store.read(_key(e.day));
      final d = s == null
          ? <String>{}
          : (jsonDecode(s) as List).cast<String>().toSet();
      if (!d.remove(e.id)) d.add(e.id);
      return _store.write(_key(e.day), jsonEncode(d.toList()));
    });
    on<AmolDone>((e, emit) => _save(emit, {...state.done, e.id}));
  }

  final Store _store;

  Future<void> _flip(Emitter<TodayState> emit, String id) {
    final d = {...state.done};
    if (!d.remove(id)) d.add(id);
    return _save(emit, d);
  }

  Future<void> _save(Emitter<TodayState> emit, Set<String> done) {
    emit(TodayState(day: state.day, done: done));
    return _store.write(_key(state.day), jsonEncode(done.toList()));
  }

  static String _key(String day) => 'done:$day';
}
