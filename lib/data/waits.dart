import 'package:equatable/equatable.dart';
import 'package:timezone/timezone.dart' as tz;

import 'prayer_repository.dart';
import '../l10n/l10n.dart';

/// The three moments of a day when voluntary prayer is not prayed (Muslim 831).
enum WaitKind {
  rising,
  highest,
  setting;

  String get label => switch (this) {
    rising => tr.waitRising,
    highest => tr.waitHighest,
    setting => tr.waitSetting,
  };

  String get says => switch (this) {
    rising => tr.waitRisingSays,
    highest => tr.waitHighestSays,
    setting => tr.waitSettingSays,
  };
}

class Wait extends Equatable {
  const Wait(this.kind, this.from, this.to);

  final WaitKind kind;
  final tz.TZDateTime from, to;

  bool holds(DateTime t) => !t.isBefore(from) && t.isBefore(to);

  @override
  List<Object?> get props => [kind, from, to];
}

// The hadith gives no minutes. These wait for a reviewer, and the screens call
// the times "about".
const afterSunrise = Duration(minutes: 20);
const beforeNoon = Duration(minutes: 10);
const beforeSunset = Duration(minutes: 15);

List<Wait> waitsOf(PrayerDay d) => [
  Wait(WaitKind.rising, d.sunrise, d.sunrise.add(afterSunrise)),
  Wait(WaitKind.highest, d.dhuhr.subtract(beforeNoon), d.dhuhr),
  Wait(WaitKind.setting, d.maghrib.subtract(beforeSunset), d.maghrib),
];

Wait? waitAt(PrayerDay d, DateTime t) {
  for (final w in waitsOf(d)) {
    if (w.holds(t)) return w;
  }
  return null;
}
