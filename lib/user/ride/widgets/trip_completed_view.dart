import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/utils/formatters.dart';
import 'package:rydo/core/widgets/place_card.dart';

class TripCompletedView extends StatefulWidget {
  const TripCompletedView({super.key, required this.ride, required this.onDone});

  final Ride ride;
  final VoidCallback onDone;

  @override
  State<TripCompletedView> createState() => _TripCompletedViewState();
}

class _TripCompletedViewState extends State<TripCompletedView> {
  int _rating = 5; // local only, not saved

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            const Icon(Icons.check_circle, color: AppColors.green, size: 96),
            const SizedBox(height: 16),
            const Text(
              "You've arrived with Rydo!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 2,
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
                      label: 'From',
                      name: ride.pickupName,
                    ),
                    const SizedBox(height: 12),
                    PlaceCard(
                      icon: Icons.location_on,
                      color: AppColors.red,
                      label: 'To',
                      name: ride.dropoffName,
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(formatDistance(ride.distanceM)),
                        Text(
                          formatPrice(ride.price),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return IconButton(
                  onPressed: () => setState(() => _rating = i + 1),
                  icon: Icon(
                    i < _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 36,
                  ),
                );
              }),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: widget.onDone,
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}