import '../../../models/fuel_log_model.dart';
import '../database_helper.dart';

class FuelLogDao {
  final DatabaseHelper _dbHelper;

  FuelLogDao(this._dbHelper);

  Future<int> insert(FuelLog log) async {
    final db = await _dbHelper.database;
    return await db.insert('fuel_logs', log.toMap());
  }

  Future<List<FuelLog>> getAll({int? limit, int? offset}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'fuel_logs',
      orderBy: 'log_date DESC',
      limit: limit,
      offset: offset,
    );
    return List.generate(maps.length, (i) => FuelLog.fromMap(maps[i]));
  }

  Future<List<FuelLog>> getByVehicleId(int vehicleId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'fuel_logs',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'log_date DESC',
    );
    return List.generate(maps.length, (i) => FuelLog.fromMap(maps[i]));
  }

  Future<List<FuelLog>> getByDateRange(DateTime start, DateTime end) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'fuel_logs',
      where: 'log_date BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'log_date DESC',
    );
    return List.generate(maps.length, (i) => FuelLog.fromMap(maps[i]));
  }

  Future<FuelLog?> getLastLogForVehicle(int vehicleId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'fuel_logs',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'odometer DESC, log_date DESC',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return FuelLog.fromMap(maps.first);
    }
    return null;
  }

  Future<int> update(FuelLog log) async {
    final db = await _dbHelper.database;
    return await db.update(
      'fuel_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'fuel_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
