import 'dart:async';

import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import 'motion_scope.dart';

/// Reveal — content arrives like ink soaking into paper: a fade from 0 to 1
/// with a tiny rise ([shift] → 0). Fade and rise ride one controller, so
/// they read as a single gesture. Never scale.
///
/// Plays once on mount. Use `shift: 0` with [AppMotion.slow] for empty
/// states, which fade in without moving. Renders statically under
/// reduce-motion.
class Reveal extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final double shift;
  final Curve curve;

  const Reveal({
    super.key,
    required this.child,
    this.duration = AppMotion.reading,
    this.delay = Duration.zero,
    this.shift = AppMotion.revealShift,
    this.curve = AppMotion.standard,
  });

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CurvedAnimation _eased;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _eased = CurvedAnimation(parent: _controller, curve: widget.curve);
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void didUpdateWidget(Reveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.curve != widget.curve) {
      _eased.dispose();
      _eased = CurvedAnimation(parent: _controller, curve: widget.curve);
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _eased.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return widget.child;

    return FadeTransition(
      opacity: _eased,
      child: widget.shift == 0
          ? widget.child
          : AnimatedBuilder(
              animation: _eased,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, widget.shift * (1 - _eased.value)),
                child: child,
              ),
              child: widget.child,
            ),
    );
  }
}
