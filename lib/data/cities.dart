import 'package:equatable/equatable.dart';

class City extends Equatable {
  const City(this.id, this.name, this.country, this.lat, this.lon, this.zone);

  final String id, name, country, zone;
  final double lat, lon;

  City at(double lat, double lon) => City(id, name, country, lat, lon, zone);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'country': country,
    'lat': lat,
    'lon': lon,
    'zone': zone, //
  };

  static City? fromJson(Object? j) {
    if (j case {
      'id': final String id,
      'name': final String name,
      'country': final String country,
      'lat': final num lat,
      'lon': final num lon,
      'zone': final String zone,
    }) {
      return City(id, name, country, lat.toDouble(), lon.toDouble(), zone);
    }
    return null;
  }

  @override
  List<Object?> get props => [id, lat, lon];
}

const london = City(
  'london',
  'London',
  'United Kingdom',
  51.5074,
  -0.1278,
  'Europe/London',
);

/// Shown before anything is typed. The whole list is in [CityRepository].
const cities = [
  london,
  City(
    'new-york',
    'New York',
    'United States',
    40.7128,
    -74.006,
    'America/New_York',
  ),
  City('istanbul', 'Istanbul', 'Türkiye', 41.0082, 28.9784, 'Europe/Istanbul'),
  City('dhaka', 'Dhaka', 'Bangladesh', 23.8103, 90.4125, 'Asia/Dhaka'),
  City(
    'kuala-lumpur',
    'Kuala Lumpur',
    'Malaysia',
    3.139,
    101.6869,
    'Asia/Kuala_Lumpur',
  ),
  City(
    'cape-town',
    'Cape Town',
    'South Africa',
    -33.9249,
    18.4241,
    'Africa/Johannesburg',
  ),
];
