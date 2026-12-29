import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/review_repository.dart';
import '../../data/settings.dart';

class ReviewState extends Equatable {
  const ReviewState({this.days = 0, this.last = '', this.asked = false});

  /// Days the app was opened on, and the latest of them.
  final int days;
  final String last;
  final bool asked;

  @override
  List<Object?> get props => [days, last, asked];
}

/// Asks for a rating once, after the app has been used for a while. The person
/// can also go to the store whenever they like.
class ReviewCubit extends Cubit<ReviewState> {
  ReviewCubit(this._store, this._repo) : super(_load(_store));

  static const askAfterDays = 10;
  static const _key = 'review';

  final Store _store;
  final ReviewRepository _repo;

  bool get canOpenStore => _repo.canOpenStore;

  Future<void> openStore() => _repo.openStore();

  /// The app was opened on this to-do day.
  Future<void> used(String day) async {
    if (day == state.last) return;
    await _save(
      ReviewState(days: state.days + 1, last: day, asked: state.asked),
    );
  }

  /// A quiet moment. Nothing is asked in a pause.
  Future<void> offer({required bool resting}) async {
    if (resting || state.asked || state.days < askAfterDays) return;
    final before = state;
    // Written first, so a second call cannot ask again.
    await _save(ReviewState(days: before.days, last: before.last, asked: true));
    if (!await _repo.ask()) await _save(before);
  }

  Future<void> _save(ReviewState s) {
    emit(s);
    return _store.write(
      _key,
      jsonEncode({'days': s.days, 'last': s.last, 'asked': s.asked}),
    );
  }

  static ReviewState _load(Store store) {
    final text = store.read(_key);
    if (text == null) return const ReviewState();
    final j = jsonDecode(text) as Map<String, dynamic>;
    return ReviewState(
      days: j['days'] as int,
      last: j['last'] as String,
      asked: j['asked'] as bool,
    );
  }
}
