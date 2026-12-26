enum AmolKind { fast, prayer, zikr }

/// The short form used on first open and Today. The full list with references
/// arrives with the Calendar phase.
class Amol {
  const Amol(this.id, this.name, this.when, this.kind);

  final String id, name, when;
  final AmolKind kind;
}

const amols = [
  Amol('evening', 'Evening adhkar', 'After Asr, until Maghrib', AmolKind.zikr),
  Amol('witr', 'Witr', 'After Isha, until Fajr', AmolKind.prayer),
  Amol('fasting', 'Monday and Thursday fast', 'Monday and Thursday', AmolKind.fast),
  Amol('white-days', 'White Days fast', '13, 14 and 15 of each lunar month', AmolKind.fast),
  Amol('duha', 'Duha', 'After sunrise, before Dhuhr', AmolKind.prayer),
  Amol('tahajjud', 'Tahajjud', 'Night, best in the last third', AmolKind.prayer),
];

Amol amolById(String id) => amols.firstWhere((a) => a.id == id);
