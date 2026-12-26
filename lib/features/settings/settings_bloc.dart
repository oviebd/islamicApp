import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/cities.dart';
import '../../data/settings.dart';

sealed class SettingsEvent {
  const SettingsEvent();
}

class CityChosen extends SettingsEvent {
  const CityChosen(this.city);
  final City city;
}

class MethodChosen extends SettingsEvent {
  const MethodChosen(this.method);
  final Method method;
}

class SchoolChosen extends SettingsEvent {
  const SchoolChosen(this.school);
  final School school;
}

class AsrChosen extends SettingsEvent {
  const AsrChosen({required this.later});
  final bool later;
}

class PrayerAdjusted extends SettingsEvent {
  const PrayerAdjusted(this.prayer, this.by);
  final Prayer prayer;
  final int by;
}

class JamaahAdjusted extends SettingsEvent {
  const JamaahAdjusted(this.prayer, this.by);
  final Prayer prayer;
  final int by;
}

class TimesReset extends SettingsEvent {
  const TimesReset();
}

/// Adds or drops an amol. A fourth is not added.
class AmolToggled extends SettingsEvent {
  const AmolToggled(this.id);
  final String id;
}

class LookChosen extends SettingsEvent {
  const LookChosen(this.look);
  final Look look;
}

class ReminderToggled extends SettingsEvent {
  const ReminderToggled(this.id);
  final String id;
}

class AllPrayerRemindersSet extends SettingsEvent {
  const AllPrayerRemindersSet({required this.on});
  final bool on;
}

class SuhoorAlarmToggled extends SettingsEvent {
  const SuhoorAlarmToggled();
}

/// Morning and evening adhkar together, as the first open asks it.
class ZikrRemindersSet extends SettingsEvent {
  const ZikrRemindersSet({required this.on});
  final bool on;
}

/// The evening before one day, whatever the rule for such days is.
class DayReminderSet extends SettingsEvent {
  const DayReminderSet(this.day, {required this.on});
  final String day;
  final bool on;
}

/// [add] takes the place of [out] among the three.
class AmolSwapped extends SettingsEvent {
  const AmolSwapped({required this.out, required this.add});
  final String out, add;
}

class AmolMovedUp extends SettingsEvent {
  const AmolMovedUp(this.id);
  final String id;
}

class ArabicSizeChosen extends SettingsEvent {
  const ArabicSizeChosen(this.size);
  final int size;
}

/// Follows the local sighting, by at most one day either way.
class HijriShifted extends SettingsEvent {
  const HijriShifted(this.days);
  final int days;
}

class VibrateToggled extends SettingsEvent {
  const VibrateToggled();
}

class SuhoorLeadChosen extends SettingsEvent {
  const SuhoorLeadChosen(this.minutes);
  final int minutes;
}

/// Fasting and prayer amols step back, and the suhoor alarm goes off duty.
class PauseStarted extends SettingsEvent {
  const PauseStarted(this.pause);
  final Pause pause;
}

class PauseEnded extends SettingsEvent {
  const PauseEnded();
}

class OnboardingFinished extends SettingsEvent {
  const OnboardingFinished();
}

class SettingsBloc extends Bloc<SettingsEvent, Settings> {
  SettingsBloc(this._repo) : super(_repo.load()) {
    on<CityChosen>((e, emit) => _set(emit, state.copyWith(city: e.city)));
    on<MethodChosen>((e, emit) => _set(emit, state.copyWith(method: e.method)));
    on<SchoolChosen>(
      (e, emit) => _set(
        emit,
        state.copyWith(school: e.school, laterAsr: e.school == School.hanafi),
      ),
    );
    on<AsrChosen>((e, emit) => _set(emit, state.copyWith(laterAsr: e.later)));
    on<PrayerAdjusted>((e, emit) {
      final v = (state.adjustOf(e.prayer) + e.by).clamp(-30, 30);
      return _set(emit, state.copyWith(adjust: {...state.adjust, e.prayer: v}));
    });
    on<JamaahAdjusted>((e, emit) {
      final v = ((state.jamaah[e.prayer] ?? 0) + e.by).clamp(0, 60);
      return _set(emit, state.copyWith(jamaah: {...state.jamaah, e.prayer: v}));
    });
    on<TimesReset>(
      (e, emit) => _set(
        emit,
        state.copyWith(adjust: const {}, jamaah: Settings.defaultJamaah),
      ),
    );
    on<AmolToggled>((e, emit) {
      final t = state.three;
      if (t.contains(e.id)) {
        return _set(emit, state.copyWith(three: [...t]..remove(e.id)));
      }
      if (t.length < 3) {
        return _set(emit, state.copyWith(three: [...t, e.id]));
      }
    });
    on<LookChosen>((e, emit) => _set(emit, state.copyWith(look: e.look)));
    on<ReminderToggled>((e, emit) {
      final r = {...state.reminders};
      if (!r.remove(e.id)) r.add(e.id);
      return _set(emit, state.copyWith(reminders: r));
    });
    on<AllPrayerRemindersSet>((e, emit) {
      final all = Prayer.values.map((p) => p.name);
      final r = {...state.reminders};
      e.on ? r.addAll(all) : r.removeAll(all);
      return _set(emit, state.copyWith(reminders: r));
    });
    on<SuhoorAlarmToggled>(
      (e, emit) => _set(emit, state.copyWith(suhoorAlarm: !state.suhoorAlarm)),
    );
    on<ZikrRemindersSet>((e, emit) {
      const both = {'morning', 'evening'};
      final r = state.reminders;
      return _set(
        emit,
        state.copyWith(reminders: e.on ? {...r, ...both} : r.difference(both)),
      );
    });
    on<DayReminderSet>(
      (e, emit) => _set(emit, state.copyWith(days: {...state.days, e.day: e.on})),
    );
    on<AmolSwapped>(
      (e, emit) => _set(
        emit,
        state.copyWith(
          three: [for (final id in state.three) id == e.out ? e.add : id],
        ),
      ),
    );
    on<AmolMovedUp>((e, emit) {
      final t = [...state.three], i = t.indexOf(e.id);
      if (i < 1) return null;
      t
        ..removeAt(i)
        ..insert(i - 1, e.id);
      return _set(emit, state.copyWith(three: t));
    });
    on<ArabicSizeChosen>(
      (e, emit) => _set(emit, state.copyWith(arabicSize: e.size.clamp(0, 4))),
    );
    on<HijriShifted>(
      (e, emit) => _set(emit, state.copyWith(hijriShift: e.days.clamp(-1, 1))),
    );
    on<VibrateToggled>(
      (e, emit) => _set(emit, state.copyWith(vibrate: !state.vibrate)),
    );
    on<SuhoorLeadChosen>(
      (e, emit) => _set(emit, state.copyWith(suhoorLead: e.minutes)),
    );
    on<PauseStarted>(
      (e, emit) => _set(
        emit,
        state.copyWith(pause: () => e.pause, suhoorAlarm: false),
      ),
    );
    on<PauseEnded>((e, emit) => _set(emit, state.copyWith(pause: () => null)));
    on<OnboardingFinished>(
      (e, emit) => _set(emit, state.copyWith(onboarded: true)),
    );
  }

  final SettingsRepository _repo;

  Future<void> _set(Emitter<Settings> emit, Settings s) {
    emit(s);
    return _repo.save(s);
  }
}
