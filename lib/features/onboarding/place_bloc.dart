import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_clock.dart';
import '../../data/cities.dart';
import '../../data/city_repository.dart';
import '../../data/location_repository.dart';

sealed class PlaceEvent {
  const PlaceEvent();
}

class CitySearched extends PlaceEvent {
  const CitySearched(this.query);
  final String query;
}

class LocationAsked extends PlaceEvent {
  const LocationAsked();
}

enum Finding { idle, looking, found, refused, refusedForGood, failed }

class PlaceState extends Equatable {
  const PlaceState({
    this.query = '',
    this.found = cities,
    this.finding = Finding.idle,
    this.here,
  });

  final String query;
  final List<City> found;
  final Finding finding;

  /// Where the phone is, once found.
  final City? here;

  @override
  List<Object?> get props => [query, found, finding, here];
}

class PlaceBloc extends Bloc<PlaceEvent, PlaceState> {
  PlaceBloc(this._cities, this._location, this._clock)
    : super(const PlaceState()) {
    _cities.open().ignore();
    on<CitySearched>((e, emit) async {
      _latest = e.query;
      final index = await _cities.open();
      // Letters typed while the list was opening make this answer old.
      if (e.query != _latest) return;
      emit(
        PlaceState(
          query: e.query,
          found: e.query.trim().isEmpty ? cities : index.search(e.query),
          finding: state.finding,
          here: state.here,
        ),
      );
    });
    on<LocationAsked>((e, emit) async {
      if (state.finding == Finding.looking) return;
      emit(
        PlaceState(
          query: state.query,
          found: state.found,
          finding: Finding.looking,
        ),
      );
      final place = await _location.find();
      final index = await _cities.open();
      emit(switch (place) {
        PlaceFound(:final lat, :final lon) => PlaceState(
          finding: Finding.found,
          here: index.nearest(
            lat,
            lon,
            now: _clock.now(),
            offset: _clock.now().toLocal().timeZoneOffset,
          ),
        ),
        PlaceRefused(:final forGood) => PlaceState(
          query: state.query,
          found: state.found,
          finding: forGood ? Finding.refusedForGood : Finding.refused,
        ),
        PlaceUnknown() => PlaceState(
          query: state.query,
          found: state.found,
          finding: Finding.failed,
        ),
      });
    });
  }

  final CityRepository _cities;
  final LocationRepository _location;
  final AppClock _clock;
  String _latest = '';
}
