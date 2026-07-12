import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import 'motion_scope.dart';

/// Loading, the Changayi way: a small hand-drawn pencil stroke slowly draws
/// itself across the page, rests, then starts again. Never a spinner.
/// Under reduce-motion it renders a static "…".
class PencilStrokeLoading extends StatefulWidget {
  final double width;
  final Color? color;

  const PencilStrokeLoading({super.key, this.width = 28.0, this.color});

  @override
  State<PencilStrokeLoading> createState() => _PencilStrokeLoadingState();
}

class _PencilStrokeLoadingState extends State<PencilStrokeLoading>
    with SingleTickerProviderStateMixin {
  static const _draw = AppMotion.strokeDraw;
  static const _rest = AppMotion.strokeRest;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // The stroke draws over [AppMotion.strokeDraw], then the full stroke
    // rests visible for [AppMotion.strokeRest] before the pass repeats.
    _controller = AnimationController(vsync: this, duration: _draw + _rest)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;
    final color = widget.color ?? theme.textFaint;

    if (context.reduceMotion) {
      return Text('…', style: AppTypography.body.copyWith(color: color));
    }

    final drawFraction = _draw.inMilliseconds / (_draw + _rest).inMilliseconds;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = (_controller.value / drawFraction).clamp(0.0, 1.0);
        return CustomPaint(
          size: Size(widget.width, widget.width * 14.0 / 120.0),
          painter: _PencilStrokePainter(color: color, progress: t),
        );
      },
    );
  }
}

/// Draws the primary HandUnderline pen pass, trimmed to [progress].
class _PencilStrokePainter extends CustomPainter {
  final Color color;
  final double progress;

  _PencilStrokePainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    // Same authored path as HandUnderline (120×14 viewBox), scaled down.
    final double sx = size.width / 120.0;
    final double sy = size.height / 14.0;
    canvas.save();
    canvas.scale(sx, sy);

    final Path stroke = Path()
      ..moveTo(3, 8)
      ..cubicTo(26, 4, 52, 10, 78, 6)
      ..cubicTo(92, 3.8, 106, 7, 117, 5);

    final Paint pencil = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0 / sx;

    for (final metric in stroke.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), pencil);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PencilStrokePainter old) =>
      old.color != color || old.progress != progress;
}
