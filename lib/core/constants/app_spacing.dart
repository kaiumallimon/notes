import 'package:flutter/widgets.dart';

/// Material 3 consistent spacing tokens based on 4dp / 8dp rhythm.
/// Adheres strictly to the M3 spacing and layout scale.
abstract final class AppSpacing {
  /// 4 dp: Small icon-to-text gap
  static const double space1 = 4.0;

  /// 8 dp: Compact internal spacing
  static const double space2 = 8.0;

  /// 12 dp: Card content spacing, small gap
  static const double space3 = 12.0;

  /// 16 dp: Standard screen padding, card padding
  static const double space4 = 16.0;

  /// 20 dp: Section and card spacing
  static const double space5 = 20.0;

  /// 24 dp: Large content gaps, screen horizontal padding for tablets
  static const double space6 = 24.0;

  /// 32 dp: Section separation
  static const double space8 = 32.0;

  /// 40 dp: Large layout gaps
  static const double space10 = 40.0;

  /// 48 dp: Major separation / toolbar gaps
  static const double space12 = 48.0;

  // Predefined Edge Insets using tokens
  static const EdgeInsets zero = EdgeInsets.zero;
  static const EdgeInsets paddingScreen = EdgeInsets.all(space4);
  static const EdgeInsets paddingScreenHorizontal = EdgeInsets.symmetric(horizontal: space4);
  static const EdgeInsets paddingScreenHorizontalLarge = EdgeInsets.symmetric(horizontal: space6);
  static const EdgeInsets paddingCard = EdgeInsets.all(space4);
  static const EdgeInsets paddingCardCompact = EdgeInsets.all(space3);
  static const EdgeInsets paddingCardLarge = EdgeInsets.all(space6);
  static const EdgeInsets paddingDialog = EdgeInsets.all(space6);
  static const EdgeInsets paddingBottomSheet = EdgeInsets.all(space6);
  static const EdgeInsets paddingEditor = EdgeInsets.symmetric(horizontal: space5, vertical: space4);
  static const EdgeInsets paddingChips = EdgeInsets.symmetric(horizontal: space3, vertical: space1);
  static const EdgeInsets paddingSearchBar = EdgeInsets.symmetric(horizontal: space4, vertical: space2);
  static const EdgeInsets paddingListTile = EdgeInsets.symmetric(horizontal: space4, vertical: space2);

  // Spacing Widgets (SizedBox)
  static const SizedBox gapW4 = SizedBox(width: space1);
  static const SizedBox gapW8 = SizedBox(width: space2);
  static const SizedBox gapW12 = SizedBox(width: space3);
  static const SizedBox gapW16 = SizedBox(width: space4);
  static const SizedBox gapW20 = SizedBox(width: space5);
  static const SizedBox gapW24 = SizedBox(width: space6);
  static const SizedBox gapW32 = SizedBox(width: space8);

  static const SizedBox gapH4 = SizedBox(height: space1);
  static const SizedBox gapH8 = SizedBox(height: space2);
  static const SizedBox gapH12 = SizedBox(height: space3);
  static const SizedBox gapH16 = SizedBox(height: space4);
  static const SizedBox gapH20 = SizedBox(height: space5);
  static const SizedBox gapH24 = SizedBox(height: space6);
  static const SizedBox gapH32 = SizedBox(height: space8);
  static const SizedBox gapH40 = SizedBox(height: space10);
  static const SizedBox gapH48 = SizedBox(height: space12);
}
