import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/services/location_service.dart';
import 'user/user_app.dart';

void main() {
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => LocationService()),
      ],
      child: const UserApp(),
    ),
  );
}