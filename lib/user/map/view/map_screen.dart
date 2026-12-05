import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:rydo/core/constants/app_constants.dart';
import 'package:rydo/core/models/place.dart';
import 'package:rydo/core/services/geocoding_service.dart';
import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/services/routing_service.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/widgets/place_card.dart';
import 'package:rydo/core/widgets/rydo_map.dart';
import 'package:rydo/user/map/cubit/map_cubit.dart';
import 'package:rydo/user/map/cubit/map_state.dart';
import 'package:rydo/user/map/widgets/destination_search_bar.dart';
import 'package:rydo/user/map/widgets/search_results_list.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MapCubit(
        context.read<LocationService>(),
        context.read<GeocodingService>(),
        context.read<RoutingService>(),
      )..init(),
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
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Marker _startMarker(LatLng point) => Marker(
        point: point,
        width: 44,
        height: 44,
        child: const Icon(Icons.my_location, color: AppColors.green, size: 36),
      );

  Marker _destinationMarker(LatLng point) => Marker(
        point: point,
        width: 44,
        height: 44,
        alignment: Alignment.topCenter, // pin tip sits on the point
        child: const Icon(Icons.location_on, color: AppColors.red, size: 44),
      );

  void _onMapTap(LatLng point) {
    FocusScope.of(context).unfocus();
    context.read<MapCubit>().selectDestination(point);
  }

  void _onPlaceSelected(Place place) {
    FocusScope.of(context).unfocus();
    context.read<MapCubit>().selectDestination(place.point, name: place.name);
  }

  void _clearAll() {
    FocusScope.of(context).unfocus();
    _searchController.clear();
    context.read<MapCubit>().clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          // Move the camera to the user once the location is found.
          BlocListener<MapCubit, MapState>(
            listenWhen: (prev, curr) =>
                prev.status != curr.status && curr.status == MapStatus.ready,
            listener: (context, state) {
              _mapController.move(state.start!, AppConstants.defaultZoom);
            },
          ),
          // Zoom so the whole route is visible once it arrives.
          BlocListener<MapCubit, MapState>(
            listenWhen: (prev, curr) =>
                prev.status != curr.status && curr.status == MapStatus.routed,
            listener: (context, state) {
              final route = state.route;
              if (route == null) return;
              _mapController.fitCamera(
                CameraFit.coordinates(
                  coordinates: route.points,
                  // room for the search bar (top) and the card (bottom)
                  padding: const EdgeInsets.fromLTRB(48, 160, 48, 300),
                  maxZoom: 17,
                ),
              );
            },
          ),
          // Keep the search bar text in sync with the chosen destination.
          BlocListener<MapCubit, MapState>(
            listenWhen: (prev, curr) =>
                prev.destinationName != curr.destinationName,
            listener: (context, state) {
              _searchController.text = state.destinationName ?? '';
            },
          ),
        ],
        child: BlocBuilder<MapCubit, MapState>(
          builder: (context, state) {
            return Stack(
              children: [
                RydoMap(
                  controller: _mapController,
                  onTap: _onMapTap,
                  polylines: [
                    if (state.route != null)
                      Polyline(
                        points: state.route!.points,
                        strokeWidth: 5,
                        color: AppColors.blue,
                        borderStrokeWidth: 2,
                        borderColor: Colors.white,
                      ),
                  ],
                  markers: [
                    if (state.start != null) _startMarker(state.start!),
                    if (state.destination != null)
                      _destinationMarker(state.destination!),
                  ],
                ),
                Positioned.fill(
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DestinationSearchBar(
                            controller: _searchController,
                            enabled: state.start != null,
                            onSubmitted: (text) =>
                                context.read<MapCubit>().search(text),
                            onClear: _clearAll,
                          ),
                          SearchResultsList(
                            status: state.searchStatus,
                            results: state.searchResults,
                            onSelected: _onPlaceSelected,
                          ),
                          const Spacer(),
                          if (state.start != null)
                            Align(
                              alignment: Alignment.centerRight,
                              child: FloatingActionButton.small(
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
                            ),
                          const SizedBox(height: 12),
                          _BottomCard(state: state, onClear: _clearAll),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BottomCard extends StatelessWidget {
  const _BottomCard({required this.state, required this.onClear});

  final MapState state;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      margin: EdgeInsets.zero,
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

      default: // ready, routing, routed, routeError
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlaceCard(
              icon: Icons.circle,
              iconSize: 14,
              color: AppColors.green,
              label: 'You are here',
              name: state.startName ?? 'Finding place name...',
            ),
            if (state.destination == null)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'Tap the map or search to choose a destination',
                  style: TextStyle(color: AppColors.grey),
                ),
              )
            else ...[
              const SizedBox(height: 12),
              PlaceCard(
                icon: Icons.location_on,
                color: AppColors.red,
                label: 'Destination',
                name: state.destinationName ?? 'Finding place name...',
              ),
              if (state.status == MapStatus.routing)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text('Finding the best route...'),
                    ],
                  ),
                ),
              if (state.status == MapStatus.routeError) ...[
                const SizedBox(height: 12),
                Text(
                  state.error ?? 'Could not get the route.',
                  style: const TextStyle(color: AppColors.red),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => context.read<MapCubit>().retryRoute(),
                  child: const Text('Try again'),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onClear,
                child: const Text('Clear'),
              ),
            ],
          ],
        );
    }
  }
}