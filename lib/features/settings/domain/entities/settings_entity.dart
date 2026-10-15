import 'package:flutter/material.dart';

/// Domain entity representing user settings and appearance preferences.
class SettingsEntity {
  final ThemeMode themeMode;
  final bool useDynamicColor;
  final bool isGridView;

  const SettingsEntity({
    this.themeMode = ThemeMode.system,
    this.useDynamicColor = true,
    this.isGridView = true,
  });

  SettingsEntity copyWith({
    ThemeMode? themeMode,
    bool? useDynamicColor,
    bool? isGridView,
  }) {
    return SettingsEntity(
      themeMode: themeMode ?? this.themeMode,
      useDynamicColor: useDynamicColor ?? this.useDynamicColor,
      isGridView: isGridView ?? this.isGridView,
    );
  }
}
