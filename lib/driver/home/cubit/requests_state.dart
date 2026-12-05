import 'package:equatable/equatable.dart';

import 'package:rydo/core/models/ride.dart';

class RequestsState extends Equatable {
  const RequestsState({
    this.online = false,
    this.rides = const [],
    this.error,
  });

  final bool online;
  final List<Ride> rides;
  final String? error;

  @override
  List<Object?> get props => [online, rides, error];
}
