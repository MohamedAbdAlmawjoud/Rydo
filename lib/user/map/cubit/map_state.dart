import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/models/route_result.dart';

enum MapStatus {
  initial,
  locating,
  ready,
  routing,
  routed,
  permissionDenied,
  error,
}

class MapState extends Equatable {
  const MapState({
    this.status = MapStatus.initial,
    this.start,
    this.startName,
    this.destination,
    this.destinationName,
    this.route,
    this.error,
  });

  final MapStatus status;
  final LatLng? start;
  final String? startName;
  final LatLng? destination;
  final String? destinationName;
  final RouteResult? route;
  final String? error;

  MapState copyWith({
    MapStatus? status,
    LatLng? start,
    String? startName,
    LatLng? destination,
    String? destinationName,
    RouteResult? route,
    String? error,
  }) {
    return MapState(
      status: status ?? this.status,
      start: start ?? this.start,
      startName: startName ?? this.startName,
      destination: destination ?? this.destination,
      destinationName: destinationName ?? this.destinationName,
      route: route ?? this.route,
      error: error, // cleared on every copy unless set again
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
      ];
}