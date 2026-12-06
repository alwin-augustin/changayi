import 'package:flutter/material.dart';
import '../../theme/layout_tokens.dart';
import '../../theme/tokens.dart';
import 'motion_scope.dart';

/// Lift — a sheet of paper rises 8dp onto the desk while fading in, and
/// settles back down when dismissed. No slide from the screen edge, no
/// drag; the barrier tap or a close action puts the page down.
Future<T?> showPaperSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final scrim = Theme.of(context).app.scrim;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: scrim,
    transitionDuration: context.motion(AppMotion.page),
    pageBuilder: (dialogContext, _, _) {
      final isTablet = AppLayout.isRailShell(dialogContext);
      return SafeArea(
        child: Align(
          alignment: isTablet ? Alignment.center : Alignment.bottomCenter,
          child: Material(
            type: MaterialType.transparency,
            child: builder(dialogContext),
          ),
        ),
      );
    },
    transitionBuilder: (dialogContext, animation, _, child) {
      final eased = animation.drive(CurveTween(curve: AppMotion.standard));
      return FadeTransition(
        opacity: eased,
        child: AnimatedBuilder(
          animation: eased,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, AppMotion.liftShift * (1 - eased.value)),
            child: child,
          ),
          child: child,
        ),
      );
    },
  );
}
