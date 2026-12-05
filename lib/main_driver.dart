
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/services/geocoding_service.dart';
import 'core/services/location_service.dart';
import 'core/services/ride_service.dart';
import 'core/services/routing_service.dart';
import 'driver/driver_app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => LocationService()),
        RepositoryProvider(create: (_) => GeocodingService()),
        RepositoryProvider(create: (_) => RoutingService()),
        RepositoryProvider(create: (_) => RideService()),
      ],
      child: const DriverApp(),
    ),
  );
}