import 'package:flutter/material.dart';

/// Material 3 Color definitions and custom golden palette.
/// Provides semantic color constants and note card tonal tint options.
abstract final class AppColors {
  // Golden Seed Color
  static const Color seedColor = Color(0xFF8A5A00);

  // Static Primary Colors for User Selection (when dynamic wallpaper color is disabled)
  static const List<Color> customPrimaryColors = [
    Color(0xFF8A5A00), // Golden Amber (Default)
    Color(0xFF1A73E8), // Google Blue
    Color(0xFF6750A4), // Material 3 Purple
    Color(0xFF00875A), // Emerald Green
    Color(0xFFE37400), // Warm Orange
    Color(0xFFD93025), // Crimson Red
    Color(0xFF00796B), // Deep Teal
    Color(0xFFD81B60), // Rose Pink
  ];

  // Light Golden Palette tokens
  static const Color lightPrimary = Color(0xFF8A5A00);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFFFDEA6);
  static const Color lightOnPrimaryContainer = Color(0xFF2B1700);
  static const Color lightSecondary = Color(0xFF745A2F);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFFFDFA0);
  static const Color lightOnSecondaryContainer = Color(0xFF261900);
  static const Color lightTertiary = Color(0xFF526600);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);
  static const Color lightTertiaryContainer = Color(0xFFD5ED7F);
  static const Color lightOnTertiaryContainer = Color(0xFF161F00);
  static const Color lightSurface = Color(0xFFFFFBF5);
  static const Color lightOnSurface = Color(0xFF201B13);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFFAF3E9);
  static const Color lightSurfaceContainer = Color(0xFFF4EEE4);
  static const Color lightSurfaceContainerHigh = Color(0xFFEFE8DE);
  static const Color lightSurfaceContainerHighest = Color(0xFFE9E2D8);
  static const Color lightOutline = Color(0xFF827667);
  static const Color lightOutlineVariant = Color(0xFFD5C4B4);
  static const Color lightError = Color(0xFFBA1A1A);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF410002);

  // Dark Golden Palette tokens
  static const Color darkPrimary = Color(0xFFFFBA38);
  static const Color darkOnPrimary = Color(0xFF482D00);
  static const Color darkPrimaryContainer = Color(0xFF674300);
  static const Color darkOnPrimaryContainer = Color(0xFFFFDEA6);
  static const Color darkSecondary = Color(0xFFE2C28C);
  static const Color darkOnSecondary = Color(0xFF402D05);
  static const Color darkSecondaryContainer = Color(0xFF5A431A);
  static const Color darkOnSecondaryContainer = Color(0xFFFFDFA0);
  static const Color darkTertiary = Color(0xFFB9D066);
  static const Color darkOnTertiary = Color(0xFF2A3400);
  static const Color darkTertiaryContainer = Color(0xFF3D4C00);
  static const Color darkOnTertiaryContainer = Color(0xFFD5ED7F);
  static const Color darkSurface = Color(0xFF17130B);
  static const Color darkOnSurface = Color(0xFFEAE1D7);
  static const Color darkSurfaceContainerLowest = Color(0xFF120E07);
  static const Color darkSurfaceContainerLow = Color(0xFF201B13);
  static const Color darkSurfaceContainer = Color(0xFF241F17);
  static const Color darkSurfaceContainerHigh = Color(0xFF2F2921);
  static const Color darkSurfaceContainerHighest = Color(0xFF3B342C);
  static const Color darkOutline = Color(0xFF9C8F7F);
  static const Color darkOutlineVariant = Color(0xFF4F4539);
  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  /// Palette of note customization themes including pastel M3 tonal container tints
  /// and full-bleed photographic background themes from assets/background_themes.
  /// Uses index 0 as default (uncolored/container-surface).
  static const List<NoteColorOption> noteColorPresets = [
    // 1. Classic Pastel Tonal Colors
    NoteColorOption(id: 0, lightColor: Colors.transparent, darkColor: Colors.transparent, name: 'Default'),
    NoteColorOption(id: 1, lightColor: Color(0xFFFFF0D4), darkColor: Color(0xFF3D2E14), name: 'Amber'),
    NoteColorOption(id: 2, lightColor: Color(0xFFEAF5D5), darkColor: Color(0xFF273815), name: 'Sage'),
    NoteColorOption(id: 3, lightColor: Color(0xFFD7F5F0), darkColor: Color(0xFF133633), name: 'Teal'),
    NoteColorOption(id: 4, lightColor: Color(0xFFDCEBFE), darkColor: Color(0xFF162A45), name: 'Sky'),
    NoteColorOption(id: 5, lightColor: Color(0xFFEDE4FF), darkColor: Color(0xFF2C1B4A), name: 'Lavender'),
    NoteColorOption(id: 6, lightColor: Color(0xFFFFE3EC), darkColor: Color(0xFF451928), name: 'Rose'),
    NoteColorOption(id: 7, lightColor: Color(0xFFFEEAD8), darkColor: Color(0xFF422312), name: 'Coral'),

    // 2. High Quality Background Image Themes (from assets/background_themes)
    NoteColorOption(
      id: 8,
      name: 'Akash Udayan',
      imageAsset: 'assets/background_themes/akash-udayan-_lbn6Ixu8_8-unsplash.jpg',
      lightColor: Color(0xFF1A382A),
      darkColor: Color(0xFF0F221A),
      scrimColor: Colors.black,
      scrimOpacity: 0.35,
      textColor: Colors.white,
      secondaryTextColor: Color(0xFFD8E5DD),
      overrideBrightness: Brightness.dark,
    ),
    NoteColorOption(
      id: 9,
      name: 'Alessio Soggetti',
      imageAsset: 'assets/background_themes/alessio-soggetti-cfKC0UOZHJo-unsplash.jpg',
      lightColor: Color(0xFFD9E8F5),
      darkColor: Color(0xFF1B2F44),
      scrimColor: Colors.white,
      scrimOpacity: 0.22,
      textColor: Color(0xFF0F1E36),
      secondaryTextColor: Color(0xFF334A6A),
      overrideBrightness: Brightness.light,
    ),
    NoteColorOption(
      id: 10,
      name: 'Anchor Lee',
      imageAsset: 'assets/background_themes/anchor-lee-kO1G3neRA2o-unsplash.jpg',
      lightColor: Color(0xFFF4F6F8),
      darkColor: Color(0xFF22252A),
      scrimColor: Colors.white,
      scrimOpacity: 0.20,
      textColor: Color(0xFF1B1D22),
      secondaryTextColor: Color(0xFF565B66),
      overrideBrightness: Brightness.light,
    ),
    NoteColorOption(
      id: 11,
      name: 'Andrej Lisakov',
      imageAsset: 'assets/background_themes/andrej-lisakov-g3z-CgUiPtg-unsplash.jpg',
      lightColor: Color(0xFF2C2E33),
      darkColor: Color(0xFF16171A),
      scrimColor: Colors.black,
      scrimOpacity: 0.35,
      textColor: Colors.white,
      secondaryTextColor: Color(0xFFCCCCCC),
      overrideBrightness: Brightness.dark,
    ),
    NoteColorOption(
      id: 12,
      name: 'Annie Spratt (Dark)',
      imageAsset: 'assets/background_themes/annie-spratt-6a3nqQ1YwBw-unsplash.jpg',
      lightColor: Color(0xFF2E3236),
      darkColor: Color(0xFF181B1E),
      scrimColor: Colors.black,
      scrimOpacity: 0.30,
      textColor: Colors.white,
      secondaryTextColor: Color(0xFFCCCCCC),
      overrideBrightness: Brightness.dark,
    ),
    NoteColorOption(
      id: 13,
      name: 'Annie Spratt (Pastel)',
      imageAsset: 'assets/background_themes/annie-spratt-zA7I5BtFbvw-unsplash.jpg',
      lightColor: Color(0xFFFFF0EA),
      darkColor: Color(0xFF3D2A2E),
      scrimColor: Colors.white,
      scrimOpacity: 0.25,
      textColor: Color(0xFF2E2024),
      secondaryTextColor: Color(0xFF664D55),
      overrideBrightness: Brightness.light,
    ),
    NoteColorOption(
      id: 14,
      name: 'Edgar',
      imageAsset: 'assets/background_themes/edgar-nKC772R_qog-unsplash.jpg',
      lightColor: Color(0xFF3E332A),
      darkColor: Color(0xFF231C16),
      scrimColor: Colors.black,
      scrimOpacity: 0.38,
      textColor: Colors.white,
      secondaryTextColor: Color(0xFFEDEDED),
      overrideBrightness: Brightness.dark,
    ),
    NoteColorOption(
      id: 15,
      name: 'Jean-Philippe Delberghe',
      imageAsset: 'assets/background_themes/jean-philippe-delberghe-75xPHEQBmvA-unsplash.jpg',
      lightColor: Color(0xFFF3F5F8),
      darkColor: Color(0xFF23272E),
      scrimColor: Colors.white,
      scrimOpacity: 0.20,
      textColor: Color(0xFF1C2028),
      secondaryTextColor: Color(0xFF4F5563),
      overrideBrightness: Brightness.light,
    ),
    NoteColorOption(
      id: 16,
      name: 'Logan Voss',
      imageAsset: 'assets/background_themes/logan-voss-O5-uc66bMzA-unsplash.jpg',
      lightColor: Color(0xFFE2F1FD),
      darkColor: Color(0xFF152A3F),
      scrimColor: Colors.white,
      scrimOpacity: 0.28,
      textColor: Color(0xFF0C2440),
      secondaryTextColor: Color(0xFF28486D),
      overrideBrightness: Brightness.light,
    ),
    NoteColorOption(
      id: 17,
      name: 'Martin Martz',
      imageAsset: 'assets/background_themes/martin-martz-zjT3F_M2G0Q-unsplash.jpg',
      lightColor: Color(0xFF1E2442),
      darkColor: Color(0xFF101428),
      scrimColor: Colors.black,
      scrimOpacity: 0.30,
      textColor: Colors.white,
      secondaryTextColor: Color(0xFFD0D5EE),
      overrideBrightness: Brightness.dark,
    ),
  ];

  /// Solid pastel color presets (0..7) used for folder coloring
  static List<NoteColorOption> get folderColorPresets =>
      noteColorPresets.where((p) => !p.isImageTheme).toList();
}

class NoteColorOption {
  final int id;
  final Color lightColor;
  final Color darkColor;
  final String name;
  final String? imageAsset;
  final Color? textColor;
  final Color? secondaryTextColor;
  final double scrimOpacity;
  final Color scrimColor;
  final Brightness? overrideBrightness;

  const NoteColorOption({
    required this.id,
    required this.lightColor,
    required this.darkColor,
    required this.name,
    this.imageAsset,
    this.textColor,
    this.secondaryTextColor,
    this.scrimOpacity = 0.0,
    this.scrimColor = Colors.black,
    this.overrideBrightness,
  });

  bool get isImageTheme => imageAsset != null;

  Color resolve(Brightness brightness) {
    if (isImageTheme) {
      return scrimColor.withValues(alpha: scrimOpacity);
    }
    return brightness == Brightness.dark ? darkColor : lightColor;
  }

  Color resolveTextColor(ThemeData theme) {
    if (textColor != null) return textColor!;
    return theme.colorScheme.onSurface;
  }

  Color resolveSecondaryTextColor(ThemeData theme) {
    if (secondaryTextColor != null) return secondaryTextColor!;
    return theme.colorScheme.outline;
  }
}
