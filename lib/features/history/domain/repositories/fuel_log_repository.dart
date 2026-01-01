import '../../../../data/models/fuel_log_model.dart';

abstract class FuelLogRepository {
  Future<List<FuelLog>> getLogs({int? limit, int? offset});
  Future<List<FuelLog>> getLogsByVehicleId(int vehicleId);
  Future<List<FuelLog>> getLogsByDateRange(DateTime start, DateTime end);
  Future<FuelLog?> getLastLog(int vehicleId);
  Future<int> createLog(FuelLog log);
  Future<int> updateLog(FuelLog log);
  Future<int> deleteLog(int id);
}
