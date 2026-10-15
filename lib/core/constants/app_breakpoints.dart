import 'package:flutter/widgets.dart';

/// Responsive layout breakpoints following Material 3 window size classes.
abstract final class AppBreakpoints {
  /// Compact breakpoint boundary (phones)
  static const double compact = 600.0;

  /// Medium breakpoint boundary (tablets, foldables)
  static const double medium = 840.0;

  /// Expanded breakpoint boundary (desktops, large displays)
  static const double expanded = 1200.0;

  /// Returns true if screen width is compact (< 600 dp)
  static bool isCompact(BuildContext context) {
    return MediaQuery.sizeOf(context).width < compact;
  }

  /// Returns true if screen width is medium (600 dp to 840 dp)
  static bool isMedium(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= compact && width < medium;
  }

  /// Returns true if screen width is expanded (>= 840 dp)
  static bool isExpanded(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= medium;
  }

  /// Calculate optimal grid column count for notes grid
  static int getNoteGridColumns(BuildContext context, {required bool isGridView}) {
    if (!isGridView) return 1;
    final width = MediaQuery.sizeOf(context).width;
    if (width < compact) {
      return 2;
    } else if (width < medium) {
      return 3;
    } else if (width < expanded) {
      return 4;
    } else {
      return 5;
    }
  }
}
