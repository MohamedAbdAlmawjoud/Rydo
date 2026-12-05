import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class RouteResult extends Equatable {
  const RouteResult(this.points, this.distanceMeters, this.durationSeconds);

  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;

  @override
  List<Object?> get props => [points, distanceMeters, durationSeconds];
}
