import 'package:geolocator/geolocator.dart';

sealed class Place {
  const Place();
}

class PlaceFound extends Place {
  const PlaceFound(this.lat, this.lon);
  final double lat, lon;
}

/// Not allowed by the person. [forGood] means the phone will not ask again.
class PlaceRefused extends Place {
  const PlaceRefused({this.forGood = false});
  final bool forGood;
}

/// Location is switched off, or the phone could not find itself.
class PlaceUnknown extends Place {
  const PlaceUnknown();
}

abstract interface class LocationRepository {
  Future<Place> find();
}

/// Asks the phone for an approximate place, once, and only on request.
class PhoneLocation implements LocationRepository {
  const PhoneLocation();

  @override
  Future<Place> find() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const PlaceUnknown();
      }
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      if (p == LocationPermission.denied) {
        return const PlaceRefused();
      }
      if (p == LocationPermission.deniedForever) {
        return const PlaceRefused(forGood: true);
      }
      final at =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 20),
            ),
          );
      return PlaceFound(at.latitude, at.longitude);
    } on Exception {
      return const PlaceUnknown();
    }
  }
}
