import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/jamaah.dart';
import '../../data/cities.dart';
import '../../data/hijri_date.dart';
import '../../data/own_amol.dart';
import '../../data/prayer_way.dart';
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

/// Says when the mosque starts, or with null that it is not known.
class JamaahSet extends SettingsEvent {
  const JamaahSet(this.gathering, this.time);
  final Gathering gathering;
  final Jamaah? time;
}

class EarlyLeadChosen extends SettingsEvent {
  const EarlyLeadChosen(this.minutes);
  final int minutes;
}

class JamaahLeadChosen extends SettingsEvent {
  const JamaahLeadChosen(this.minutes);
  final int minutes;
}

class TimesReset extends SettingsEvent {
  const TimesReset();
}

/// Adds an amol to the list, or takes it off.
class AmolToggled extends SettingsEvent {
  const AmolToggled(this.id);
  final String id;
}

class LookChosen extends SettingsEvent {
  const LookChosen(this.look);
  final Look look;
}

class LanguageChosen extends SettingsEvent {
  const LanguageChosen(this.language);
  final AppLanguage language;
}

class ReminderToggled extends SettingsEvent {
  const ReminderToggled(this.id);
  final String id;
}

class AllPrayerRemindersSet extends SettingsEvent {
  const AllPrayerRemindersSet({required this.on});
  final bool on;
}

class DhikrTimesChosen extends SettingsEvent {
  const DhikrTimesChosen(this.times);
  final int times;
}

class SuhoorAlarmToggled extends SettingsEvent {
  const SuhoorAlarmToggled();
}

/// Morning and evening dhikr together, as the first open asks it.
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

/// [add] takes the place of [out] on the list.
class AmolSwapped extends SettingsEvent {
  const AmolSwapped({required this.out, required this.add});
  final String out, add;
}

class AmolMovedUp extends SettingsEvent {
  const AmolMovedUp(this.id);
  final String id;
}

class AmolMovedDown extends SettingsEvent {
  const AmolMovedDown(this.id);
  final String id;
}

/// Back on the list where it was, after a tap that was not meant.
class AmolPutBack extends SettingsEvent {
  const AmolPutBack(this.id, this.place);
  final String id;
  final int place;
}

/// Writes down an amol of the person's own. Without an id it is a new one,
/// and joins the list, in the place of [out] when that is given.
class OwnAmolSaved extends SettingsEvent {
  const OwnAmolSaved(this.amol, {required this.remind, this.out});
  final OwnAmol amol;
  final bool remind;
  final String? out;
}

/// It leaves the lists and stays quiet. The days it was done stay written.
class OwnAmolDeleted extends SettingsEvent {
  const OwnAmolDeleted(this.id);
  final String id;
}

class ArabicSizeChosen extends SettingsEvent {
  const ArabicSizeChosen(this.size);
  final int size;
}

/// Follows the local sighting, by at most one day either way from what is usual
/// in the city. The usual one is not kept as a choice, so it follows the city.
class HijriShifted extends SettingsEvent {
  const HijriShifted(this.days);
  final int days;
}

/// Keeps a dua for later, or lets it go.
class DuaSaved extends SettingsEvent {
  const DuaSaved(this.id);
  final String id;
}

/// How the person prays. Null leaves the question open again.
class WayChosen extends SettingsEvent {
  const WayChosen(this.part, this.choice);
  final WayPart part;
  final WayChoice? choice;
}

/// The whole way of a school, once a scholar has signed it.
class SchoolWayChosen extends SettingsEvent {
  const SchoolWayChosen(this.school);
  final School school;
}

class PosesToggled extends SettingsEvent {
  const PosesToggled();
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
    on<LanguageChosen>(
      (e, emit) => _set(emit, state.copyWith(language: e.language)),
    );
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
    on<JamaahSet>((e, emit) {
      final g = e.gathering, time = e.time;
      final all = {...state.jamaah}, reminders = {...state.reminders};
      if (time == null) {
        all.remove(g);
        reminders.remove(g.reminder);
      } else {
        // Whoever sets a time wants to hear of it. Moving it later leaves the
        // switch as it is.
        if (!all.containsKey(g)) reminders.add(g.reminder);
        all[g] = time;
      }
      return _set(emit, state.copyWith(jamaah: all, reminders: reminders));
    });
    on<DhikrTimesChosen>(
      (e, emit) => _set(emit, state.copyWith(dhikrTimes: e.times)),
    );
    on<EarlyLeadChosen>(
      (e, emit) => _set(emit, state.copyWith(earlyLead: e.minutes)),
    );
    on<JamaahLeadChosen>(
      (e, emit) => _set(emit, state.copyWith(jamaahLead: e.minutes)),
    );
    // The times of the mosque were typed in by hand, so they stay.
    on<TimesReset>((e, emit) => _set(emit, state.copyWith(adjust: const {})));
    on<AmolToggled>((e, emit) {
      final m = state.mine;
      return _list(
        emit,
        m.contains(e.id) ? ([...m]..remove(e.id)) : [...m, e.id],
      );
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
      (e, emit) =>
          _set(emit, state.copyWith(days: {...state.days, e.day: e.on})),
    );
    on<AmolSwapped>(
      (e, emit) => state.mine.contains(e.add)
          ? null
          : _list(emit, [
              for (final id in state.mine) id == e.out ? e.add : id,
            ]),
    );
    on<AmolMovedUp>((e, emit) => _move(emit, e.id, -1));
    on<AmolMovedDown>((e, emit) => _move(emit, e.id, 1));
    on<AmolPutBack>((e, emit) {
      final m = [...state.mine]..remove(e.id);
      return _list(emit, m..insert(e.place.clamp(0, m.length), e.id));
    });
    on<OwnAmolSaved>((e, emit) {
      final fresh = e.amol.id.isEmpty;
      final id = fresh ? _nextOwnId() : e.amol.id;
      final amol = e.amol.copyWith(id: id);
      final reminders = {...state.reminders}..remove(id);
      final s = state.copyWith(
        own: fresh
            ? [...state.own, amol]
            : [for (final o in state.own) o.id == id ? amol : o],
        reminders: {...reminders, if (e.remind) id},
      );
      if (!fresh) return _set(emit, s);
      return _list(
        emit,
        s.mine.contains(e.out)
            ? [for (final m in s.mine) m == e.out ? id : m]
            : [...s.mine, id],
        from: s,
      );
    });
    on<OwnAmolDeleted>(
      (e, emit) => _set(
        emit,
        state.copyWith(
          own: [
            for (final o in state.own)
              // Only the id stays, so it is never given to another amol.
              o.id == e.id ? OwnAmol(id: o.id, name: '', deleted: true) : o,
          ],
          mine: [...state.mine]..remove(e.id),
          retired: [...state.retired]..remove(e.id),
          reminders: {...state.reminders}..remove(e.id),
        ),
      ),
    );
    on<ArabicSizeChosen>(
      (e, emit) => _set(emit, state.copyWith(arabicSize: e.size.clamp(0, 4))),
    );
    on<HijriShifted>((e, emit) {
      if (!state.canShiftHijri(e.days)) return null;
      final usual = e.days == usualHijriShift(state.city.country);
      return _set(
        emit,
        state.copyWith(hijriChosen: () => usual ? null : e.days),
      );
    });
    on<VibrateToggled>(
      (e, emit) => _set(emit, state.copyWith(vibrate: !state.vibrate)),
    );
    on<WayChosen>(
      (e, emit) =>
          _set(emit, state.copyWith(way: state.way.choose(e.part, e.choice))),
    );
    on<SchoolWayChosen>(
      (e, emit) => _set(emit, state.copyWith(way: schoolWays[e.school])),
    );
    on<PosesToggled>(
      (e, emit) => _set(emit, state.copyWith(poses: !state.poses)),
    );
    on<DuaSaved>((e, emit) {
      final had = state.savedDuas.contains(e.id);
      final rest = state.savedDuas.where((id) => id != e.id);
      return _set(emit, state.copyWith(savedDuas: [if (!had) e.id, ...rest]));
    });
    on<SuhoorLeadChosen>(
      (e, emit) => _set(emit, state.copyWith(suhoorLead: e.minutes)),
    );
    on<PauseStarted>(
      (e, emit) =>
          _set(emit, state.copyWith(pause: () => e.pause, suhoorAlarm: false)),
    );
    on<PauseEnded>((e, emit) => _set(emit, state.copyWith(pause: () => null)));
    on<OnboardingFinished>(
      (e, emit) => _set(emit, state.copyWith(onboarded: true)),
    );
  }

  final SettingsRepository _repo;

  /// Sets the list, and remembers what left it. Trying things out during the
  /// first open leaves nothing behind.
  Future<void> _list(
    Emitter<Settings> emit,
    List<String> ids, {
    Settings? from,
  }) {
    final s = from ?? state;
    final mine = [
      for (final id in ids)
        if (s.amol(id).canPick) id,
    ];
    final left = [
      for (final id in s.mine)
        if (!mine.contains(id)) id,
    ];
    return _set(
      emit,
      s.copyWith(
        mine: mine,
        retired: s.onboarded
            ? [
                ...left,
                for (final id in s.retired)
                  if (!mine.contains(id) && !left.contains(id)) id,
              ]
            : const [],
      ),
    );
  }

  Future<void>? _move(Emitter<Settings> emit, String id, int by) {
    final m = [...state.mine], i = m.indexOf(id);
    if (i < 0 || i + by < 0 || i + by >= m.length) return null;
    m
      ..removeAt(i)
      ..insert(i + by, id);
    return _set(emit, state.copyWith(mine: m));
  }

  String _nextOwnId() {
    var n = 0;
    for (final o in state.own) {
      final k = int.tryParse(o.id.replaceFirst('own-', '')) ?? 0;
      if (k > n) n = k;
    }
    return 'own-${n + 1}';
  }

  Future<void> _set(Emitter<Settings> emit, Settings s) {
    emit(s);
    return _repo.save(s);
  }
}
