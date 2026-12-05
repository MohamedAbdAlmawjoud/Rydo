import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/models/ride_status.dart';

class RideService {
  RideService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _rides =>
      _db.collection('rides');

  GeoPoint _geo(LatLng p) => GeoPoint(p.latitude, p.longitude);

  /// User app: creates a ride with status "requested". Returns its id.
  Future<String> requestRide({
    required String userId,
    required LatLng pickup,
    required String pickupName,
    required LatLng dropoff,
    required String dropoffName,
    required double distanceM,
    required double price,
  }) async {
    final doc = await _rides.add({
      'userId': userId,
      'driverId': null,
      'pickup': _geo(pickup),
      'pickupName': pickupName,
      'dropoff': _geo(dropoff),
      'dropoffName': dropoffName,
      'distanceM': distanceM,
      'price': price,
      'driverLocation': null,
      'status': RideStatus.requested.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// Live updates of one ride (used by both apps).
  Stream<Ride> watchRide(String rideId) {
    return _rides
        .doc(rideId)
        .snapshots()
        .where((snap) => snap.exists)
        .map(Ride.fromDoc);
  }

  Stream<List<Ride>> watchRequestedRides() {
    return _rides
        .where('status', isEqualTo: RideStatus.requested.name)
        .snapshots()
        .map((snap) {
          final rides = snap.docs.map(Ride.fromDoc).toList();
          final now = DateTime.now();
          rides.sort(
            (a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now),
          );
          return rides;
        });
  }

  Future<bool> acceptRide(String rideId, String driverId) {
    final ref = _rides.doc(rideId);
    return _db.runTransaction<bool>((tx) async {
      final snap = await tx.get(ref);
      final status = snap.data()?['status'];
      if (!snap.exists || status != RideStatus.requested.name) return false;

      tx.update(ref, {
        'status': RideStatus.accepted.name,
        'driverId': driverId,
      });
      return true;
    });
  }

  Future<void> setStatus(String rideId, RideStatus status) {
    return _rides.doc(rideId).update({'status': status.name});
  }

  Future<void> cancelRide(String rideId) =>
      setStatus(rideId, RideStatus.cancelled);

  /// Driver app: publishes the driver's position for the live map.
  Future<void> updateDriverLocation(String rideId, LatLng position) {
    return _rides.doc(rideId).update({'driverLocation': _geo(position)});
  }
}
