import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/utils/formatters.dart';
import 'package:rydo/core/widgets/place_card.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.ride,
    required this.onAccept,
    required this.onDecline,
  });

  final Ride ride;

  /// Null disables the button (while another accept is running).
  final VoidCallback? onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'New ride request',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
                Text(
                  formatPrice(ride.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.green,
                  ),
                ),
              ],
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
              'Trip distance: ${formatDistance(ride.distanceM)}',
              style: const TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
