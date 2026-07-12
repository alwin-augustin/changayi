import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

/// Turn — sliding one sheet of paper over another. The incoming page fades
/// in while drifting from [AppMotion.turnShift] (10dp) right of rest; the
/// outgoing page fades out drifting the same distance left. So subtle the
/// user almost shouldn't notice: a notebook page turning, not a carousel.
///
/// Drop-in `transitionBuilder` for [PageTransitionSwitcher]. Direction
/// reverses via the switcher's `reverse` flag, so moving back through the
/// tabs turns the page the other way.
Widget paperPageTurn(
  Widget child,
  Animation<double> primaryAnimation,
  Animation<double> secondaryAnimation,
) {
  final incoming =
      CurvedAnimation(parent: primaryAnimation, curve: AppMotion.standard);
  final outgoing =
      CurvedAnimation(parent: secondaryAnimation, curve: AppMotion.standard);

  return AnimatedBuilder(
    animation: Listenable.merge([incoming, outgoing]),
    builder: (context, child) {
      // Arriving: slides in from the right as it fades in.
      // Leaving (secondary 0 → 1): slides out to the left as it fades out.
      final dx = AppMotion.turnShift *
          ((1 - incoming.value) - outgoing.value);
      return Opacity(
        opacity: (incoming.value * (1 - outgoing.value)).clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(dx, 0), child: child),
      );
    },
    child: child,
  );
}
