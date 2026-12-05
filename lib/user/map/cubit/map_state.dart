import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/models/place.dart';
import 'package:rydo/core/models/route_result.dart';

enum MapStatus {
  initial,
  locating,
  ready,
  routing,
  routed,
  routeError,
  permissionDenied,
  error,
}

enum SearchStatus { idle, searching, done, failed }

class MapState extends Equatable {
  const MapState({
    this.status = MapStatus.initial,
    this.start,
    this.startName,
    this.destination,
    this.destinationName,
    this.route,
    this.error,
    this.searchStatus = SearchStatus.idle,
    this.searchResults = const [],
  });

  final MapStatus status;
  final LatLng? start;
  final String? startName;
  final LatLng? destination;
  final String? destinationName;
  final RouteResult? route;
  final String? error;
  final SearchStatus searchStatus;
  final List<Place> searchResults;

  MapState copyWith({
    MapStatus? status,
    LatLng? start,
    String? startName,
    LatLng? destination,
    String? destinationName,
    RouteResult? route,
    String? error,
    SearchStatus? searchStatus,
    List<Place>? searchResults,
  }) {
    return MapState(
      status: status ?? this.status,
      start: start ?? this.start,
      startName: startName ?? this.startName,
      destination: destination ?? this.destination,
      destinationName: destinationName ?? this.destinationName,
      route: route ?? this.route,
      error: error, // cleared on every copy unless set again
      searchStatus: searchStatus ?? this.searchStatus,
      searchResults: searchResults ?? this.searchResults,
    );
  }

  /// New destination: keeps the start, resets name, route and search.
  MapState withDestination(LatLng point, {String? name}) {
    return MapState(
      status: status,
      start: start,
      startName: startName,
      destination: point,
      destinationName: name,
    );
  }

  /// Back to "ready": keeps only the start.
  MapState withoutDestination() {
    return MapState(
      status: MapStatus.ready,
      start: start,
      startName: startName,
    );
  }

  @override
  List<Object?> get props => [
        status,
        start,
        startName,
        destination,
        destinationName,
        route,
        error,
        searchStatus,
        searchResults,
      ];
}