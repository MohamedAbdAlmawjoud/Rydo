import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/utils/exceptions.dart';
import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  MapCubit(this._location) : super(const MapState());

  final LocationService _location;

  Future<void> init() async {
    emit(state.copyWith(status: MapStatus.locating));
    try {
      final position = await _location.getCurrentLocation();
      if (isClosed) return;
      emit(state.copyWith(status: MapStatus.ready, start: position));
    } on LocationPermissionException {
      if (isClosed) return;
      emit(state.copyWith(status: MapStatus.permissionDenied));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: MapStatus.error, error: e.toString()));
    }
  }
}