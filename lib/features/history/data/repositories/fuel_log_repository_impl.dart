import '../../../../data/datasources/local/daos/fuel_log_dao.dart';
import '../../../../data/models/fuel_log_model.dart';
import '../../domain/repositories/fuel_log_repository.dart';

class FuelLogRepositoryImpl implements FuelLogRepository {
  final FuelLogDao _fuelLogDao;

  FuelLogRepositoryImpl(this._fuelLogDao);

  @override
  Future<List<FuelLog>> getLogs({int? limit, int? offset}) => 
      _fuelLogDao.getAll(limit: limit, offset: offset);

  @override
  Future<List<FuelLog>> getLogsByVehicleId(int vehicleId) => 
      _fuelLogDao.getByVehicleId(vehicleId);

  @override
  Future<List<FuelLog>> getLogsByDateRange(DateTime start, DateTime end) => 
      _fuelLogDao.getByDateRange(start, end);

  @override
  Future<FuelLog?> getLastLog(int vehicleId) => _fuelLogDao.getLastLogForVehicle(vehicleId);

  @override
  Future<int> createLog(FuelLog log) => _fuelLogDao.insert(log);

  @override
  Future<int> updateLog(FuelLog log) => _fuelLogDao.update(log);

  @override
  Future<int> deleteLog(int id) => _fuelLogDao.delete(id);
}
