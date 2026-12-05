import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/constants/app_constants.dart';
import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/models/ride_status.dart';
import 'package:rydo/core/services/routing_service.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/widgets/rydo_map.dart';

class RideMapView extends StatefulWidget {
  const RideMapView({super.key, required this.ride, this.showRadar = false});

  final Ride ride;
  final bool showRadar;

  @override
  State<RideMapView> createState() => _RideMapViewState();
}

class _RideMapViewState extends State<RideMapView> {
  final _controller = MapController();
  List<LatLng> _route = const [];

  @override
  void initState() {
    super.initState();
    _loadRoute();
  }

  @override
  void didUpdateWidget(covariant RideMapView oldWidget) {
    super.didUpdateWidget(oldWidget);

    final statusChanged = oldWidget.ride.status != widget.ride.status;
    final firstDriverFix =
        oldWidget.ride.driverLocation == null &&
        widget.ride.driverLocation != null;

    // Re-fit when the status changes and when the car appears for the
    // first time, so the approaching driver is inside the visible map.
    if (statusChanged || firstDriverFix) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadRoute() async {
    try {
      final result = await context.read<RoutingService>().getShortestRoute(
        widget.ride.pickup,
        widget.ride.dropoff,
      );
      if (!mounted) return;
      setState(() => _route = result.points);
      WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
    } catch (_) {
      // The map still works without the route line.
    }
  }

    /// While searching, the camera stays centered on the pickup point
  /// (that is where the radar is drawn). Afterwards:
  /// - driver approaching: show the car and the pickup point
  /// - arrived / in progress: show the whole trip
  void _fit() {
    if (!mounted) return;
    if (widget.ride.status == RideStatus.requested) return;

    final points = _fitPoints();
    if (points.isEmpty) return;

    _controller.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.fromLTRB(48, 100, 48, 340),
        maxZoom: 17,
      ),
    );
  }

  List<LatLng> _fitPoints() {
    final ride = widget.ride;
    if (ride.status == RideStatus.accepted) {
      final driver = ride.driverLocation;
      return [?driver, ride.pickup];
    }
    return _route;
  }

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final driver = ride.driverLocation;

    return Stack(
      children: [
        RydoMap(
          controller: _controller,
          center: ride.pickup,
          zoom: AppConstants.defaultZoom,
          polylines: [
            if (_route.isNotEmpty)
              Polyline(
                points: _route,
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
            if (driver != null)
              Marker(
                point: driver,
                width: 44,
                height: 44,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(blurRadius: 6, color: Colors.black26),
                    ],
                  ),
                  child: const Icon(
                    Icons.directions_car,
                    color: AppColors.blue,
                  ),
                ),
              ),
          ],
        ),
        if (widget.showRadar)
          const IgnorePointer(child: Center(child: _Radar())),
      ],
    );
  }
}

/// Pulsing circle drawn over the pickup point while searching.
class _Radar extends StatefulWidget {
  const _Radar();

  @override
  State<_Radar> createState() => _RadarState();
}

class _RadarState extends State<_Radar> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final t = _anim.value;
        return Container(
          width: 240 * t,
          height: 240 * t,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.blue.withValues(alpha: 0.25 * (1 - t)),
          ),
        );
      },
    );
  }
}
