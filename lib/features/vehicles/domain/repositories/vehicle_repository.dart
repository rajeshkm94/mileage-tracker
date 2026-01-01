import '../../../../data/models/vehicle_model.dart';

abstract class VehicleRepository {
  Future<List<Vehicle>> getVehicles();
  Future<Vehicle?> getVehicleById(int id);
  Future<Vehicle?> getFavoriteVehicle();
  Future<int> createVehicle(Vehicle vehicle);
  Future<int> updateVehicle(Vehicle vehicle);
  Future<int> deleteVehicle(int id);
  Future<void> setFavoriteVehicle(int id);
}
