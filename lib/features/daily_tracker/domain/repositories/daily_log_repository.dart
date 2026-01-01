import '../../../../data/models/daily_log_model.dart';

abstract class DailyLogRepository {
  Future<List<DailyLog>> getLogs();
  Future<List<DailyLog>> getLogsByVehicle(int vehicleId);
  Future<List<DailyLog>> getLogsByDateRange(DateTime start, DateTime end);
  Future<DailyLog?> getLastLog(int vehicleId);
  Future<int> createLog(DailyLog log);
  Future<int> updateLog(DailyLog log);
  Future<void> deleteLog(int id);
}
