import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../data/models/daily_log_model.dart';
import '../../../../data/models/vehicle_model.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';
import '../providers/daily_log_provider.dart';
import '../widgets/daily_bar_chart.dart';

class DailyStatsScreen extends ConsumerStatefulWidget {
  const DailyStatsScreen({super.key});

  @override
  ConsumerState<DailyStatsScreen> createState() => _DailyStatsScreenState();
}

class _DailyStatsScreenState extends ConsumerState<DailyStatsScreen> {
  Vehicle? _selectedVehicle;

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(dailyLogListProvider);
    final vehiclesAsync = ref.watch(vehicleListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Running Stats'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vehicle Selector
            vehiclesAsync.when(
              data: (vehicles) {
                if (vehicles.isEmpty) return const SizedBox.shrink();
                
                return Card(
                  margin: const EdgeInsets.only(bottom: AppConstants.spacingLg),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<Vehicle>(
                        isExpanded: true,
                        hint: const Text('All Vehicles'),
                        value: _selectedVehicle,
                        items: [
                          const DropdownMenuItem<Vehicle>(
                            value: null,
                            child: Text('All Vehicles'),
                          ),
                          ...vehicles.map((v) => DropdownMenuItem(
                            value: v,
                            child: Text(v.name),
                          )),
                        ],
                        onChanged: (v) => setState(() => _selectedVehicle = v),
                      ),
                    ),
                  ),
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            logsAsync.when(
              data: (logs) {
                if (logs.isEmpty) {
                  return const Center(child: Text('No data available'));
                }

                // Filter logs based on selection
                final filteredLogs = _selectedVehicle == null 
                    ? logs 
                    : logs.where((l) => l.vehicleId == _selectedVehicle!.id).toList();

                if (filteredLogs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No logs found for this vehicle'),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(context, 'Last 7 Days'),
                    AppCard(
                      padding: const EdgeInsets.all(16),
                      child: DailyBarChart(logs: filteredLogs),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),

                    _buildSectionTitle(context, 'Weekly Summary'),
                    _buildWeeklyStats(context, filteredLogs),
                    const SizedBox(height: AppConstants.spacingLg),
                    
                    _buildSectionTitle(context, 'Monthly Summary'),
                    _buildMonthlyStats(context, filteredLogs),
                    const SizedBox(height: AppConstants.spacingLg),
                    
                    _buildSectionTitle(context, 'Yearly Summary'),
                    _buildYearlyStats(context, filteredLogs),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildWeeklyStats(BuildContext context, List<DailyLog> logs) {
    // Group by week (ISO week number)
    final Map<String, double> weeklyTotals = {};
    
    for (var log in logs) {
      // Simple week key: Year-Week
      final week = _getWeekNumber(log.date);
      final key = '${log.date.year}-W$week';
      weeklyTotals[key] = (weeklyTotals[key] ?? 0) + log.distance;
    }

    final sortedKeys = weeklyTotals.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      children: sortedKeys.take(5).map((key) {
        return _StatRow(label: key, value: '${weeklyTotals[key]!.toStringAsFixed(1)} km');
      }).toList(),
    );
  }

  Widget _buildMonthlyStats(BuildContext context, List<DailyLog> logs) {
    // Group by YearMonth sortable string
    final Map<String, double> sortableTotals = {};
    for (var log in logs) {
      final key = DateFormat('yyyy-MM').format(log.date);
      sortableTotals[key] = (sortableTotals[key] ?? 0) + log.distance;
    }
    
    final sortedKeys = sortableTotals.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      children: sortedKeys.take(6).map((key) {
        final date = DateTime.parse('$key-01');
        final label = DateFormat('MMMM yyyy').format(date);
        return _StatRow(label: label, value: '${sortableTotals[key]!.toStringAsFixed(1)} km');
      }).toList(),
    );
  }

  Widget _buildYearlyStats(BuildContext context, List<DailyLog> logs) {
    final Map<int, double> yearlyTotals = {};
    
    for (var log in logs) {
      yearlyTotals[log.date.year] = (yearlyTotals[log.date.year] ?? 0) + log.distance;
    }

    final sortedYears = yearlyTotals.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      children: sortedYears.map((year) {
        return _StatRow(label: year.toString(), value: '${yearlyTotals[year]!.toStringAsFixed(1)} km');
      }).toList(),
    );
  }

  int _getWeekNumber(DateTime date) {
    final dayOfYear = int.parse(DateFormat('D').format(date));
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
