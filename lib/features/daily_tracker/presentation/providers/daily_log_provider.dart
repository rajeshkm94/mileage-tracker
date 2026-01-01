import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/datasources/local/daos/daily_log_dao.dart';
import '../../../../data/datasources/local/database_helper.dart';
import '../../../../data/models/daily_log_model.dart';
import '../../data/repositories/daily_log_repository_impl.dart';
import '../../domain/repositories/daily_log_repository.dart';

final dailyLogRepositoryProvider = Provider<DailyLogRepository>((ref) {
  return DailyLogRepositoryImpl(DailyLogDao(DatabaseHelper.instance));
});

final dailyLogListProvider = StateNotifierProvider<DailyLogListNotifier, AsyncValue<List<DailyLog>>>((ref) {
  return DailyLogListNotifier(ref.watch(dailyLogRepositoryProvider));
});

class DailyLogListNotifier extends StateNotifier<AsyncValue<List<DailyLog>>> {
  final DailyLogRepository _repository;

  DailyLogListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadLogs();
  }

  Future<void> loadLogs() async {
    try {
      state = const AsyncValue.loading();
      final logs = await _repository.getLogs();
      state = AsyncValue.data(logs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addLog(DailyLog log) async {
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

  Future<DailyLog?> getLastLog(int vehicleId) async {
    return await _repository.getLastLog(vehicleId);
  }
}
