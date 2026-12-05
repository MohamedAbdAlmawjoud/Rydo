import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/models/ride.dart';

class ActiveRideState extends Equatable {
  const ActiveRideState({
    this.accepting = false,
    this.ride,
    this.driverStart,
    this.routeToPickup = const [],
    this.tripRoute = const [],
  });

  final bool accepting;
  final Ride? ride;
  final LatLng? driverStart;
  final List<LatLng> routeToPickup;
  final List<LatLng> tripRoute;

  ActiveRideState copyWith({
    bool? accepting,
    Ride? ride,
    LatLng? driverStart,
    List<LatLng>? routeToPickup,
    List<LatLng>? tripRoute,
  }) {
    return ActiveRideState(
      accepting: accepting ?? this.accepting,
      ride: ride ?? this.ride,
      driverStart: driverStart ?? this.driverStart,
      routeToPickup: routeToPickup ?? this.routeToPickup,
      tripRoute: tripRoute ?? this.tripRoute,
    );
  }

  @override
  List<Object?> get props => [
    accepting,
    ride,
    driverStart,
    routeToPickup,
    tripRoute,
  ];
}
