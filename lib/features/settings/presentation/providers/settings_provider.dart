import 'package:flutter/material.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository;

  late SettingsEntity _settings;
  final bool _isInitialized = true;

  SettingsProvider(this._repository) {
    _settings = _repository.getSettingsSync();
  }

  SettingsEntity get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;
  bool get useDynamicColor => _settings.useDynamicColor;
  bool get isGridView => _settings.isGridView;
  int get primaryColorValue => _settings.primaryColorValue;
  Color get primaryColor => _settings.primaryColor;
  bool get isInitialized => _isInitialized;

  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await _repository.setThemeMode(mode);
  }

  Future<void> setUseDynamicColor(bool enabled) async {
    _settings = _settings.copyWith(useDynamicColor: enabled);
    notifyListeners();
    await _repository.setUseDynamicColor(enabled);
  }

  Future<void> setPrimaryColor(int colorValue) async {
    _settings = _settings.copyWith(primaryColorValue: colorValue);
    notifyListeners();
    await _repository.setPrimaryColor(colorValue);
  }

  Future<void> toggleGridView() async {
    final newValue = !_settings.isGridView;
    _settings = _settings.copyWith(isGridView: newValue);
    notifyListeners();
    await _repository.setIsGridView(newValue);
  }
}
