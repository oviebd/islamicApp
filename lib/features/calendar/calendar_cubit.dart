import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CalendarState extends Equatable {
  const CalendarState({this.day, this.list = false, this.weekly = false});

  /// The chosen day, or null for today.
  final DateTime? day;

  /// "Coming up" instead of the month.
  final bool list;

  /// Weekly fasts and Fridays stand in "Coming up" as well.
  final bool weekly;

  @override
  List<Object?> get props => [day, list, weekly];
}

/// Remembers the chosen day while other screens are open.
class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit() : super(const CalendarState());

  void choose(DateTime? day) =>
      emit(CalendarState(day: day, list: state.list, weekly: state.weekly));
  void show({required bool list}) =>
      emit(CalendarState(day: state.day, list: list, weekly: state.weekly));
  void showWeekly(bool weekly) =>
      emit(CalendarState(day: state.day, list: state.list, weekly: weekly));
}
