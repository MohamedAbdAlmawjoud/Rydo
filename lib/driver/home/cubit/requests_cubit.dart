import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/services/ride_service.dart';
import 'package:rydo/driver/home/cubit/requests_state.dart';

class RequestsCubit extends Cubit<RequestsState> {
  RequestsCubit(this._rides) : super(const RequestsState());

  final RideService _rides;
  StreamSubscription<List<Ride>>? _sub;
  List<Ride> _all = const [];
  final Set<String> _declined = {};

  /// Starts listening to ride requests.
  void goOnline() {
    if (state.online) return;
    emit(const RequestsState(online: true));

    _sub = _rides.watchRequestedRides().listen(
      (rides) {
        _all = rides;
        _emitVisible();
      },
      onError: (_) => emit(
        const RequestsState(
          online: true,
          error: 'Could not load ride requests. Check your internet.',
        ),
      ),
    );
  }

  Future<void> goOffline() async {
    await _sub?.cancel();
    _sub = null;
    _all = const [];
    emit(const RequestsState());
  }

  /// Hides a request for this driver only. The ride stays open for others.
  void decline(String rideId) {
    _declined.add(rideId);
    _emitVisible();
  }

  void _emitVisible() {
    if (isClosed) return;
    emit(
      RequestsState(
        online: true,
        rides: _all.where((r) => !_declined.contains(r.id)).toList(),
      ),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
