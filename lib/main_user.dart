import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/services/geocoding_service.dart';
import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/services/ride_service.dart';
import 'package:rydo/core/services/routing_service.dart';
import 'package:rydo/firebase_options.dart';
import 'package:rydo/user/user_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // TEMPORARY TEST: delete this block after you see the ride in Firestore.
  final testId = await RideService().requestRide(
    userId: 'user_1',
    pickup: const LatLng(30.0444, 31.2357),
    pickupName: 'Test pickup',
    dropoff: const LatLng(30.0459, 31.2243),
    dropoffName: 'Test dropoff',
    distanceM: 2500,
    price: 25,
  );
  debugPrint('Created test ride: $testId');
  // END TEMPORARY TEST

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => LocationService()),
        RepositoryProvider(create: (_) => GeocodingService()),
        RepositoryProvider(create: (_) => RoutingService()),
        RepositoryProvider(create: (_) => RideService()),
      ],
      child: const UserApp(),
    ),
  );
}