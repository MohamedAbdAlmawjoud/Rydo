import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/constants/app_constants.dart';
import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/widgets/car_marker.dart';
import 'package:rydo/core/widgets/rydo_map.dart';


class DriverRideMap extends StatefulWidget {
  const DriverRideMap({
    super.key,
    required this.ride,
    required this.driverStart,
    required this.route,
  });

  final Ride ride;
  final LatLng? driverStart;
  final List<LatLng> route;

  @override
  State<DriverRideMap> createState() => _DriverRideMapState();
}

class _DriverRideMapState extends State<DriverRideMap> {
  final _controller = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
  }

  @override
  void didUpdateWidget(covariant DriverRideMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Zoom to the new route whenever it changes.
    if (!identical(oldWidget.route, widget.route)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _fit() {
    if (!mounted || widget.route.isEmpty) return;
    _controller.fitCamera(
      CameraFit.coordinates(
        coordinates: widget.route,
        padding: const EdgeInsets.fromLTRB(48, 100, 48, 360),
        maxZoom: 17,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    // Phase 5 will write the live position into ride.driverLocation.
    final car = ride.driverLocation ?? widget.driverStart;

    return RydoMap(
      controller: _controller,
      center: ride.pickup,
      zoom: AppConstants.defaultZoom,
      polylines: [
        if (widget.route.isNotEmpty)
          Polyline(
            points: widget.route,
            strokeWidth: 5,
            color: AppColors.blue,
            borderStrokeWidth: 2,
            borderColor: Colors.white,
          ),
      ],
      markers: [
        Marker(
          point: ride.pickup,
          width: 44,
          height: 44,
          child: const Icon(
            Icons.my_location,
            color: AppColors.green,
            size: 36,
          ),
        ),
        Marker(
          point: ride.dropoff,
          width: 44,
          height: 44,
          alignment: Alignment.topCenter,
          child: const Icon(
            Icons.location_on,
            color: AppColors.red,
            size: 44,
          ),
        ),
        if (car != null) carMarker(car),
      ],
    );
  }
}