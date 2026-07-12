import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import 'motion_scope.dart';

/// Settle — a state has quietly become true. Cross-fades the child whenever
/// [value] changes: [AppMotion.quick], fade only, no movement, no bounce.
/// Used for the
/// save label (സൂക്ഷിക്കൂ → സൂക്ഷിച്ചു), shelf text, and counts.
class Settle<T> extends StatelessWidget {
  final T value;
  final Widget child;
  final AlignmentGeometry alignment;

  const Settle({
    super.key,
    required this.value,
    required this.child,
    this.alignment = Alignment.centerLeft,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: context.motion(AppMotion.quick),
      switchInCurve: AppMotion.linear,
      switchOutCurve: AppMotion.linear,
      layoutBuilder: (current, previous) =>
          Stack(alignment: alignment, children: [...previous, ?current]),
      child: KeyedSubtree(key: ValueKey<T>(value), child: child),
    );
  }
}
