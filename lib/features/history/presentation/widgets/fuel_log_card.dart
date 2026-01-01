import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../data/models/fuel_log_model.dart';

class FuelLogCard extends StatelessWidget {
  final FuelLog log;
  final VoidCallback? onTap;

  const FuelLogCard({
    super.key,
    required this.log,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, yyyy');

    Color mileageColor;
    if (log.mileage > 20) {
      mileageColor = isDark ? AppColors.darkSuccess : AppColors.lightSuccess;
    } else if (log.mileage < 10) {
      mileageColor = isDark ? AppColors.darkError : AppColors.lightError;
    } else {
      mileageColor = isDark ? AppColors.darkWarning : AppColors.lightWarning;
    }

    return AppCard(
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: mileageColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: AppConstants.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateFormat.format(log.logDate),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.textTheme.bodySmall?.color,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: mileageColor.withAlpha(26),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${log.mileage.toStringAsFixed(1)} km/l',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: mileageColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingSm),
                  Row(
                    children: [
                      _buildStat(
                        context,
                        Icons.straighten,
                        '${log.distance.toStringAsFixed(1)} km',
                      ),
                      const SizedBox(width: AppConstants.spacingLg),
                      _buildStat(
                        context,
                        Icons.local_gas_station,
                        '${log.fuel.toStringAsFixed(1)} L',
                      ),
                      if (log.totalCost != null) ...[
                        const SizedBox(width: AppConstants.spacingLg),
                        _buildStat(
                          context,
                          Icons.currency_rupee,
                          log.totalCost!.toStringAsFixed(2),
                        ),
                      ],
                    ],
                  ),
                  if (log.odometer != null || !log.isFullTank) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (log.odometer != null) ...[
                          Icon(
                            Icons.speed,
                            size: 14,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${log.odometer!.toStringAsFixed(1)} km',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (!log.isFullTank)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Partial Fill',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: theme.textTheme.bodySmall?.color,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
