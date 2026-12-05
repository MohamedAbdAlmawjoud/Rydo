import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/models/ride_status.dart';
import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/services/ride_service.dart';
import 'package:rydo/core/services/routing_service.dart';
import 'package:rydo/driver/ride/cubit/active_ride_state.dart';

enum AcceptResult { success, taken, error }

/// Which part of the trip the simulated car is driving.
enum _SimLeg { toPickup, atPickup, trip }

class ActiveRideCubit extends Cubit<ActiveRideState> {
  ActiveRideCubit(this._rides, this._location, this._routing)
    : super(const ActiveRideState());

  final RideService _rides;
  final LocationService _location;
  final RoutingService _routing;

  StreamSubscription<Ride>? _sub;
  String? _rideId;

  // Simulated driving
  Timer? _timer;
  _SimLeg? _leg;

  /// One position update per tick. Each leg takes about
  /// `_stepsPerLeg` ticks. Raise `_stepsPerLeg` for a slower car.
  static const _tick = Duration(seconds: 1);
  static const _stepsPerLeg = 25;

  /// No login in this task, so the driver is hard-coded.
  static const driverId = 'driver_1';

  Future<AcceptResult> accept(Ride ride) async {
    if (state.accepting || state.ride != null) return AcceptResult.error;

    emit(const ActiveRideState(accepting: true));
    try {
      // Transaction: returns false if another driver took it first,
      // or if the user cancelled in the meantime.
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
      _sub = _rides.watchRide(ride.id).listen((updated) {
        emit(state.copyWith(accepting: false, ride: updated));
        _syncSimulation();
      });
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

  /// Moves the ride forward only from the expected status, so a late tap
  /// can't overwrite a cancelled ride.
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
    _timer?.cancel();
    _timer = null;
    _leg = null;
    await _sub?.cancel();
    _sub = null;
    _rideId = null;
    emit(const ActiveRideState());
  }

  // ---------------------------------------------------------------------
  // Routes
  // ---------------------------------------------------------------------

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
    emit(
      state.copyWith(
        driverStart: start,
        routeToPickup: routes[0],
        tripRoute: routes[1],
      ),
    );
    _syncSimulation(); // the routes are here, so the car can start driving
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

  // ---------------------------------------------------------------------
  // Simulated driving (Phase 5)
  // ---------------------------------------------------------------------

  /// Called on every ride update and when the routes arrive. It is safe to
  /// call often: each leg is started only once.
  void _syncSimulation() {
    final ride = state.ride;
    if (ride == null) return;

    switch (ride.status) {
      case RideStatus.accepted:
        _drive(_SimLeg.toPickup, state.routeToPickup, ride.id);
      case RideStatus.arrived:
        // The driver tapped "I've Arrived": put the car on the pickup point.
        if (_leg != _SimLeg.atPickup) {
          _timer?.cancel();
          _leg = _SimLeg.atPickup;
          _writeLocation(ride.id, ride.pickup);
        }
      case RideStatus.inProgress:
        _drive(_SimLeg.trip, state.tripRoute, ride.id);
      default: // requested, completed, cancelled
        _timer?.cancel();
    }
  }

  void _drive(_SimLeg leg, List<LatLng> route, String rideId) {
    // Already driving (or finished) this leg, or the route isn't loaded yet.
    if (_leg == leg || route.isEmpty) return;

    _leg = leg;
    _timer?.cancel();

    final step = max(1, route.length ~/ _stepsPerLeg);
    var index = 0;

    _timer = Timer.periodic(_tick, (timer) {
      if (isClosed || _rideId != rideId) {
        timer.cancel();
        return;
      }

      final isLast = index >= route.length - 1;
      _writeLocation(rideId, route[isLast ? route.length - 1 : index]);

      if (isLast) {
        timer.cancel();
      } else {
        index += step;
      }
    });
  }

  void _writeLocation(String rideId, LatLng point) {
    // Fire and forget: a missed update is replaced by the next one.
    unawaited(_rides.updateDriverLocation(rideId, point).catchError((_) {}));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _sub?.cancel();
    return super.close();
  }
}
