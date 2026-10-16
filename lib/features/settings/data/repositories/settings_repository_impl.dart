import 'package:flutter/material.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _dataSource;

  SettingsRepositoryImpl(this._dataSource);

  @override
  SettingsEntity getSettingsSync() {
    return SettingsEntity(
      themeMode: _dataSource.getThemeMode(),
      useDynamicColor: _dataSource.getUseDynamicColor(),
      isGridView: _dataSource.getIsGridView(),
      primaryColorValue: _dataSource.getPrimaryColorValue(),
    );
  }

  @override
  Future<SettingsEntity> getSettings() async {
    return getSettingsSync();
  }

  @override
  Future<void> setThemeMode(ThemeMode themeMode) async {
    await _dataSource.setThemeMode(themeMode);
  }

  @override
  Future<void> setUseDynamicColor(bool enabled) async {
    await _dataSource.setUseDynamicColor(enabled);
  }

  @override
  Future<void> setIsGridView(bool isGrid) async {
    await _dataSource.setIsGridView(isGrid);
  }

  @override
  Future<void> setPrimaryColor(int colorValue) async {
    await _dataSource.setPrimaryColorValue(colorValue);
  }
}
