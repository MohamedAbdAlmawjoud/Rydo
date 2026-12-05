import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/utils/formatters.dart';
import 'package:rydo/core/widgets/place_card.dart';

class TripSummaryView extends StatelessWidget {
  const TripSummaryView({super.key, required this.ride, required this.onDone});

  final Ride ride;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            const Icon(Icons.check_circle, color: AppColors.green, size: 80),
            const SizedBox(height: 16),
            const Text(
              'Trip completed',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              formatPrice(ride.price),
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: AppColors.green,
              ),
            ),
            const Text('You earned', style: TextStyle(color: AppColors.grey)),
            const SizedBox(height: 24),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlaceCard(
                      icon: Icons.circle,
                      iconSize: 14,
                      color: AppColors.green,
                      label: 'Pickup',
                      name: ride.pickupName,
                    ),
                    const SizedBox(height: 12),
                    PlaceCard(
                      icon: Icons.location_on,
                      color: AppColors.red,
                      label: 'Dropoff',
                      name: ride.dropoffName,
                    ),
                    const Divider(height: 24),
                    Text('Distance: ${formatDistance(ride.distanceM)}'),
                  ],
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: onDone,
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
