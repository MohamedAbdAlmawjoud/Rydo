import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/theme/app_colors.dart';

/// Marker for the driver's car.
Marker carMarker(LatLng point) => Marker(
      point: point,
      width: 44,
      height: 44,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(blurRadius: 6, color: Colors.black26)],
        ),
        child: const Icon(Icons.directions_car, color: AppColors.blue),
      ),
    );