import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Material 3 Typography Scale configured with Google Fonts Inter.
/// Implements the exact type scale from M3 guidelines.
abstract final class AppTypography {
  // Font Sizes
  static const double displayLargeSize = 57.0;
  static const double displayMediumSize = 45.0;
  static const double displaySmallSize = 36.0;
  static const double headlineLargeSize = 32.0;
  static const double headlineMediumSize = 28.0;
  static const double headlineSmallSize = 24.0;
  static const double titleLargeSize = 22.0;
  static const double titleMediumSize = 16.0;
  static const double titleSmallSize = 14.0;
  static const double bodyLargeSize = 16.0;
  static const double bodyMediumSize = 14.0;
  static const double bodySmallSize = 12.0;
  static const double labelLargeSize = 14.0;
  static const double labelMediumSize = 12.0;
  static const double labelSmallSize = 11.0;

  // Line Heights (multiplier: height = lineHeight / fontSize)
  static const double displayLargeHeight = 64.0 / 57.0;
  static const double displayMediumHeight = 52.0 / 45.0;
  static const double displaySmallHeight = 44.0 / 36.0;
  static const double headlineLargeHeight = 40.0 / 32.0;
  static const double headlineMediumHeight = 36.0 / 28.0;
  static const double headlineSmallHeight = 32.0 / 24.0;
  static const double titleLargeHeight = 28.0 / 22.0;
  static const double titleMediumHeight = 24.0 / 16.0;
  static const double titleSmallHeight = 20.0 / 14.0;
  static const double bodyLargeHeight = 24.0 / 16.0; // 1.5 line height for comfortable reading
  static const double bodyMediumHeight = 20.0 / 14.0;
  static const double bodySmallHeight = 16.0 / 12.0;
  static const double labelLargeHeight = 20.0 / 14.0;
  static const double labelMediumHeight = 16.0 / 12.0;
  static const double labelSmallHeight = 16.0 / 11.0;

  /// When true (e.g. in test suites without network access), uses the system fallback font.
  static bool useSystemFont = false;

  /// Creates a complete Material 3 TextTheme configured with Inter.
  static TextTheme createTextTheme(ColorScheme colorScheme) {
    final baseTextTheme = Typography.material2021(platform: TargetPlatform.android).black;

    final styledTheme = baseTextTheme.copyWith(
      displayLarge: TextStyle(
        fontSize: displayLargeSize,
        fontWeight: FontWeight.w400,
        height: displayLargeHeight,
        color: colorScheme.onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: displayMediumSize,
        fontWeight: FontWeight.w400,
        height: displayMediumHeight,
        color: colorScheme.onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: displaySmallSize,
          fontWeight: FontWeight.w400,
          height: displaySmallHeight,
          color: colorScheme.onSurface,
        ),
        headlineLarge: TextStyle(
          fontSize: headlineLargeSize,
          fontWeight: FontWeight.w400,
          height: headlineLargeHeight,
          color: colorScheme.onSurface,
        ),
        headlineMedium: TextStyle(
          fontSize: headlineMediumSize,
          fontWeight: FontWeight.w400,
          height: headlineMediumHeight,
          color: colorScheme.onSurface,
        ),
        headlineSmall: TextStyle(
          fontSize: headlineSmallSize,
          fontWeight: FontWeight.w400,
          height: headlineSmallHeight,
          color: colorScheme.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: titleLargeSize,
          fontWeight: FontWeight.w400,
          height: titleLargeHeight,
          color: colorScheme.onSurface,
        ),
        titleMedium: TextStyle(
          fontSize: titleMediumSize,
          fontWeight: FontWeight.w500,
          height: titleMediumHeight,
          color: colorScheme.onSurface,
        ),
        titleSmall: TextStyle(
          fontSize: titleSmallSize,
          fontWeight: FontWeight.w500,
          height: titleSmallHeight,
          color: colorScheme.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: bodyLargeSize,
          fontWeight: FontWeight.w400,
          height: bodyLargeHeight,
          color: colorScheme.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: bodyMediumSize,
          fontWeight: FontWeight.w400,
          height: bodyMediumHeight,
          color: colorScheme.onSurfaceVariant,
        ),
        bodySmall: TextStyle(
          fontSize: bodySmallSize,
          fontWeight: FontWeight.w400,
          height: bodySmallHeight,
          color: colorScheme.onSurfaceVariant,
        ),
        labelLarge: TextStyle(
          fontSize: labelLargeSize,
          fontWeight: FontWeight.w500,
          height: labelLargeHeight,
          color: colorScheme.onSurface,
        ),
        labelMedium: TextStyle(
          fontSize: labelMediumSize,
          fontWeight: FontWeight.w500,
          height: labelMediumHeight,
          color: colorScheme.onSurface,
        ),
        labelSmall: TextStyle(
          fontSize: labelSmallSize,
          fontWeight: FontWeight.w500,
          height: labelSmallHeight,
          color: colorScheme.onSurfaceVariant,
        ),
      );

    if (useSystemFont) {
      return styledTheme.copyWith(
        displayLarge: styledTheme.displayLarge?.copyWith(fontFamily: 'serif'),
        displayMedium: styledTheme.displayMedium?.copyWith(fontFamily: 'serif'),
        displaySmall: styledTheme.displaySmall?.copyWith(fontFamily: 'serif'),
        headlineLarge: styledTheme.headlineLarge?.copyWith(fontFamily: 'serif'),
        headlineMedium: styledTheme.headlineMedium?.copyWith(fontFamily: 'serif'),
        headlineSmall: styledTheme.headlineSmall?.copyWith(fontFamily: 'serif'),
        titleLarge: styledTheme.titleLarge?.copyWith(fontFamily: 'serif'),
        titleMedium: styledTheme.titleMedium?.copyWith(fontFamily: 'serif'),
        titleSmall: styledTheme.titleSmall?.copyWith(fontFamily: 'serif'),
      );
    }

    final interTheme = GoogleFonts.interTextTheme(styledTheme);

    return interTheme.copyWith(
      displayLarge: GoogleFonts.playfairDisplay(textStyle: interTheme.displayLarge),
      displayMedium: GoogleFonts.playfairDisplay(textStyle: interTheme.displayMedium),
      displaySmall: GoogleFonts.playfairDisplay(textStyle: interTheme.displaySmall),
      headlineLarge: GoogleFonts.playfairDisplay(textStyle: interTheme.headlineLarge),
      headlineMedium: GoogleFonts.playfairDisplay(textStyle: interTheme.headlineMedium),
      headlineSmall: GoogleFonts.playfairDisplay(textStyle: interTheme.headlineSmall),
      titleLarge: GoogleFonts.playfairDisplay(textStyle: interTheme.titleLarge),
      titleMedium: GoogleFonts.playfairDisplay(textStyle: interTheme.titleMedium),
      titleSmall: GoogleFonts.playfairDisplay(textStyle: interTheme.titleSmall),
    );
  }
}
