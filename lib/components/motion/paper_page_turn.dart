import 'package:flutter/material.dart';
import '../../theme/tokens.dart';

/// Turn — sliding one sheet of paper over another. The incoming page fades
/// in while drifting [AppMotion.turnShift] (10dp) from rest; the outgoing page
/// fades out drifting the opposite way. So subtle the user almost shouldn't
/// notice: a notebook page turning, not a carousel.
///
/// Drop-in `transitionBuilder` for [PageTransitionSwitcher]. Direction
/// reverses via the switcher's `reverse` flag, so moving back through the
/// tabs turns the page the other way. Set [vertical] to `true` when paired
/// with a vertical navigation rail.
Widget paperPageTurn(
  Widget child,
  Animation<double> primaryAnimation,
  Animation<double> secondaryAnimation, {
  bool vertical = false,
}) {
  final incoming = primaryAnimation.drive(CurveTween(curve: AppMotion.standard));
  final outgoing =
      secondaryAnimation.drive(CurveTween(curve: AppMotion.standard));

  return AnimatedBuilder(
    animation: Listenable.merge([incoming, outgoing]),
    builder: (context, child) {
      // Arriving: slides in as it fades in.
      // Leaving (secondary 0 → 1): slides out as it fades out.
      final delta = AppMotion.turnShift *
          ((1 - incoming.value) - outgoing.value);
      final offset = vertical ? Offset(0, delta) : Offset(delta, 0);
      return Opacity(
        opacity: (incoming.value * (1 - outgoing.value)).clamp(0.0, 1.0),
        child: Transform.translate(offset: offset, child: child),
      );
    },
    child: child,
  );
}
