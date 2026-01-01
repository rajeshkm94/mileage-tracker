import '../../../../data/datasources/local/daos/daily_log_dao.dart';
import '../../../../data/models/daily_log_model.dart';
import '../../domain/repositories/daily_log_repository.dart';

class DailyLogRepositoryImpl implements DailyLogRepository {
  final DailyLogDao _dailyLogDao;

  DailyLogRepositoryImpl(this._dailyLogDao);

  @override
  Future<List<DailyLog>> getLogs() => _dailyLogDao.getAll();

  @override
  Future<List<DailyLog>> getLogsByVehicle(int vehicleId) => 
      _dailyLogDao.getByVehicleId(vehicleId);

  @override
  Future<List<DailyLog>> getLogsByDateRange(DateTime start, DateTime end) => 
      _dailyLogDao.getByDateRange(start, end);

  @override
  Future<DailyLog?> getLastLog(int vehicleId) => _dailyLogDao.getLastLogForVehicle(vehicleId);

  @override
  Future<int> createLog(DailyLog log) => _dailyLogDao.insert(log);

  @override
  Future<int> updateLog(DailyLog log) => _dailyLogDao.update(log);

  @override
  Future<void> deleteLog(int id) => _dailyLogDao.delete(id);
}
