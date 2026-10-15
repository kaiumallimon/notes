import 'package:flutter/material.dart';

/// Material 3 physics and smooth scroll behaviors.
class SmoothMaterialScrollPhysics extends BouncingScrollPhysics {
  const SmoothMaterialScrollPhysics({super.parent});

  @override
  SmoothMaterialScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SmoothMaterialScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => const SpringDescription(
        mass: 70,
        stiffness: 100,
        damping: 1.0,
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
