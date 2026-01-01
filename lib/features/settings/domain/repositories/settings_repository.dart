import '../../../../data/models/app_setting_model.dart';

abstract class SettingsRepository {
  Future<void> saveSetting(AppSetting setting);
  Future<AppSetting?> getSetting(String key);
  Future<List<AppSetting>> getAllSettings();
}
