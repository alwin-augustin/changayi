import 'package:flutter/material.dart';

/// Exposes the shared anchors the signature save-a-stone drift needs:
/// where the കല്ലുകൾ tab icon lives, and a pulse that briefly inks it
/// when a stone lands. Hosted by the main screen, read by Today.
class MotionCoordinatorScope extends InheritedWidget {
  /// Attached to the stones tab icon in the tab bar.
  final GlobalKey stonesTabIconKey;

  /// Fires true when a stone lands in the cairn; the tab bar listens and
  /// briefly darkens the icon.
  final ValueNotifier<bool> stonesPulse;

  const MotionCoordinatorScope({
    super.key,
    required this.stonesTabIconKey,
    required this.stonesPulse,
    required super.child,
  });

  static MotionCoordinatorScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MotionCoordinatorScope>();

  @override
  bool updateShouldNotify(MotionCoordinatorScope oldWidget) =>
      stonesTabIconKey != oldWidget.stonesTabIconKey ||
      stonesPulse != oldWidget.stonesPulse;
}
