import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';

import 'package:rydo/core/widgets/rydo_map.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RydoMap(controller: _mapController),
    );
  }
}