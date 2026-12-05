import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/models/ride_status.dart';
import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/services/ride_service.dart';
import 'package:rydo/core/services/routing_service.dart';
import 'package:rydo/driver/ride/cubit/active_ride_state.dart';

enum AcceptResult { success, taken, error }

class ActiveRideCubit extends Cubit<ActiveRideState> {
  ActiveRideCubit(this._rides, this._location, this._routing)
      : super(const ActiveRideState());

  final RideService _rides;
  final LocationService _location;
  final RoutingService _routing;

  StreamSubscription<Ride>? _sub;
  String? _rideId;

  /// No login in this task, so the driver is hard-coded.
  static const driverId = 'driver_1';

  Future<AcceptResult> accept(Ride ride) async {
    if (state.accepting || state.ride != null) return AcceptResult.error;

    emit(const ActiveRideState(accepting: true));
    try {
      
      final ok = await _rides
          .acceptRide(ride.id, driverId)
          .timeout(const Duration(seconds: 10));
      if (isClosed) return AcceptResult.error;

      if (!ok) {
        emit(const ActiveRideState());
        return AcceptResult.taken;
      }

      _rideId = ride.id;
      await _sub?.cancel();
      _sub = _rides.watchRide(ride.id).listen(
            (updated) => emit(state.copyWith(accepting: false, ride: updated)),
          );
      unawaited(_loadRoutes(ride));
      return AcceptResult.success;
    } catch (_) {
      if (!isClosed) emit(const ActiveRideState());
      return AcceptResult.error;
    }
  }

  Future<void> markArrived() =>
      _advance(RideStatus.accepted, RideStatus.arrived);

  Future<void> startTrip() =>
      _advance(RideStatus.arrived, RideStatus.inProgress);

  Future<void> completeTrip() =>
      _advance(RideStatus.inProgress, RideStatus.completed);

  Future<void> _advance(RideStatus from, RideStatus to) async {
    final ride = state.ride;
    if (ride == null || ride.status != from) return;
    try {
      await _rides.setStatus(ride.id, to);
    } catch (_) {
      // The stream keeps showing the real status.
    }
  }

  Future<void> reset() async {
    await _sub?.cancel();
    _sub = null;
    _rideId = null;
    emit(const ActiveRideState());
  }

  Future<void> _loadRoutes(Ride ride) async {
    final start = await _currentLocation();

    final routes = await Future.wait([
      if (start != null)
        _route(start, ride.pickup)
      else
        Future.value(const <LatLng>[]),
      _route(ride.pickup, ride.dropoff),
    ]);

    // Ignore the result if the ride was reset meanwhile.
    if (isClosed || _rideId != ride.id) return;
    emit(state.copyWith(
      driverStart: start,
      routeToPickup: routes[0],
      tripRoute: routes[1],
    ));
  }

  Future<LatLng?> _currentLocation() async {
    try {
      return await _location.getCurrentLocation();
    } catch (_) {
      return null;
    }
  }

  /// Never throws: a missing route line must not break the ride.
  Future<List<LatLng>> _route(LatLng from, LatLng to) async {
    try {
      return (await _routing.getShortestRoute(from, to)).points;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
