import 'package:flutter/material.dart';

/// Scrolling in Changayi feels like moving through pages, not pulling on
/// elastic: hard clamp on Android, and no overscroll glow or stretch
/// anywhere (stretch is a scale effect, doubly out of vocabulary).
class PaperScrollBehavior extends MaterialScrollBehavior {
  const PaperScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    switch (getPlatform(context)) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        // Keep the platform-native feel on Apple devices.
        return const BouncingScrollPhysics();
      default:
        return const ClampingScrollPhysics();
    }
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
