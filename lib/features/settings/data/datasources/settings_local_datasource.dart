import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_keys.dart';

abstract class SettingsLocalDataSource {
  ThemeMode getThemeMode();
  Future<void> setThemeMode(ThemeMode mode);
  bool getUseDynamicColor();
  Future<void> setUseDynamicColor(bool enabled);
  bool getIsGridView();
  Future<void> setIsGridView(bool isGrid);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  final SharedPreferences _prefs;

  SettingsLocalDataSourceImpl(this._prefs);

  @override
  ThemeMode getThemeMode() {
    final index = _prefs.getInt(AppKeys.themeModeKey);
    if (index == null || index < 0 || index >= ThemeMode.values.length) {
      return ThemeMode.system;
    }
    return ThemeMode.values[index];
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(AppKeys.themeModeKey, mode.index);
  }

  @override
  bool getUseDynamicColor() {
    return _prefs.getBool(AppKeys.dynamicColorKey) ?? true;
  }

  @override
  Future<void> setUseDynamicColor(bool enabled) async {
    await _prefs.setBool(AppKeys.dynamicColorKey, enabled);
  }

  @override
  bool getIsGridView() {
    return _prefs.getBool(AppKeys.isGridViewKey) ?? true;
  }

  @override
  Future<void> setIsGridView(bool isGrid) async {
    await _prefs.setBool(AppKeys.isGridViewKey, isGrid);
  }
}
