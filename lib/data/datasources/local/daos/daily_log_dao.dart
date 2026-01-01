import '../../../models/daily_log_model.dart';
import '../database_helper.dart';

class DailyLogDao {
  final DatabaseHelper _dbHelper;

  DailyLogDao(this._dbHelper);

  Future<int> insert(DailyLog log) async {
    final db = await _dbHelper.database;
    return await db.insert('daily_logs', log.toMap());
  }

  Future<List<DailyLog>> getAll({int? limit, int? offset}) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'daily_logs',
      orderBy: 'date DESC',
      limit: limit,
      offset: offset,
    );
    return List.generate(maps.length, (i) => DailyLog.fromMap(maps[i]));
  }

  Future<List<DailyLog>> getByVehicleId(int vehicleId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'daily_logs',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => DailyLog.fromMap(maps[i]));
  }

  Future<List<DailyLog>> getByDateRange(DateTime start, DateTime end) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'daily_logs',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => DailyLog.fromMap(maps[i]));
  }

  Future<DailyLog?> getLastLogForVehicle(int vehicleId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'daily_logs',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'end_km DESC, date DESC',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return DailyLog.fromMap(maps.first);
    }
    return null;
  }

  Future<int> update(DailyLog log) async {
    final db = await _dbHelper.database;
    return await db.update(
      'daily_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'daily_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
