import 'dart:ui';
import 'package:flutter/material.dart';

/// App-wide scroll behavior applying bouncing scroll physics across all platforms.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.unknown,
  };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }
}

/// Material 3 physics and smooth scroll behaviors.
///
/// Adapts cleanly to platform scroll behaviors (clamping with Material 3 stretch
/// overscroll on Android, critically-damped spring on iOS), and ensures
/// content is always interactive without unbounded oscillations or empty-state voids.
class SmoothMaterialScrollPhysics extends ScrollPhysics {
  const SmoothMaterialScrollPhysics({super.parent});

  @override
  SmoothMaterialScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SmoothMaterialScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => true;

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
        mass: 0.5,
        stiffness: 100.0,
        ratio: 1.1,
      );
}

/// Material 3 spring physics helper for gesture responses and interactive cards.
abstract final class MotionPhysics {
  static const SpringDescription gentleSpring = SpringDescription(
    mass: 1.0,
    stiffness: 180.0,
    damping: 20.0,
  );

  static const SpringDescription responsiveSpring = SpringDescription(
    mass: 0.8,
    stiffness: 240.0,
    damping: 18.0,
  );
}
