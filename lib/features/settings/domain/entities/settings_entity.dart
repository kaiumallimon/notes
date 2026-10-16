import 'package:flutter/material.dart';

/// Domain entity representing user settings and appearance preferences.
class SettingsEntity {
  final ThemeMode themeMode;
  final bool useDynamicColor;
  final bool isGridView;
  final int primaryColorValue;

  const SettingsEntity({
    this.themeMode = ThemeMode.system,
    this.useDynamicColor = true,
    this.isGridView = true,
    this.primaryColorValue = 0xFF8A5A00,
  });

  Color get primaryColor => Color(primaryColorValue);

  SettingsEntity copyWith({
    ThemeMode? themeMode,
    bool? useDynamicColor,
    bool? isGridView,
    int? primaryColorValue,
  }) {
    return SettingsEntity(
      themeMode: themeMode ?? this.themeMode,
      useDynamicColor: useDynamicColor ?? this.useDynamicColor,
      isGridView: isGridView ?? this.isGridView,
      primaryColorValue: primaryColorValue ?? this.primaryColorValue,
    );
  }
}
