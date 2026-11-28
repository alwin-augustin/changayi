import 'dart:async';

import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import '../core/app_hand_icon.dart';
import 'motion_scope.dart';
import 'motion_coordinator.dart';

/// The signature Changayi moment: on saving today's observation, a tiny
/// hand-drawn stone drifts from the bookmark down into the കല്ലുകൾ tab
/// over [AppMotion.drift], the tab icon inks briefly, and a quiet margin
/// note appears.
///
/// No explosion, no confetti, no vibration — the feeling of placing a
/// stone into a collection.
///
/// [from] and [to] are anchor keys (bookmark glyph, stones tab icon).
/// [onLanded] runs when the stone has settled (immediately under
/// reduce-motion or if either anchor is missing). Only one drift exists at
/// a time; re-triggering while one is mid-flight is ignored.
void driftStoneToCairn(
  BuildContext context, {
  required GlobalKey from,
  required VoidCallback onLanded,
}) {
  final scope = MotionCoordinatorScope.maybeOf(context);
  final fromBox = from.currentContext?.findRenderObject() as RenderBox?;
  final toBox =
      scope?.stonesTabIconKey.currentContext?.findRenderObject() as RenderBox?;

  void land() {
    if (scope != null) _pulse(scope.stonesPulse);
    onLanded();
  }

  if (context.reduceMotion ||
      fromBox == null ||
      toBox == null ||
      !fromBox.attached ||
      !toBox.attached) {
    land();
    return;
  }

  if (_StoneDriftOverlay.inFlight) return;

  final start = fromBox.localToGlobal(fromBox.size.center(Offset.zero));
  final end = toBox.localToGlobal(toBox.size.center(Offset.zero));
  final seed = DateTime.now().day;

  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _StoneDriftOverlay(
      start: start,
      end: end,
      seed: seed,
      onDone: () {
        if (entry.mounted) entry.remove();
        land();
      },
    ),
  );
  overlay.insert(entry);
}

/// Only one pulse timer at a time: re-triggering during a pulse restarts the
/// countdown instead of stacking orphaned timers that each flip the notifier.
Timer? _pulseTimer;

void _pulse(ValueNotifier<bool> pulse) {
  _pulseTimer?.cancel();
  _pulseTimer = Timer(AppMotion.slow, () {
    _pulseTimer = null;
    pulse.value = false;
  });
}

/// Cancels any active cairn pulse timer (e.g. when [MainScreen] disposes
/// its `stonesPulse` notifier).
void cancelStoneDriftPulse() {
  _pulseTimer?.cancel();
  _pulseTimer = null;
}

class _StoneDriftOverlay extends StatefulWidget {
  static bool inFlight = false;

  final Offset start;
  final Offset end;
  final int seed;
  final VoidCallback onDone;

  const _StoneDriftOverlay({
    required this.start,
    required this.end,
    required this.seed,
    required this.onDone,
  });

  @override
  State<_StoneDriftOverlay> createState() => _StoneDriftOverlayState();
}

class _StoneDriftOverlayState extends State<_StoneDriftOverlay>
    with SingleTickerProviderStateMixin {
  static const double _stoneSize = 16.0;

  late final AnimationController _controller;
  late final CurvedAnimation _eased;

  @override
  void initState() {
    super.initState();
    _StoneDriftOverlay.inFlight = true;
    _controller = AnimationController(vsync: this, duration: AppMotion.drift);
    // Settles, never bounces — one eased pass from hand to cairn.
    _eased = CurvedAnimation(parent: _controller, curve: AppMotion.standard);
    _controller.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _StoneDriftOverlay.inFlight = false;
    _eased.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Quadratic bezier from start to end, its control point biased toward
  /// the start's column — the stone drifts downward, it isn't thrown.
  Offset _position(double t) {
    final control = Offset(
      widget.start.dx + (widget.end.dx - widget.start.dx) * 0.2,
      widget.start.dy + (widget.end.dy - widget.start.dy) * 0.55,
    );
    final u = 1 - t;
    return widget.start * (u * u) +
        control * (2 * u * t) +
        widget.end * (t * t);
  }

  /// Fades in over the first 12% and out over the last 15%, so the stone
  /// lands *into* the cairn rather than colliding with it. Linear — a fade
  /// that must not "arrive".
  double _opacity(double t) {
    if (t < 0.12) return t / 0.12;
    if (t > 0.85) return (1 - t) / 0.15;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    return AnimatedBuilder(
      animation: _eased,
      builder: (context, child) {
        final pos = _position(_eased.value);
        return Positioned(
          left: pos.dx - _stoneSize / 2,
          top: pos.dy - _stoneSize / 2,
          child: IgnorePointer(
            child: Opacity(opacity: _opacity(_controller.value), child: child),
          ),
        );
      },
      child: AppHandIcon(
        AppHandIconData.pebble,
        size: _stoneSize,
        color: theme.textSecondary,
        fill: true,
        seed: widget.seed,
      ),
    );
  }
}
