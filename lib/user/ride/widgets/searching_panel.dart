import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/models/ride.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/utils/formatters.dart';

class SearchingPanel extends StatelessWidget {
  const SearchingPanel({super.key, required this.ride, required this.onCancel});

  final Ride ride;
  final VoidCallback onCancel;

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
            const Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text(
                  'Looking for a Rydo driver...',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Estimated fare: ${formatPrice(ride.price)}',
              style: const TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 16),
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
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
