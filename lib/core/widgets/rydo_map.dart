import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/constants/app_constants.dart';

class RydoMap extends StatelessWidget {
  const RydoMap({
    super.key,
    required this.controller,
    this.center = AppConstants.defaultLocation,
    this.zoom = AppConstants.defaultZoom,
    this.markers = const [],
    this.polylines = const [],
    this.onTap,
  });

  final MapController controller;
  final LatLng center;
  final double zoom;
  final List<Marker> markers;
  final List<Polyline> polylines;
  final ValueChanged<LatLng>? onTap;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        onTap: onTap == null ? null : (_, point) => onTap!(point),
      ),
      children: [
        TileLayer(
          urlTemplate: AppConstants.tileUrl,
          userAgentPackageName: AppConstants.userAgentPackage,
        ),
        PolylineLayer(polylines: polylines),
        MarkerLayer(markers: markers),
      ],
    );
  }
}
