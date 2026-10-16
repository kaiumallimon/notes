import 'package:flutter/services.dart';

/// Centralized Material 3 haptic feedback utility.
abstract final class AppHaptics {
  /// Subtle click for selection (e.g. tabs, filter chips, segments, color picker)
  static void selectionClick() {
    HapticFeedback.selectionClick();
  }

  /// Light impact for button presses, card taps, task toggles
  static void lightImpact() {
    HapticFeedback.lightImpact();
  }

  /// Medium impact for destructive actions (e.g. deletes, archives)
  static void mediumImpact() {
    HapticFeedback.mediumImpact();
  }
}
