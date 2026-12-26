import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;

import 'cities.dart';

/// The 69,000 places of 5000 people or more, from GeoNames (CC BY 4.0). It is
/// inside the app, so searching sends nothing anywhere.
class CityRepository {
  CityRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// With the list already read. For tests.
  CityRepository.ready(CityIndex index)
    : _bundle = rootBundle,
      _index = Future.value(index);

  final AssetBundle _bundle;
  Future<CityIndex>? _index;

  Future<CityIndex> open() => _index ??= _bundle
      .loadString('assets/data/cities.txt', cache: false)
      .then((text) => compute(CityIndex.parse, text));
}

class CityIndex {
  CityIndex._(this._all, this._names, this._keys);

  final List<City> _all;

  /// Lower case name, and other spellings between commas.
  final List<String> _names, _keys;

  List<City> get all => _all;

  /// Lines are sorted by population, largest first.
  static CityIndex parse(String text) {
    final lines = text.split('\n');
    final zones = lines[0].split('|'), countries = lines[1].split('|');
    final all = <City>[], names = <String>[], keys = <String>[];
    for (final line in lines.skip(2)) {
      if (line.isEmpty) continue;
      final f = line.split('|');
      final country = countries[int.parse(f[3])];
      final where = [f[2], country].where((x) => x.isNotEmpty).join(', ');
      all.add(
        City(
          f[0],
          f[1],
          where,
          double.parse(f[4]),
          double.parse(f[5]),
          zones[int.parse(f[6])],
        ),
      );
      names.add(f[1].toLowerCase());
      keys.add(',${f[7]},');
    }
    return CityIndex._(all, names, keys);
  }

  /// Names that start with [query] or have it as another spelling come first,
  /// then spellings that start with it, then names that hold it. A comma narrows by country or state: "Springfield, ill".
  List<City> search(String query, {int limit = 20}) {
    final parts = query.toLowerCase().split(',').map((x) => x.trim()).toList();
    final q = parts.first;
    if (q.isEmpty) return const [];
    final where = parts.length > 1 ? parts[1] : '';
    final ranks = [<City>[], <City>[], <City>[]];
    for (var i = 0; i < _all.length; i++) {
      final n = _names[i];
      final int rank;
      if (n.startsWith(q) || _keys[i].contains(',$q,')) {
        rank = 0;
      } else if (_keys[i].contains(',$q')) {
        rank = 1;
      } else if (n.contains(q)) {
        rank = 2;
      } else {
        continue;
      }
      if (!_all[i].country.toLowerCase().contains(where)) {
        continue;
      }
      if (ranks[rank].length < limit) ranks[rank].add(_all[i]);
    }
    return ranks.expand((x) => x).take(limit).toList();
  }

  /// The place to name for a position, keeping the exact position for the times.
  /// Near a border the closest town can be in another time zone, so a town
  /// within 100 km that has the same clock as the phone wins.
  City nearest(double lat, double lon, {DateTime? now, Duration? offset}) {
    City? best, same;
    var bestKm = double.infinity, sameKm = 100.0;
    for (final c in _all) {
      if ((c.lat - lat).abs() > 1.5 && best != null && bestKm < 100) continue;
      final km = distanceKm(lat, lon, c.lat, c.lon);
      if (km < bestKm) (best, bestKm) = (c, km);
      if (offset != null && km < sameKm) {
        final at = tz.TZDateTime.from(
          now ?? DateTime.now(),
          tz.getLocation(c.zone),
        );
        if (at.timeZoneOffset == offset) (same, sameKm) = (c, km);
      }
    }
    return (same ?? best!).at(lat, lon);
  }
}

double distanceKm(double lat1, double lon1, double lat2, double lon2) {
  const r = math.pi / 180;
  final a =
      math.pow(math.sin((lat2 - lat1) * r / 2), 2) +
      math.cos(lat1 * r) *
          math.cos(lat2 * r) *
          math.pow(math.sin((lon2 - lon1) * r / 2), 2);
  return 2 * 6371 * math.asin(math.sqrt(a));
}
