import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/constants/app_constants.dart';
import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/widgets/rydo_map.dart';
import 'package:rydo/user/map/cubit/map_cubit.dart';
import 'package:rydo/user/map/cubit/map_state.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MapCubit(context.read<LocationService>())..init(),
      child: const _MapView(),
    );
  }
}

class _MapView extends StatefulWidget {
  const _MapView();

  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  final _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Marker _startMarker(LatLng point) => Marker(
        point: point,
        width: 44,
        height: 44,
        child: const Icon(
          Icons.my_location,
          color: AppColors.green,
          size: 36,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<MapCubit, MapState>(
        listenWhen: (prev, curr) =>
            prev.status != curr.status && curr.status == MapStatus.ready,
        listener: (context, state) {
          // Move the camera to the user's location once it is found.
          _mapController.move(state.start!, AppConstants.defaultZoom);
        },
        builder: (context, state) {
          return Stack(
            children: [
              RydoMap(
                controller: _mapController,
                markers: [
                  if (state.start != null) _startMarker(state.start!),
                ],
              ),
              Positioned.fill(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (state.start != null)
                          FloatingActionButton.small(
                            heroTag: 'recenter',
                            backgroundColor: Colors.white,
                            onPressed: () => _mapController.move(
                              state.start!,
                              AppConstants.defaultZoom,
                            ),
                            child: const Icon(
                              Icons.my_location,
                              color: AppColors.blue,
                            ),
                          ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: _BottomCard(state: state),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BottomCard extends StatelessWidget {
  const _BottomCard({required this.state});

  final MapState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _content(context),
      ),
    );
  }

  Widget _content(BuildContext context) {
    switch (state.status) {
      case MapStatus.initial:
      case MapStatus.locating:
        return const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Finding your location...'),
          ],
        );

      case MapStatus.permissionDenied:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Location permission is needed to show where you are.',
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: Geolocator.openAppSettings,
              child: const Text('Enable location'),
            ),
            TextButton(
              onPressed: () => context.read<MapCubit>().init(),
              child: const Text('Try again'),
            ),
          ],
        );

      case MapStatus.error:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.error ?? 'Something went wrong'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.read<MapCubit>().init(),
              child: const Text('Try again'),
            ),
          ],
        );

      default: // ready, routing, routed (extended in later steps)
        final p = state.start;
        return Row(
          children: [
            const Icon(Icons.circle, color: AppColors.green, size: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'You are here',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  // The place name replaces this in Step 1.4
                  if (p != null)
                    Text(
                      '${p.latitude.toStringAsFixed(4)}, '
                      '${p.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(color: AppColors.grey),
                    ),
                ],
              ),
            ),
          ],
        );
    }
  }
}