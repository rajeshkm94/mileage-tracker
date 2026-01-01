import 'package:sqflite/sqflite.dart';
import '../../../models/app_setting_model.dart';
import '../database_helper.dart';

class SettingsDao {
  final DatabaseHelper _dbHelper;

  SettingsDao(this._dbHelper);

  Future<int> insertOrUpdate(AppSetting setting) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'settings',
      setting.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<AppSetting?> getByKey(String key) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (maps.isNotEmpty) {
      return AppSetting.fromMap(maps.first);
    }
    return null;
  }

  Future<List<AppSetting>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('settings');
    return List.generate(maps.length, (i) => AppSetting.fromMap(maps[i]));
  }
}
