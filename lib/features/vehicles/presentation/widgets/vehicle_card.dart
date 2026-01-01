import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../data/models/vehicle_model.dart';
import '../providers/vehicle_provider.dart';

class VehicleCard extends ConsumerWidget {
  final Vehicle vehicle;
  final VoidCallback? onTap;

  const VehicleCard({
    super.key,
    required this.vehicle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppCard(
      onTap: onTap,
      gradient: vehicle.isFavorite
          ? (isDark ? AppColors.darkPrimaryGradient : AppColors.lightPrimaryGradient)
          : null,
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(51),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getVehicleIcon(vehicle.type),
              color: vehicle.isFavorite ? Colors.white : theme.primaryColor,
              size: 30,
            ),
          ),
          const SizedBox(width: AppConstants.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: vehicle.isFavorite ? Colors.white : null,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${vehicle.type} • ${vehicle.model ?? 'No Model'}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: vehicle.isFavorite ? Colors.white70 : theme.textTheme.bodySmall?.color,
                  ),
                ),
                if (vehicle.nextServiceOdometer != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.build_circle_outlined,
                        size: 14,
                        color: vehicle.isFavorite ? Colors.white70 : theme.textTheme.bodySmall?.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Service at: ${vehicle.nextServiceOdometer!.toStringAsFixed(0)} km',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: vehicle.isFavorite ? Colors.white70 : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (vehicle.isFavorite)
            const Icon(Icons.star, color: Colors.white)
          else
            IconButton(
              icon: const Icon(Icons.star_border),
              onPressed: () {
                ref.read(vehicleListProvider.notifier).toggleFavorite(vehicle.id!);
              },
            ),
        ],
      ),
    );
  }

  IconData _getVehicleIcon(String type) {
    switch (type.toLowerCase()) {
      case 'car':
        return Icons.directions_car;
      case 'bike':
      case 'motorcycle':
        return Icons.two_wheeler;
      case 'scooter':
        return Icons.moped;
      case 'truck':
        return Icons.local_shipping;
      default:
        return Icons.directions_car;
    }
  }
}
