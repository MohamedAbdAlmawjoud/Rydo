import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/models/ride_status.dart';
import 'package:rydo/driver/ride/cubit/active_ride_cubit.dart';
import 'package:rydo/driver/ride/cubit/active_ride_state.dart';
import 'package:rydo/driver/ride/widgets/driver_ride_map.dart';
import 'package:rydo/driver/ride/widgets/ride_action_panel.dart';
import 'package:rydo/driver/ride/widgets/trip_summary_view.dart';

class ActiveRideScreen extends StatelessWidget {
  const ActiveRideScreen({super.key});

  void _close(BuildContext context) {
    context.read<ActiveRideCubit>().reset();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // No swipe-back: the driver leaves with the Back to Home button.
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: BlocConsumer<ActiveRideCubit, ActiveRideState>(
          listenWhen: (prev, curr) =>
              curr.ride?.status == RideStatus.cancelled &&
              prev.ride?.status != RideStatus.cancelled,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('The passenger cancelled the ride')),
            );
            _close(context);
          },
          builder: (context, state) {
            final ride = state.ride;
            if (ride == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (ride.status == RideStatus.cancelled) {
              return const SizedBox.shrink();
            }
            if (ride.status == RideStatus.completed) {
              return TripSummaryView(ride: ride, onDone: () => _close(context));
            }

            // Before pickup show the route to the passenger,
            // afterwards the trip route.
            final route =
                ride.status == RideStatus.accepted &&
                    state.routeToPickup.isNotEmpty
                ? state.routeToPickup
                : state.tripRoute;

            return Stack(
              children: [
                Positioned.fill(
                  child: DriverRideMap(
                    ride: ride,
                    driverStart: state.driverStart,
                    route: route,
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: RideActionPanel(ride: ride),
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
