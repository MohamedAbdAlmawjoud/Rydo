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

      // Show the marker and move the camera immediately...
      emit(state.copyWith(status: MapStatus.ready, start: position));

      // ...then fill in the place name when it arrives.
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

  /// A failed name lookup should never break the app.
  Future<String> _placeName(LatLng point) async {
    try {
      return await _geocoding.reverse(point);
    } catch (_) {
      return 'Unknown place';
    }
  }
}