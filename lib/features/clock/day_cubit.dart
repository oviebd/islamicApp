import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/app_clock.dart';
import '../../data/day_view.dart';
import '../../data/prayer_repository.dart';
import '../../data/settings.dart';
import '../settings/settings_bloc.dart';
import '../../l10n/content.dart';

/// Rebuilds the [DayView] every minute, and at once when a setting changes.
class DayCubit extends Cubit<DayView> {
  DayCubit(this._clock, this._repo, this._settings)
    : super(DayView.at(_clock.now(), _settings.state, _repo)) {
    _sub = _settings.stream.listen((_) => refresh());
    if (!_clock.isFixed) _wait();
  }

  final AppClock _clock;
  final PrayerRepository _repo;
  final SettingsBloc _settings;
  late final StreamSubscription<Settings> _sub;
  Timer? _timer;

  tz.TZDateTime inCity(DateTime t) => _repo.inCity(_settings.state, t);

  /// The chosen city, when its clock is not the clock of the phone.
  String? get elsewhere {
    final phone = _clock.phoneOffset;
    return phone == null || phone == state.now.timeZoneOffset
        ? null
        : _settings.state.city.name.tx;
  }

  PrayerDay dayOf(DateTime d) =>
      _repo.day(_settings.state, d.year, d.month, d.day);

  void refresh() => emit(DayView.at(_clock.now(), _settings.state, _repo));

  void _wait() {
    final n = _clock.now();
    _timer = Timer(
      Duration(milliseconds: 60000 - n.second * 1000 - n.millisecond + 20),
      () {
        refresh();
        _wait();
      },
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _sub.cancel();
    return super.close();
  }
}
