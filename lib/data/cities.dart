import 'package:equatable/equatable.dart';

class City extends Equatable {
  const City(this.id, this.name, this.country, this.lat, this.lon, this.zone);

  final String id, name, country, zone;
  final double lat, lon;

  @override
  List<Object?> get props => [id];
}

/// The first list. A full list with search replaces it in a later phase.
const cities = [
  City('london', 'London', 'United Kingdom', 51.5074, -0.1278, 'Europe/London'),
  City('new-york', 'New York', 'United States', 40.7128, -74.006, 'America/New_York'),
  City('istanbul', 'Istanbul', 'Türkiye', 41.0082, 28.9784, 'Europe/Istanbul'),
  City('dhaka', 'Dhaka', 'Bangladesh', 23.8103, 90.4125, 'Asia/Dhaka'),
  City('kuala-lumpur', 'Kuala Lumpur', 'Malaysia', 3.139, 101.6869, 'Asia/Kuala_Lumpur'),
  City('cape-town', 'Cape Town', 'South Africa', -33.9249, 18.4241, 'Africa/Johannesburg'),
];

City cityById(String id) =>
    cities.firstWhere((c) => c.id == id, orElse: () => cities.first);
