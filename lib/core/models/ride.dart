import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import 'ride_status.dart';

class Ride extends Equatable {
  const Ride({
    required this.id,
    required this.userId,
    required this.pickup,
    required this.pickupName,
    required this.dropoff,
    required this.dropoffName,
    required this.distanceM,
    required this.price,
    required this.status,
    this.driverId,
    this.driverLocation,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String? driverId;
  final LatLng pickup;
  final String pickupName;
  final LatLng dropoff;
  final String dropoffName;
  final double distanceM;
  final double price;
  final LatLng? driverLocation;
  final RideStatus status;
  final DateTime? createdAt;

  factory Ride.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data()!;
    return Ride(
      id: doc.id,
      userId: m['userId'] as String,
      driverId: m['driverId'] as String?,
      pickup: _toLatLng(m['pickup'] as GeoPoint),
      pickupName: (m['pickupName'] as String?) ?? 'Unknown place',
      dropoff: _toLatLng(m['dropoff'] as GeoPoint),
      dropoffName: (m['dropoffName'] as String?) ?? 'Unknown place',
      distanceM: (m['distanceM'] as num).toDouble(),
      price: (m['price'] as num).toDouble(),
      driverLocation: m['driverLocation'] == null
          ? null
          : _toLatLng(m['driverLocation'] as GeoPoint),
      status: RideStatus.values.byName(m['status'] as String),
      // null for a moment while the server timestamp is still pending
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  static LatLng _toLatLng(GeoPoint g) => LatLng(g.latitude, g.longitude);

  @override
  List<Object?> get props => [
        id,
        userId,
        driverId,
        pickup,
        pickupName,
        dropoff,
        dropoffName,
        distanceM,
        price,
        driverLocation,
        status,
        createdAt,
      ];
}