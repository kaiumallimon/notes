import 'package:flutter/material.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository;

  SettingsEntity _settings = const SettingsEntity();
  bool _isInitialized = false;

  SettingsProvider(this._repository) {
    _loadSettings();
  }

  SettingsEntity get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;
  bool get useDynamicColor => _settings.useDynamicColor;
  bool get isGridView => _settings.isGridView;
  bool get isInitialized => _isInitialized;

  Future<void> _loadSettings() async {
    _settings = await _repository.getSettings();
    _isInitialized = true;
    notifyListeners();
  }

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

  Future<void> toggleGridView() async {
    final newValue = !_settings.isGridView;
    _settings = _settings.copyWith(isGridView: newValue);
    notifyListeners();
    await _repository.setIsGridView(newValue);
  }
}
