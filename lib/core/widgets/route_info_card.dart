import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/models/route_result.dart';
import 'package:rydo/core/theme/app_colors.dart';
import 'package:rydo/core/utils/formatters.dart';
import 'package:rydo/core/utils/pricing.dart';

import 'place_card.dart';

class RouteInfoCard extends StatelessWidget {
  const RouteInfoCard({
    super.key,
    required this.startName,
    required this.destinationName,
    required this.route,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.onClear,
    this.onRequest,
  });

  final String? startName;
  final String? destinationName;
  final RouteResult? route;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final VoidCallback onClear;
  final VoidCallback? onRequest;

  @override
  Widget build(BuildContext context) {
    final canRequest =
        onRequest != null &&
        route != null &&
        !isLoading &&
        errorMessage == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PlaceCard(
          icon: Icons.circle,
          iconSize: 14,
          color: AppColors.green,
          label: 'You are here',
          name: startName ?? 'Finding place name...',
        ),
        // Thin connector between the two places
        Padding(
          padding: const EdgeInsets.only(left: 11, top: 4, bottom: 4),
          child: Container(width: 2, height: 14, color: Colors.black12),
        ),
        PlaceCard(
          icon: Icons.location_on,
          color: AppColors.red,
          label: 'Destination',
          name: destinationName ?? 'Finding place name...',
        ),
        const SizedBox(height: 16),
        _summary(),
        const SizedBox(height: 12),
        if (canRequest) ...[
          ElevatedButton(
            onPressed: onRequest,
            child: Text(
              'Request Ride · '
              '${formatPrice(calculatePrice(route!.distanceMeters))}',
            ),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton(
          onPressed: onClear,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Text('Clear'),
        ),
      ],
    );
  }

  Widget _summary() {
    if (isLoading) {
      return const Row(
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Finding the best route...'),
        ],
      );
    }

    if (errorMessage != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(errorMessage!, style: const TextStyle(color: AppColors.red)),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      );
    }

    final r = route;
    if (r == null) return const SizedBox.shrink();

    return Row(
      children: [
        Expanded(
          child: _Stat(
            icon: Icons.route,
            value: formatDistance(r.distanceMeters),
            label: 'Distance',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Stat(
            icon: Icons.schedule,
            value: formatDuration(r.durationSeconds),
            label: 'Est. time',
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
