import 'package:flutter/widgets.dart';

/// Material 3 shape tokens and corner radii.
abstract final class AppRadius {
  /// Extra small: 4 dp
  static const double extraSmall = 4.0;

  /// Small: 8 dp (chips, small buttons)
  static const double small = 8.0;

  /// Medium: 12 dp (cards, text fields)
  static const double medium = 12.0;

  /// Large: 16 dp (standard cards)
  static const double large = 16.0;

  /// Card: 20 dp (recommended note card corner radius)
  static const double card = 20.0;

  /// Extra large: 28 dp (dialogs, bottom sheet top corners)
  static const double extraLarge = 28.0;

  /// Full: pill or circular shape
  static const double full = 999.0;

  // Predefined BorderRadius constants
  static const BorderRadius radiusXs = BorderRadius.all(Radius.circular(extraSmall));
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(small));
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(medium));
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(large));
  static const BorderRadius radiusCard = BorderRadius.all(Radius.circular(card));
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(extraLarge));
  static const BorderRadius radiusDialog = BorderRadius.all(Radius.circular(extraLarge));
  static const BorderRadius radiusFull = BorderRadius.all(Radius.circular(full));

  // Specialized BorderRadius
  static const BorderRadius radiusBottomSheet = BorderRadius.vertical(
    top: Radius.circular(extraLarge),
  );
}
