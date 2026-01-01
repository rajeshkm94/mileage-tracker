import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/datasources/local/daos/vehicle_dao.dart';
import '../../../../data/datasources/local/database_helper.dart';
import '../../../../data/models/vehicle_model.dart';
import '../../data/repositories/vehicle_repository_impl.dart';
import '../../domain/repositories/vehicle_repository.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return VehicleRepositoryImpl(VehicleDao(DatabaseHelper.instance));
});

final vehicleListProvider = StateNotifierProvider<VehicleListNotifier, AsyncValue<List<Vehicle>>>((ref) {
  return VehicleListNotifier(ref.watch(vehicleRepositoryProvider));
});

class VehicleListNotifier extends StateNotifier<AsyncValue<List<Vehicle>>> {
  final VehicleRepository _repository;

  VehicleListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadVehicles();
  }

  Future<void> loadVehicles() async {
    try {
      final vehicles = await _repository.getVehicles();
      state = AsyncValue.data(vehicles);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    try {
      await _repository.createVehicle(vehicle);
      await loadVehicles();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    try {
      await _repository.updateVehicle(vehicle);
      await loadVehicles();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteVehicle(int id) async {
    try {
      await _repository.deleteVehicle(id);
      await loadVehicles();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> toggleFavorite(int id) async {
    try {
      await _repository.setFavoriteVehicle(id);
      await loadVehicles();
    } catch (e) {
      // Handle error
    }
  }
}
