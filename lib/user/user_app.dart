import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/theme/app_theme.dart';

import 'map/view/map_screen.dart';

class UserApp extends StatelessWidget {
  const UserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rydo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MapScreen(),
    );
  }
}
