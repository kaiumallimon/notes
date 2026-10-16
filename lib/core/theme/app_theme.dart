import 'package:animations/animations.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';
import '../constants/app_elevations.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// Central Material 3 Theme generator supporting Dynamic Wallpaper colors
/// and custom Golden fallback palettes.
abstract final class AppTheme {
  /// Builds the light ColorScheme, preferring dynamic wallpaper colors if available.
  static ColorScheme buildLightColorScheme(
    ColorScheme? dynamicLight, {
    bool enableDynamic = true,
    Color? primaryColor,
  }) {
    if (enableDynamic && dynamicLight != null) {
      return dynamicLight.harmonized();
    }
    if (primaryColor != null) {
      return ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
      );
    }
    return const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.lightPrimary,
      onPrimary: AppColors.lightOnPrimary,
      primaryContainer: AppColors.lightPrimaryContainer,
      onPrimaryContainer: AppColors.lightOnPrimaryContainer,
      secondary: AppColors.lightSecondary,
      onSecondary: AppColors.lightOnSecondary,
      secondaryContainer: AppColors.lightSecondaryContainer,
      onSecondaryContainer: AppColors.lightOnSecondaryContainer,
      tertiary: AppColors.lightTertiary,
      onTertiary: AppColors.lightOnTertiary,
      tertiaryContainer: AppColors.lightTertiaryContainer,
      onTertiaryContainer: AppColors.lightOnTertiaryContainer,
      error: AppColors.lightError,
      onError: AppColors.lightOnError,
      errorContainer: AppColors.lightErrorContainer,
      onErrorContainer: AppColors.lightOnErrorContainer,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightOnSurface,
      surfaceContainerLowest: AppColors.lightSurfaceContainerLowest,
      surfaceContainerLow: AppColors.lightSurfaceContainerLow,
      surfaceContainer: AppColors.lightSurfaceContainer,
      surfaceContainerHigh: AppColors.lightSurfaceContainerHigh,
      surfaceContainerHighest: AppColors.lightSurfaceContainerHighest,
      outline: AppColors.lightOutline,
      outlineVariant: AppColors.lightOutlineVariant,
    );
  }

  /// Builds the dark ColorScheme, preferring dynamic wallpaper colors if available.
  static ColorScheme buildDarkColorScheme(
    ColorScheme? dynamicDark, {
    bool enableDynamic = true,
    Color? primaryColor,
  }) {
    if (enableDynamic && dynamicDark != null) {
      return dynamicDark.harmonized();
    }
    if (primaryColor != null) {
      return ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
      );
    }
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      primaryContainer: AppColors.darkPrimaryContainer,
      onPrimaryContainer: AppColors.darkOnPrimaryContainer,
      secondary: AppColors.darkSecondary,
      onSecondary: AppColors.darkOnSecondary,
      secondaryContainer: AppColors.darkSecondaryContainer,
      onSecondaryContainer: AppColors.darkOnSecondaryContainer,
      tertiary: AppColors.darkTertiary,
      onTertiary: AppColors.darkOnTertiary,
      tertiaryContainer: AppColors.darkTertiaryContainer,
      onTertiaryContainer: AppColors.darkOnTertiaryContainer,
      error: AppColors.darkError,
      onError: AppColors.darkOnError,
      errorContainer: AppColors.darkErrorContainer,
      onErrorContainer: AppColors.darkOnErrorContainer,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkOnSurface,
      surfaceContainerLowest: AppColors.darkSurfaceContainerLowest,
      surfaceContainerLow: AppColors.darkSurfaceContainerLow,
      surfaceContainer: AppColors.darkSurfaceContainer,
      surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
      surfaceContainerHighest: AppColors.darkSurfaceContainerHighest,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkOutlineVariant,
    );
  }

  /// Light ThemeData
  static ThemeData light({
    ColorScheme? dynamicScheme,
    bool enableDynamic = true,
    Color? primaryColor,
  }) {
    final scheme = buildLightColorScheme(
      dynamicScheme,
      enableDynamic: enableDynamic,
      primaryColor: primaryColor,
    );
    return _buildTheme(scheme);
  }

  /// Dark ThemeData
  static ThemeData dark({
    ColorScheme? dynamicScheme,
    bool enableDynamic = true,
    Color? primaryColor,
  }) {
    final scheme = buildDarkColorScheme(
      dynamicScheme,
      enableDynamic: enableDynamic,
      primaryColor: primaryColor,
    );
    return _buildTheme(scheme);
  }

  static ThemeData _buildTheme(ColorScheme scheme) {
    final textTheme = AppTypography.createTextTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,

      // Page Transitions with smooth M3 animations
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.horizontal,
          ),
          TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.horizontal,
          ),
          TargetPlatform.windows: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.linux: FadeThroughPageTransitionsBuilder(),
        },
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: AppElevations.level0,
        scrolledUnderElevation: AppElevations.level1,
        centerTitle: false,
        toolbarHeight: AppDimensions.appBarHeight,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        elevation: AppElevations.level0,
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusCard),
      ),

      // Floating Action Button (Fully Circular)
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: AppElevations.level3,
        hoverElevation: AppElevations.level4,
        highlightElevation: AppElevations.level4,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        shape: const CircleBorder(),
      ),

      // Navigation Bar
      navigationBarTheme: NavigationBarThemeData(
        height: AppDimensions.navigationBarHeight,
        elevation: AppElevations.level2,
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            );
          }
          return textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant);
        }),
      ),

      // Navigation Rail (for Tablets and Desktops)
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        elevation: AppElevations.level1,
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),

      // Dialog Theme
      dialogTheme: DialogThemeData(
        elevation: AppElevations.level3,
        backgroundColor: scheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusXl),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),

      // Bottom Sheet Theme
      bottomSheetTheme: BottomSheetThemeData(
        elevation: AppElevations.level1,
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusBottomSheet),
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        dragHandleSize: const Size(
          AppDimensions.bottomSheetGrabberWidth,
          AppDimensions.bottomSheetGrabberHeight,
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: scheme.primary, width: AppDimensions.strokeMedium),
        ),
        contentPadding: AppSpacing.paddingCard,
        hintStyle: textTheme.bodyLarge?.copyWith(color: scheme.outline),
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        elevation: AppElevations.level0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusFull),
        side: BorderSide(color: scheme.outlineVariant, width: AppDimensions.strokeThin),
        labelStyle: textTheme.labelMedium,
      ),

      // Search Bar Theme
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(AppElevations.level3),
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadius.radiusFull),
        ),
        hintStyle: WidgetStatePropertyAll(textTheme.bodyMedium?.copyWith(color: scheme.outline)),
      ),

      // SnackBar Theme
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.surfaceContainerHigh,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: scheme.primary,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusFull),
        elevation: AppElevations.level3,
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: AppDimensions.strokeThin,
        space: AppSpacing.space4,
      ),

      // Popup Menu Theme
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
        elevation: AppElevations.level2,
        menuPadding: EdgeInsets.zero,
      ),
    );
  }
}
