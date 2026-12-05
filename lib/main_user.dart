import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rydo/core/services/geocoding_service.dart';
import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/services/routing_service.dart';
import 'package:rydo/user/user_app.dart';

void main() {
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => LocationService()),
        RepositoryProvider(create: (_) => GeocodingService()),
        RepositoryProvider(create: (_) => RoutingService()),
      ],
      child: const UserApp(),
    ),
  );
}
