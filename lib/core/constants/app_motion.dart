import 'package:flutter/animation.dart';

/// Material 3 motion durations and easing curves.
abstract final class AppMotion {
  // Durations
  /// Small interaction feedback (100–150 ms)
  static const Duration smallFeedback = Duration(milliseconds: 120);

  /// Short state transition (150–200 ms)
  static const Duration shortTransition = Duration(milliseconds: 200);

  /// Standard transition (250–300 ms)
  static const Duration standardTransition = Duration(milliseconds: 300);

  /// Larger transition (300–400 ms)
  static const Duration largerTransition = Duration(milliseconds: 400);

  /// Debounce duration for searching and auto-saving
  static const Duration searchDebounce = Duration(milliseconds: 300);
  static const Duration autoSaveDebounce = Duration(milliseconds: 600);

  // Easing Curves (M3 motion specifications)
  /// Standard emphasized curve for page transitions and large container morphs
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;

  /// Emphasized decelerate curve for incoming elements
  static const Curve emphasizedDecelerate = Curves.easeOutCubic;

  /// Emphasized accelerate curve for outgoing elements
  static const Curve emphasizedAccelerate = Curves.easeInCubic;

  /// Standard easing for simple property animations
  static const Curve standard = Curves.easeInOutCubic;

  /// Fast out slow in easing curve
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;
}
