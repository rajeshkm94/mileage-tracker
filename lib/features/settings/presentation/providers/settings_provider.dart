import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/datasources/local/daos/settings_dao.dart';
import '../../../../data/datasources/local/database_helper.dart';
import '../../../../data/models/app_setting_model.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(SettingsDao(DatabaseHelper.instance));
});

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(settingsRepositoryProvider));
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final SettingsRepository _repository;
  static const String _key = 'theme_mode';

  ThemeModeNotifier(this._repository) : super(ThemeMode.system) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final setting = await _repository.getSetting(_key);
    if (setting != null) {
      state = _parseThemeMode(setting.value);
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    await _repository.saveSetting(AppSetting(key: _key, value: mode.toString()));
  }

  ThemeMode _parseThemeMode(String value) {
    return ThemeMode.values.firstWhere(
      (e) => e.toString() == value,
      orElse: () => ThemeMode.system,
    );
  }
}
