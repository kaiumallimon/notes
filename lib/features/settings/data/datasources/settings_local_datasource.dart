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
  int getPrimaryColorValue();
  Future<void> setPrimaryColorValue(int colorValue);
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

  @override
  int getPrimaryColorValue() {
    return _prefs.getInt(AppKeys.primaryColorKey) ?? 0xFF8A5A00;
  }

  @override
  Future<void> setPrimaryColorValue(int colorValue) async {
    await _prefs.setInt(AppKeys.primaryColorKey, colorValue);
  }
}
