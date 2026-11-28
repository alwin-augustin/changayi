import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/core/app_hand_icon.dart';
import '../components/motion/motion_scope.dart';
import '../theme/tokens.dart';
import 'motif_paths.dart';
import 'motif_resolver.dart';

export 'motif_resolver.dart' show ObservationMotif, resolveMotifFor;

/// Renders an [ObservationMotif] as a crisp hand-inked editorial vignette.
///
/// When [animate] is true and [revealed] flips from false to true (e.g. after
/// the observation finishes writing), the stroke draws itself softly across the
/// paper; under reduce-motion or static rendering ([animate] = false, used on
/// share cards), the full cached path paints immediately.
class ObservationMotifWidget extends StatefulWidget {
  final ObservationMotif motif;
  final int variation;
  final Color color;
  final double width;
  final double height;
  final double opacity;
  final double strokeWidth;
  final bool animate;
  final bool revealed;

  const ObservationMotifWidget({
    super.key,
    required this.motif,
    required this.variation,
    required this.color,
    this.width = 128.0,
    this.height = 88.0,
    this.opacity = 0.78,
    this.strokeWidth = 1.75,
    this.animate = false,
    this.revealed = true,
  });

  @override
  State<ObservationMotifWidget> createState() => _ObservationMotifWidgetState();
}

class _ObservationMotifWidgetState extends State<ObservationMotifWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      value: (!widget.animate || widget.revealed) ? 1.0 : 0.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = widget.animate
        ? context.motion(AppMotion.strokeDraw)
        : Duration.zero;
    if (!widget.animate || context.reduceMotion) {
      _controller.value = widget.revealed ? 1.0 : 0.0;
    }
  }

  @override
  void didUpdateWidget(ObservationMotifWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.animate
        ? context.motion(AppMotion.strokeDraw)
        : Duration.zero;
    if (!widget.animate || context.reduceMotion) {
      _controller.value = widget.revealed ? 1.0 : 0.0;
      return;
    }
    if (widget.motif != oldWidget.motif) {
      _controller.value = widget.revealed ? 1.0 : 0.0;
      return;
    }
    if (widget.revealed && !oldWidget.revealed) {
      _controller.forward(from: 0.0);
    } else if (!widget.revealed && oldWidget.revealed) {
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.revealed) {
      return SizedBox(width: widget.width, height: widget.height);
    }
    final progressValue =
        (!widget.animate || context.reduceMotion) ? null : _controller;

    if (progressValue == null) {
      return CustomPaint(
        size: Size(widget.width, widget.height),
        painter: ObservationMotifPainter(
          motif: widget.motif,
          seed: widget.variation,
          color: widget.color,
          opacity: widget.opacity,
          strokeWidth: widget.strokeWidth,
        ),
      );
    }

    return AnimatedBuilder(
      animation: progressValue,
      builder: (context, _) {
        final t = AppMotion.standard.transform(progressValue.value);
        return CustomPaint(
          size: Size(widget.width, widget.height),
          painter: ObservationMotifPainter(
            motif: widget.motif,
            seed: widget.variation,
            color: widget.color,
            opacity: widget.opacity * (0.25 + 0.75 * t),
            strokeWidth: widget.strokeWidth,
            progress: t,
          ),
        );
      },
    );
  }
}

class ObservationMotifPainter extends CustomPainter {
  final ObservationMotif motif;
  final int seed;
  final Color color;
  final double opacity;
  final double strokeWidth;
  final double progress;

  const ObservationMotifPainter({
    required this.motif,
    required this.seed,
    required this.color,
    this.opacity = 0.78,
    this.strokeWidth = 1.75,
    this.progress = 1.0,
  });

  static const double viewWidth = 128.0;
  static const double viewHeight = 88.0;
  static const double _rough = 1.25;
  static const int _maxCacheEntries = 256;

  static final Map<String, List<Path>> _cache = {};

  /// Current number of cached native path groups (bounded by [_maxCacheEntries]).
  @visibleForTesting
  static int get cacheLength => _cache.length;

  /// Clears cached wobbled paths cleanly (primarily for testing).
  @visibleForTesting
  static void clearCache() => _cache.clear();

  static List<Path> _wobbledPaths(ObservationMotif motif, int seed) {
    final key = '${motif.name}|$seed|$_rough';
    final cached = _cache[key];
    if (cached != null) return cached;
    if (_cache.length >= _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    final wobble = HandWobble(seed ^ motif.index * 31, _rough);
    final paths = [for (final p in buildMotifPaths(motif)) wobble.apply(p)];
    _cache[key] = paths;
    return paths;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final sx = size.width / viewWidth;
    final sy = size.height / viewHeight;
    final scale = math.min(sx, sy);

    canvas.save();
    canvas.translate(
      (size.width - viewWidth * scale) / 2,
      (size.height - viewHeight * scale) / 2,
    );
    canvas.scale(scale, scale);

    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final paths = _wobbledPaths(motif, seed);
    if (progress >= 0.999) {
      for (final path in paths) {
        canvas.drawPath(path, paint);
      }
    } else {
      final metrics = [for (final p in paths) ...p.computeMetrics()];
      final totalLen = metrics.fold<double>(0.0, (s, m) => s + m.length);
      var remaining = totalLen * progress;
      for (final m in metrics) {
        if (remaining <= 0) break;
        final drawLen = math.min(m.length, remaining);
        canvas.drawPath(m.extractPath(0, drawLen), paint);
        remaining -= drawLen;
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ObservationMotifPainter old) =>
      old.motif != motif ||
      old.seed != seed ||
      old.color != color ||
      old.opacity != opacity ||
      old.strokeWidth != strokeWidth ||
      old.progress != progress;
}
