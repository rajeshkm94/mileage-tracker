import '../../../../data/datasources/local/daos/vehicle_dao.dart';
import '../../../../data/models/vehicle_model.dart';
import '../../domain/repositories/vehicle_repository.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  final VehicleDao _vehicleDao;

  VehicleRepositoryImpl(this._vehicleDao);

  @override
  Future<List<Vehicle>> getVehicles() => _vehicleDao.getAll();

  @override
  Future<Vehicle?> getVehicleById(int id) => _vehicleDao.getById(id);

  @override
  Future<Vehicle?> getFavoriteVehicle() => _vehicleDao.getFavorite();

  @override
  Future<int> createVehicle(Vehicle vehicle) => _vehicleDao.insert(vehicle);

  @override
  Future<int> updateVehicle(Vehicle vehicle) => _vehicleDao.update(vehicle);

  @override
  Future<int> deleteVehicle(int id) => _vehicleDao.delete(id);

  @override
  Future<void> setFavoriteVehicle(int id) async {
    // First, unset current favorite if any
    final currentFavorite = await _vehicleDao.getFavorite();
    if (currentFavorite != null) {
      await _vehicleDao.update(currentFavorite.copyWith(isFavorite: false));
    }
    
    // Set new favorite
    final newFavorite = await _vehicleDao.getById(id);
    if (newFavorite != null) {
      await _vehicleDao.update(newFavorite.copyWith(isFavorite: true));
    }
  }
}
