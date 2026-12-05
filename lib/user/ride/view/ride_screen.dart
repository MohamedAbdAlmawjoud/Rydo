import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/models/ride_status.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/user/ride/cubit/ride_cubit.dart';
import 'package:rydo/user/ride/cubit/ride_state.dart';
import 'package:rydo/user/ride/widgets/ride_map_view.dart';
import 'package:rydo/user/ride/widgets/searching_panel.dart';
import 'package:rydo/user/ride/widgets/tracking_panel.dart';
import 'package:rydo/user/ride/widgets/trip_completed_view.dart';

class RideScreen extends StatelessWidget {
  const RideScreen({super.key});

  void _close(BuildContext context) {
    context.read<RideCubit>().reset();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // No swipe-back: the user leaves with Cancel, Done or Back buttons.
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: BlocConsumer<RideCubit, RideState>(
          listenWhen: (prev, curr) =>
              curr.ride?.status == RideStatus.cancelled &&
              prev.ride?.status != RideStatus.cancelled,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Ride cancelled')));
            _close(context);
          },
          builder: (context, state) {
            switch (state.flow) {
              case RideFlow.idle:
                return const SizedBox.shrink();

              case RideFlow.requesting:
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Sending your request...'),
                    ],
                  ),
                );

              case RideFlow.failure:
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppColors.red,
                          size: 56,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.error ?? 'Something went wrong',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _close(context),
                          child: const Text('Back'),
                        ),
                      ],
                    ),
                  ),
                );

              case RideFlow.active:
                return _ActiveRide(
                  ride: state.ride!,
                  onClose: () => _close(context),
                );
            }
          },
        ),
      ),
    );
  }
}

class _ActiveRide extends StatelessWidget {
  const _ActiveRide({required this.ride, required this.onClose});

  final Ride ride;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    if (ride.status == RideStatus.cancelled) return const SizedBox.shrink();

    if (ride.status == RideStatus.completed) {
      return TripCompletedView(ride: ride, onDone: onClose);
    }

    final cubit = context.read<RideCubit>();
    final searching = ride.status == RideStatus.requested;

    return Stack(
      children: [
        Positioned.fill(
          child: RideMapView(ride: ride, showRadar: searching),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: searching
                  ? SearchingPanel(ride: ride, onCancel: cubit.cancel)
                  : TrackingPanel(ride: ride, onCancel: cubit.cancel),
            ),
          ),
        ),
      ],
    );
  }
}
