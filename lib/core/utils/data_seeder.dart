import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/history/presentation/providers/fuel_log_provider.dart';
import '../../features/vehicles/presentation/providers/vehicle_provider.dart';
import '../../data/models/vehicle_model.dart';
import '../../data/models/fuel_log_model.dart';

class DataSeeder {
  final WidgetRef ref;

  DataSeeder(this.ref);

  Future<void> seedData() async {
    final vehicleNotifier = ref.read(vehicleListProvider.notifier);
    final logNotifier = ref.read(fuelLogListProvider.notifier);

    // Check if data exists
    final vehicles = await ref.read(vehicleRepositoryProvider).getVehicles();
    if (vehicles.isNotEmpty) return;

    // Seed Vehicles
    final car = Vehicle(
      name: 'Honda City',
      type: 'Car',
      model: '2023 ZX CVT',
      registrationNumber: 'KA 01 AB 1234',
      isFavorite: true,
      createdAt: DateTime.now(),
    );

    final bike = Vehicle(
      name: 'Royal Enfield',
      type: 'Bike',
      model: 'Classic 350',
      registrationNumber: 'KA 05 XY 9876',
      createdAt: DateTime.now(),
    );

    await vehicleNotifier.addVehicle(car);
    await vehicleNotifier.addVehicle(bike);

    // Reload to get IDs
    final savedVehicles = await ref.read(vehicleRepositoryProvider).getVehicles();
    final savedCar = savedVehicles.firstWhere((v) => v.name == 'Honda City');
    final savedBike = savedVehicles.firstWhere((v) => v.name == 'Royal Enfield');

    // Seed Logs for Car
    final random = Random();
    DateTime date = DateTime.now().subtract(const Duration(days: 60));
    
    for (int i = 0; i < 5; i++) {
      double distance = 300 + random.nextDouble() * 100;
      double fuel = 25 + random.nextDouble() * 10;
      double price = 100 + random.nextDouble() * 5;
      
      await logNotifier.addLog(FuelLog(
        vehicleId: savedCar.id!,
        distance: distance,
        fuel: fuel,
        mileage: distance / fuel,
        fuelPrice: price,
        totalCost: fuel * price,
        logDate: date,
        createdAt: DateTime.now(),
      ));
      
      date = date.add(const Duration(days: 12));
    }

    // Seed Logs for Bike
    date = DateTime.now().subtract(const Duration(days: 45));
    for (int i = 0; i < 4; i++) {
      double distance = 150 + random.nextDouble() * 50;
      double fuel = 5 + random.nextDouble() * 3;
      double price = 100 + random.nextDouble() * 5;
      
      await logNotifier.addLog(FuelLog(
        vehicleId: savedBike.id!,
        distance: distance,
        fuel: fuel,
        mileage: distance / fuel,
        fuelPrice: price,
        totalCost: fuel * price,
        logDate: date,
        createdAt: DateTime.now(),
      ));
      
      date = date.add(const Duration(days: 10));
    }
  }
}
