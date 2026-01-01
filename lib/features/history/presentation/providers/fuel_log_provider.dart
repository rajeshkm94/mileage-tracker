import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/datasources/local/daos/fuel_log_dao.dart';
import '../../../../data/datasources/local/database_helper.dart';
import '../../../../data/models/fuel_log_model.dart';
import '../../data/repositories/fuel_log_repository_impl.dart';
import '../../domain/repositories/fuel_log_repository.dart';

final fuelLogRepositoryProvider = Provider<FuelLogRepository>((ref) {
  return FuelLogRepositoryImpl(FuelLogDao(DatabaseHelper.instance));
});

final fuelLogListProvider = StateNotifierProvider<FuelLogListNotifier, AsyncValue<List<FuelLog>>>((ref) {
  return FuelLogListNotifier(ref.watch(fuelLogRepositoryProvider));
});

class FuelLogListNotifier extends StateNotifier<AsyncValue<List<FuelLog>>> {
  final FuelLogRepository _repository;

  FuelLogListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadLogs();
  }

  Future<void> loadLogs() async {
    try {
      final logs = await _repository.getLogs();
      state = AsyncValue.data(logs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addLog(FuelLog log) async {
    try {
      await _repository.createLog(log);
      await loadLogs();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteLog(int id) async {
    try {
      await _repository.deleteLog(id);
      await loadLogs();
    } catch (e) {
      // Handle error
    }
  }

  Future<FuelLog?> getLastLog(int vehicleId) async {
    return await _repository.getLastLog(vehicleId);
  }
}
