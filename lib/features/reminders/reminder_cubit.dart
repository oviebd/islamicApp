import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_clock.dart';
import '../../data/prayer_repository.dart';
import '../../data/reminder_repository.dart';
import '../../data/reminders.dart';
import '../../data/settings.dart';
import '../settings/settings_bloc.dart';

/// Keeps the reminders of the phone equal to the settings. The state says
/// whether the phone allows them; null until it has answered.
class ReminderCubit extends Cubit<bool?> {
  ReminderCubit(this._phone, this._prayers, this._settings, this._clock)
    : super(null) {
    _sub = _settings.stream.listen((_) => sync());
  }

  final ReminderRepository _phone;
  final PrayerRepository _prayers;
  final SettingsBloc _settings;
  final AppClock _clock;
  late final StreamSubscription<Settings> _sub;
  bool _busy = false, _again = false;

  Future<void> open(void Function(String path) onOpen) async {
    await _phone.open(onOpen);
    await sync();
  }

  Future<void> ask() async {
    await _phone.ask();
    await sync();
  }

  int get limit => _phone.limit;

  Future<void> test() => _phone.test();

  /// Plans again. Calls that come while it works lead to one more round.
  Future<void> sync() async {
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      do {
        _again = false;
        final ok = await _phone.allowed();
        if (isClosed) return;
        emit(ok);
        await _phone.replace(
          ok && _settings.state.onboarded
              ? planReminders(
                  _clock.now(),
                  _settings.state,
                  _prayers,
                  limit: _phone.limit,
                )
              : const [],
        );
      } while (_again && !isClosed);
    } on Exception {
      // The phone refused. The next change or opening tries again.
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
