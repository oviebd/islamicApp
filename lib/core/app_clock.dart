/// The time. Tests and screenshots can hold it still.
class AppClock {
  const AppClock([this._fixed, this._phoneOffset]);

  /// Reads `--dart-define=FIXED_NOW=2027-01-21T15:05:00Z`.
  factory AppClock.fromEnvironment() {
    const v = String.fromEnvironment('FIXED_NOW');
    return AppClock(v.isEmpty ? null : DateTime.parse(v).toUtc());
  }

  final DateTime? _fixed;
  final Duration? _phoneOffset;

  DateTime now() => _fixed ?? DateTime.now().toUtc();

  /// How far the phone's own clock is from UTC. Unknown when time is held still.
  Duration? get phoneOffset =>
      _fixed == null ? DateTime.now().timeZoneOffset : _phoneOffset;

  bool get isFixed => _fixed != null;
}
