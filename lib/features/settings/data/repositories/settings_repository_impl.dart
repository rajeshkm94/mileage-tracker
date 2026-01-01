import '../../../../data/datasources/local/daos/settings_dao.dart';
import '../../../../data/models/app_setting_model.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsDao _settingsDao;

  SettingsRepositoryImpl(this._settingsDao);

  @override
  Future<void> saveSetting(AppSetting setting) => _settingsDao.insertOrUpdate(setting);

  @override
  Future<AppSetting?> getSetting(String key) => _settingsDao.getByKey(key);

  @override
  Future<List<AppSetting>> getAllSettings() => _settingsDao.getAll();
}
