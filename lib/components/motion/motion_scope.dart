import 'package:flutter/widgets.dart';

/// Global reduce-motion contract. Every animated duration in the app must
/// pass through [motion] so the OS accessibility setting collapses all
/// choreography to clean jump-cuts.
extension AppMotionContext on BuildContext {
  /// True when the OS asks for reduced motion.
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);

  /// Collapses a motion token to zero under reduce-motion.
  Duration motion(Duration duration) =>
      reduceMotion ? Duration.zero : duration;
}
