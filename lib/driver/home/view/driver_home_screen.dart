import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/constants/app_constants.dart';
import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/services/location_service.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/utils/exceptions.dart';
import 'package:rydo/core/widgets/car_marker.dart';
import 'package:rydo/core/widgets/rydo_map.dart';
import 'package:rydo/driver/home/cubit/requests_cubit.dart';
import 'package:rydo/driver/home/cubit/requests_state.dart';
import 'package:rydo/driver/home/widgets/request_card.dart';
import 'package:rydo/driver/ride/cubit/active_ride_cubit.dart';
import 'package:rydo/driver/ride/view/active_ride_screen.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  final _mapController = MapController();
  LatLng? _myLocation;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _loadLocation() async {
    try {
      final point = await context.read<LocationService>().getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _myLocation = point;
        _locationError = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _mapController.move(point, AppConstants.defaultZoom);
      });
    } on LocationPermissionException {
      if (!mounted) return;
      setState(() => _locationError = 'Location permission is needed.');
    } catch (_) {
      if (!mounted) return;
      setState(() => _locationError = 'Could not get your location.');
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _accept(Ride ride) async {
    final result = await context.read<ActiveRideCubit>().accept(ride);
    if (!mounted) return;

    switch (result) {
      case AcceptResult.success:
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ActiveRideScreen()),
        );
      case AcceptResult.taken:
        _showMessage('This ride was already taken or cancelled.');
      case AcceptResult.error:
        _showMessage('Could not accept the ride. Check your connection.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          RydoMap(
            controller: _mapController,
            markers: [
              if (_myLocation != null) carMarker(_myLocation!),
            ],
          ),
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _TopBar(),
                    if (_locationError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(child: Text(_locationError!)),
                                TextButton(
                                  onPressed: _loadLocation,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const Spacer(),
                    _BottomPanel(onAccept: _accept),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.green,
              child: Icon(Icons.person, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Rydo Driver',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ),
            BlocBuilder<RequestsCubit, RequestsState>(
              buildWhen: (p, c) => p.online != c.online,
              builder: (context, state) => Chip(
                label: Text(state.online ? 'Online' : 'Offline'),
                backgroundColor:
                    state.online ? AppColors.green : AppColors.grey,
                labelStyle: const TextStyle(color: Colors.white),
                side: BorderSide.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({required this.onAccept});

  final ValueChanged<Ride> onAccept;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestsCubit>();
    // Disable every Accept button while one accept is running.
    final busy = context.select((ActiveRideCubit c) => c.state.accepting);

    return BlocBuilder<RequestsCubit, RequestsState>(
      builder: (context, state) {
        return Card(
          elevation: 6,
          margin: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: state.online
                ? _online(context, state, cubit, busy)
                : _offline(cubit),
          ),
        );
      },
    );
  }

  Widget _offline(RequestsCubit cubit) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "You're offline",
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        const SizedBox(height: 4),
        const Text(
          'Go online to receive ride requests.',
          style: TextStyle(color: AppColors.grey),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: cubit.goOnline,
          child: const Text('Go Online'),
        ),
      ],
    );
  }

  Widget _online(
    BuildContext context,
    RequestsState state,
    RequestsCubit cubit,
    bool busy,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.circle, color: AppColors.green, size: 12),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                "You're online",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ),
            TextButton(
              onPressed: cubit.goOffline,
              child: const Text('Go offline'),
            ),
          ],
        ),
        if (state.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              state.error!,
              style: const TextStyle(color: AppColors.red),
            ),
          )
        else if (state.rides.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 12, bottom: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text('Looking for ride requests...'),
              ],
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 340),
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(top: 12),
              itemCount: state.rides.length,
              itemBuilder: (_, i) {
                final ride = state.rides[i];
                return RequestCard(
                  ride: ride,
                  onAccept: busy ? null : () => onAccept(ride),
                  onDecline: () => cubit.decline(ride.id),
                );
              },
            ),
          ),
      ],
    );
  }
}
