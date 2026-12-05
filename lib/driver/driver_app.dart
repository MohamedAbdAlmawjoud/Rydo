import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/services/ride_service.dart';
import 'package:rydo/core/services/routing_service.dart';
import 'package:rydo/core/theme/app_theme.dart';
import 'package:rydo/driver/home/cubit/requests_cubit.dart';
import 'package:rydo/driver/home/view/driver_home_screen.dart';
import 'package:rydo/driver/ride/cubit/active_ride_cubit.dart';

class DriverApp extends StatelessWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => RequestsCubit(context.read<RideService>()),
        ),
        BlocProvider(
          create: (context) => ActiveRideCubit(
            context.read<RideService>(),
            context.read<LocationService>(),
            context.read<RoutingService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Rydo Driver',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const DriverHomeScreen(),
      ),
    );
  }
}
