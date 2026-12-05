import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/services/geocoding_service.dart';
import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/services/routing_service.dart';
import 'package:rydo/core/utils/exceptions.dart';

import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  MapCubit(this._location, this._geocoding, this._routing)
    : super(const MapState());

  final LocationService _location;
  final GeocodingService _geocoding;
  final RoutingService _routing;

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
    final start = state.start;
    if (start == null) return;

    emit(
      state
          .withDestination(point, name: name)
          .copyWith(status: MapStatus.routing),
    );

    if (name == null) unawaited(_resolveDestinationName(point));

    try {
      final route = await _routing.getShortestRoute(start, point);
      if (isClosed || state.destination != point) return;
      emit(state.copyWith(status: MapStatus.routed, route: route));
    } catch (e) {
      if (isClosed || state.destination != point) return;
      emit(
        state.copyWith(
          status: MapStatus.routeError,
          error: _routeErrorMessage(e),
        ),
      );
    }
  }

  Future<void> retryRoute() async {
    final destination = state.destination;
    if (destination == null) return;
    await selectDestination(destination, name: state.destinationName);
  }

  Future<void> search(String query) async {
    final text = query.trim();
    if (text.isEmpty) {
      clearSearch();
      return;
    }

    emit(
      state.copyWith(
        searchStatus: SearchStatus.searching,
        searchResults: const [],
      ),
    );
    try {
      final results = await _geocoding.search(text, near: state.start);
      if (isClosed) return;
      emit(
        state.copyWith(searchStatus: SearchStatus.done, searchResults: results),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          searchStatus: SearchStatus.failed,
          searchResults: const [],
        ),
      );
    }
  }

  void clearSearch() => emit(
    state.copyWith(searchStatus: SearchStatus.idle, searchResults: const []),
  );

  /// Removes the destination, the route, and the search results.
  void clear() => emit(state.withoutDestination());

  Future<void> _resolveDestinationName(LatLng point) async {
    final resolved = await _placeName(point);
    if (isClosed || state.destination != point) return;
    // `error: state.error` keeps a route error message from being cleared.
    emit(state.copyWith(destinationName: resolved, error: state.error));
  }

  /// A failed name lookup should never break the app.
  Future<String> _placeName(LatLng point) async {
    try {
      return await _geocoding.reverse(point);
    } catch (_) {
      return 'Unknown place';
    }
  }

  String _routeErrorMessage(Object e) {
    if (e is RouteNotFoundException) {
      return 'No route found between these places.';
    }
    return 'Could not get the route. Check your connection and try again.';
  }
}
