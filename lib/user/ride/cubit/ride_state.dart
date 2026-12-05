
import 'package:equatable/equatable.dart';

import 'package:rydo/core/models/ride.dart';

enum RideFlow { idle, requesting, active, failure }

class RideState extends Equatable {
  const RideState({this.flow = RideFlow.idle, this.ride, this.error});

  const RideState.idle() : this();
  const RideState.requesting() : this(flow: RideFlow.requesting);
  const RideState.active(Ride ride) : this(flow: RideFlow.active, ride: ride);
  const RideState.failure(String message)
      : this(flow: RideFlow.failure, error: message);

  final RideFlow flow;
  final Ride? ride;
  final String? error;

  @override
  List<Object?> get props => [flow, ride, error];
}