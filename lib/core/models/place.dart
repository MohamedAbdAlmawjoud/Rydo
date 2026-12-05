import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

class Place extends Equatable {
  const Place({required this.name, required this.point});

  final String name;
  final LatLng point;

  @override
  List<Object?> get props => [name, point];
}
