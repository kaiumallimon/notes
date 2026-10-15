import 'package:flutter/material.dart';
import '../entities/settings_entity.dart';

abstract class SettingsRepository {
  Future<SettingsEntity> getSettings();
  Future<void> setThemeMode(ThemeMode themeMode);
  Future<void> setUseDynamicColor(bool enabled);
  Future<void> setIsGridView(bool isGrid);
}
