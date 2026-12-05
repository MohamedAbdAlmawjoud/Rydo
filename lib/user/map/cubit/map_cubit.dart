import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/services/geocoding_service.dart';
import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/utils/exceptions.dart';
import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  MapCubit(this._location, this._geocoding) : super(const MapState());

  final LocationService _location;
  final GeocodingService _geocoding;

  Future<void> init() async {
    emit(state.copyWith(status: MapStatus.locating));
    try {
      final position = await _location.getCurrentLocation();
      if (isClosed) return;

      emit(state.copyWith(status: MapStatus.ready, start: position));

      final name = await _placeName(position);
      if (isClosed) return;
      emit(state.copyWith(startName: name));
    } on LocationPermissionException {
      if (isClosed) return;
      emit(state.copyWith(status: MapStatus.permissionDenied));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: MapStatus.error, error: e.toString()));
    }
  }

  Future<void> selectDestination(LatLng point, {String? name}) async {
    if (state.start == null) return;

    emit(state.withDestination(point, name: name));
    if (name != null) return;

    final resolved = await _placeName(point);
    if (isClosed || state.destination != point) return;
    emit(state.copyWith(destinationName: resolved));
  }

  Future<void> search(String query) async {
    final text = query.trim();
    if (text.isEmpty) {
      clearSearch();
      return;
    }

    emit(state.copyWith(
      searchStatus: SearchStatus.searching,
      searchResults: const [],
    ));
    try {
      final results = await _geocoding.search(text, near: state.start);
      if (isClosed) return;
      emit(state.copyWith(
        searchStatus: SearchStatus.done,
        searchResults: results,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
        searchStatus: SearchStatus.failed,
        searchResults: const [],
      ));
    }
  }

  void clearSearch() => emit(state.copyWith(
        searchStatus: SearchStatus.idle,
        searchResults: const [],
      ));

  
  void clear() => emit(state.withoutDestination());

  
  Future<String> _placeName(LatLng point) async {
    try {
      return await _geocoding.reverse(point);
    } catch (_) {
      return 'Unknown place';
    }
  }
}