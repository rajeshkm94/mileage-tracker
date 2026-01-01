import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../history/presentation/providers/fuel_log_provider.dart';
import '../../../vehicles/presentation/providers/vehicle_provider.dart';

class DashboardStats {
  final double avgMileage;
  final double totalDistance;
  final double totalFuel;
  final double totalCost;
  final double bestMileage;
  final double worstMileage;
  final int totalLogs;

  const DashboardStats({
    this.avgMileage = 0,
    this.totalDistance = 0,
    this.totalFuel = 0,
    this.totalCost = 0,
    this.bestMileage = 0,
    this.worstMileage = 0,
    this.totalLogs = 0,
  });
}

final dashboardStatsProvider = Provider<AsyncValue<DashboardStats>>((ref) {
  final logsAsync = ref.watch(fuelLogListProvider);

  return logsAsync.whenData((logs) {
    if (logs.isEmpty) return const DashboardStats();

    double totalDist = 0;
    double totalFuel = 0;
    double totalCost = 0;
    double maxMileage = 0;
    double minMileage = double.infinity;

    for (var log in logs) {
      totalDist += log.distance;
      totalFuel += log.fuel;
      totalCost += log.totalCost ?? 0;
      if (log.mileage > maxMileage) maxMileage = log.mileage;
      if (log.mileage < minMileage) minMileage = log.mileage;
    }

    return DashboardStats(
      avgMileage: totalFuel > 0 ? totalDist / totalFuel : 0,
      totalDistance: totalDist,
      totalFuel: totalFuel,
      totalCost: totalCost,
      bestMileage: maxMileage,
      worstMileage: minMileage == double.infinity ? 0 : minMileage,
      totalLogs: logs.length,
    );
  });
});

final vehicleComparisonProvider = Provider<AsyncValue<List<Map<String, dynamic>>>>((ref) {
  final vehiclesAsync = ref.watch(vehicleListProvider);
  final logsAsync = ref.watch(fuelLogListProvider);

  if (vehiclesAsync.isLoading || logsAsync.isLoading) {
    return const AsyncValue.loading();
  }

  if (vehiclesAsync.hasError || logsAsync.hasError) {
    return const AsyncValue.data([]);
  }

  final vehicles = vehiclesAsync.value ?? [];
  final logs = logsAsync.value ?? [];

  final List<Map<String, dynamic>> comparison = [];

  for (var vehicle in vehicles) {
    final vehicleLogs = logs.where((l) => l.vehicleId == vehicle.id).toList();
    if (vehicleLogs.isEmpty) continue;

    double totalDist = 0;
    double totalFuel = 0;

    for (var log in vehicleLogs) {
      totalDist += log.distance;
      totalFuel += log.fuel;
    }

    comparison.add({
      'name': vehicle.name,
      'avgMileage': totalFuel > 0 ? totalDist / totalFuel : 0,
      'color': vehicle.isFavorite ? 0 : 1, // 0 for primary, 1 for secondary
    });
  }

  return AsyncValue.data(comparison);
});
