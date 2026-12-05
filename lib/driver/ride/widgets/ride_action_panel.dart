import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/models/ride_status.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/utils/formatters.dart';
import 'package:rydo/core/widgets/place_card.dart';
import 'package:rydo/driver/ride/cubit/active_ride_cubit.dart';
import 'package:rydo/driver/ride/widgets/ride_action_button.dart';

/// Bottom card with the next action: I've Arrived, Start Trip, Complete Trip.
class RideActionPanel extends StatelessWidget {
  const RideActionPanel({super.key, required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActiveRideCubit>();

    final (title, label, color, action) = switch (ride.status) {
      RideStatus.accepted => (
          'Head to the pickup point',
          "I've Arrived",
          AppColors.green,
          cubit.markArrived,
        ),
      RideStatus.arrived => (
          'Waiting for the passenger',
          'Start Trip',
          AppColors.green,
          cubit.startTrip,
        ),
      _ => (
          'Trip in progress',
          'Complete Trip',
          AppColors.red,
          cubit.completeTrip,
        ),
    };

    return Card(
      elevation: 6,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 12),
            PlaceCard(
              icon: Icons.circle,
              iconSize: 14,
              color: AppColors.green,
              label: 'Pickup',
              name: ride.pickupName,
            ),
            const SizedBox(height: 8),
            PlaceCard(
              icon: Icons.location_on,
              color: AppColors.red,
              label: 'Dropoff',
              name: ride.dropoffName,
            ),
            const SizedBox(height: 8),
            Text(
              '${formatDistance(ride.distanceM)} · ${formatPrice(ride.price)}',
              style: const TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 16),
            RideActionButton(label: label, color: color, onPressed: action),
          ],
        ),
      ),
    );
  }
}