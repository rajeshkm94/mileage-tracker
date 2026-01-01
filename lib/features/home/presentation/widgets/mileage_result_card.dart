import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/animated_counter.dart';
import '../../../../core/widgets/app_card.dart';
import '../providers/mileage_calculator_provider.dart';

class MileageResultCard extends ConsumerWidget {
  const MileageResultCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mileageCalculatorProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (state.result == null) return const SizedBox.shrink();

    return AppCard(
      gradient: isDark ? AppColors.darkPrimaryGradient : AppColors.lightPrimaryGradient,
      child: Column(
        children: [
          Text(
            'Calculated Mileage',
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              AnimatedCounter(
                value: state.result!,
                style: theme.textTheme.displayLarge?.copyWith(color: Colors.white),
                decimalPlaces: 2,
              ),
              const SizedBox(width: AppConstants.spacingXs),
              Text(
                'km/l',
                style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacingMd,
              vertical: AppConstants.spacingXs,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(51),
              borderRadius: BorderRadius.circular(AppConstants.radiusXl),
            ),
            child: Text(
              state.efficiencyRating,
              style: theme.textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (state.costPerKm != null) ...[
            const SizedBox(height: AppConstants.spacingMd),
            Divider(color: Colors.white.withAlpha(51)),
            const SizedBox(height: AppConstants.spacingSm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cost per km',
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
                Text(
                  '₹${state.costPerKm!.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
