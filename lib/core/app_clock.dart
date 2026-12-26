/// The time. Tests and screenshots can hold it still.
class AppClock {
  const AppClock([this._fixed]);

  /// Reads `--dart-define=FIXED_NOW=2027-01-21T15:05:00Z`.
  factory AppClock.fromEnvironment() {
    const v = String.fromEnvironment('FIXED_NOW');
    return AppClock(v.isEmpty ? null : DateTime.parse(v).toUtc());
  }

  final DateTime? _fixed;

  DateTime now() => _fixed ?? DateTime.now().toUtc();
  bool get isFixed => _fixed != null;
}
