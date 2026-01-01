import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../history/presentation/providers/fuel_log_provider.dart';
import '../providers/stats_provider.dart';
import '../widgets/mileage_trend_chart.dart';
import '../widgets/stat_card.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final logsAsync = ref.watch(fuelLogListProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(
            title: Text('Dashboard'),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Key Metrics Grid
                statsAsync.when(
                  data: (stats) => GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: AppConstants.spacingMd,
                    crossAxisSpacing: AppConstants.spacingMd,
                    childAspectRatio: 1.3,
                    children: [
                      StatCard(
                        title: 'Avg Mileage',
                        value: '${stats.avgMileage.toStringAsFixed(1)} km/l',
                        icon: Icons.speed,
                        color: Colors.blue,
                      ),
                      StatCard(
                        title: 'Total Cost',
                        value: '₹${stats.totalCost.toStringAsFixed(0)}',
                        icon: Icons.currency_rupee,
                        color: Colors.green,
                      ),
                      StatCard(
                        title: 'Total Distance',
                        value: '${stats.totalDistance.toStringAsFixed(0)} km',
                        icon: Icons.map,
                        color: Colors.orange,
                      ),
                      StatCard(
                        title: 'Total Fuel',
                        value: '${stats.totalFuel.toStringAsFixed(0)} L',
                        icon: Icons.local_gas_station,
                        color: Colors.red,
                      ),
                    ],
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: AppConstants.spacingLg),

                // Mileage Trend Chart
                Text(
                  'Mileage Trend',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppConstants.spacingMd),
                SizedBox(
                  height: 250,
                  child: AppCard(
                    padding: const EdgeInsets.only(
                      right: AppConstants.spacingMd,
                      top: AppConstants.spacingLg,
                      bottom: AppConstants.spacingMd,
                    ),
                    child: logsAsync.when(
                      data: (logs) => MileageTrendChart(logs: logs),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const Center(child: Text('Error loading chart')),
                    ),
                  ),
                ),
                
                const SizedBox(height: AppConstants.spacingXl),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
