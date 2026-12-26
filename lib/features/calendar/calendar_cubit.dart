import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CalendarState extends Equatable {
  const CalendarState({this.day, this.list = false});

  /// The chosen day, or null for today.
  final DateTime? day;

  /// "Coming up" instead of the month.
  final bool list;

  @override
  List<Object?> get props => [day, list];
}

/// Remembers the chosen day while other screens are open.
class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit() : super(const CalendarState());

  void choose(DateTime? day) => emit(CalendarState(day: day, list: state.list));
  void show({required bool list}) =>
      emit(CalendarState(day: state.day, list: list));
}
