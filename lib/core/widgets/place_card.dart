import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/theme/app_colors.dart';

class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.name,
    this.iconSize = 22,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String name;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: Icon(icon, color: color, size: iconSize),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}