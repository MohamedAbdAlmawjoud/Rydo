import 'package:material_ui/material_ui.dart';

import 'package:rydo/core/theme/app_colors.dart';

/// Demo data: the task has no driver profiles.
class DriverInfoCard extends StatelessWidget {
  const DriverInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.blue,
          child: Icon(Icons.person, color: Colors.white),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Ahmed Ali',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.star, color: Colors.amber, size: 16),
                  Text(' 4.8'),
                ],
              ),
              Text(
                'Toyota Corolla · ABC 1234',
                style: TextStyle(color: AppColors.grey),
              ),
            ],
          ),
        ),
        IconButton(onPressed: () {}, icon: const Icon(Icons.call)),
        IconButton(onPressed: () {}, icon: const Icon(Icons.message)),
      ],
    );
  }
}
