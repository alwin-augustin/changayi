import 'package:flutter/material.dart';

import '../../components/core/app_hand_icon.dart';
import '../../components/core/app_icon_button.dart';
import 'time_index_mode.dart';

/// The quiet hand-drawn trail icon beside `+`. While the index is open the
/// same slot shows an `x`; tapping either way never feels like dismissing a
/// modal — only folding a page back down.
class TimeTrailButton extends StatelessWidget {
  final bool isOpen;
  final TimeIndexMode mode;

  /// Semantic label for the closed (trail) state.
  final String openLabel;

  /// Semantic label for the open (x) state.
  final String closeLabel;
  final VoidCallback? onPressed;
  final bool large;

  const TimeTrailButton({
    super.key,
    required this.isOpen,
    required this.mode,
    required this.openLabel,
    required this.closeLabel,
    this.onPressed,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isOpen ? closeLabel : openLabel,
      child: AppIconButton(
        key: ValueKey(isOpen ? 'trail-close' : 'trail-open'),
        handIcon: isOpen ? AppHandIconData.x : AppHandIconData.trail,
        size: large ? AppIconButtonSize.lg : AppIconButtonSize.md,
        variant: AppIconButtonVariant.ghost,
        onPressed: onPressed,
      ),
    );
  }
}
