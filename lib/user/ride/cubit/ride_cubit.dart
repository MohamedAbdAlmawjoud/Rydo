import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/services/ride_service.dart';
import 'package:rydo/core/utils/pricing.dart';

import 'ride_state.dart';

class RideCubit extends Cubit<RideState> {
  RideCubit(this._rides) : super(const RideState.idle());

  final RideService _rides;
  StreamSubscription<Ride>? _sub;

  /// No login in this task, so the user is hard-coded.
  static const userId = 'user_1';

  Future<void> request({
    required LatLng pickup,
    required String pickupName,
    required LatLng dropoff,
    required String dropoffName,
    required double distanceM,
  }) async {
    // Ignore taps while a request or a ride is already in progress.
    if (state.flow == RideFlow.requesting || state.flow == RideFlow.active) {
      return;
    }

    emit(const RideState.requesting());
    try {
      final id = await _rides
          .requestRide(
            userId: userId,
            pickup: pickup,
            pickupName: pickupName,
            dropoff: dropoff,
            dropoffName: dropoffName,
            distanceM: distanceM,
            price: calculatePrice(distanceM),
          )
          .timeout(const Duration(seconds: 10));
      if (isClosed) return;

      await _sub?.cancel();
      _sub = _rides
          .watchRide(id)
          .listen(
            (ride) => emit(RideState.active(ride)),
            onError: (_) => emit(
              const RideState.failure(
                'Lost connection to your ride. Check your internet.',
              ),
            ),
          );
    } catch (_) {
      if (isClosed) return;
      emit(
        const RideState.failure(
          'Could not send your request. Check your internet and try again.',
        ),
      );
    }
  }

  Future<void> cancel() async {
    final ride = state.ride;
    if (ride == null || !ride.status.isActive) return;
    try {
      await _rides.cancelRide(ride.id);
    } catch (_) {
      // The stream keeps showing the real status, so nothing else to do.
    }
  }

  /// Back to idle (after Done, a cancelled ride, or an error).
  Future<void> reset() async {
    await _sub?.cancel();
    _sub = null;
    emit(const RideState.idle());
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
