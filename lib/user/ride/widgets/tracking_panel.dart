import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/models/ride_status.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/utils/formatters.dart';
import 'package:rydo/core/widgets/place_card.dart';
import 'driver_info_card.dart';

/// Shown for accepted, arrived and in-progress rides.
class TrackingPanel extends StatelessWidget {
  const TrackingPanel({super.key, required this.ride, required this.onCancel});

  final Ride ride;
  final VoidCallback onCancel;

  String get _title => switch (ride.status) {
        RideStatus.accepted => 'Your driver is on the way',
        RideStatus.arrived => 'Your driver has arrived',
        RideStatus.inProgress => 'Trip in progress',
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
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
              _title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 12),
            const DriverInfoCard(),
            const Divider(height: 24),
            PlaceCard(
              icon: Icons.location_on,
              color: AppColors.red,
              label: 'Destination',
              name: ride.dropoffName,
            ),
            const SizedBox(height: 8),
            Text(
              '${formatDistance(ride.distanceM)} · ${formatPrice(ride.price)}',
              style: const TextStyle(color: AppColors.grey),
            ),
            // The ride can only be cancelled before the driver arrives.
            if (ride.status == RideStatus.accepted) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.red,
                  side: const BorderSide(color: AppColors.red),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Cancel ride'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}