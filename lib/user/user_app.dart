import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rydo/core/services/ride_service.dart';
import 'package:rydo/core/theme/app_theme.dart';
import 'package:rydo/user/map/view/map_screen.dart';
import 'package:rydo/user/ride/cubit/ride_cubit.dart';

class UserApp extends StatelessWidget {
  const UserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RideCubit(context.read<RideService>()),
      child: MaterialApp(
        title: 'Rydo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const MapScreen(),
      ),
    );
  }
}
