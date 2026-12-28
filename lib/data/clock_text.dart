import '../l10n/l10n.dart';

/// "4:33 PM", "12:05 AM" at midnight and "12:17 PM" at noon. The space does not
/// break, so AM and PM never stand alone on the next line.
String clock12(int hour, int minute) =>
    '${clockShort(hour, minute)}\u00A0${hour < 12 ? 'AM' : 'PM'}';

/// "4:33", for a table where AM or PM has no room.
String clockShort(int hour, int minute) => digits(
  '${hour % 12 == 0 ? 12 : hour % 12}:${minute.toString().padLeft(2, '0')}',
);
