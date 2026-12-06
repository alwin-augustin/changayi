import 'dart:math';

import 'package:flutter/material.dart';
import '../../theme/theme_controller.dart';

/// The grain of the writing surface, laid over the whole app.
///
/// Each theme is a physical material; this overlay is what makes it feel
/// like one — paper fibres, clay mottling, cotton weave, charcoal shading.
/// Painted procedurally (no assets) from a fixed seed, at a few percent
/// opacity, above every screen and sheet: like looking at the page through
/// the material itself. Wrapped in [RepaintBoundary] so it rasterises once
/// per size/theme and costs nothing per frame.
class SurfaceTextureOverlay extends StatelessWidget {
  final AppThemeMode mode;

  /// Tints derived from the active palette: the surface's ink and a
  /// lighter patch colour.
  final Color ink;
  final Color light;

  const SurfaceTextureOverlay({
    super.key,
    required this.mode,
    required this.ink,
    required this.light,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            isComplex: true,
            willChange: false,
            painter: _SurfaceTexturePainter(
              mode: mode,
              ink: ink,
              light: light,
            ),
          ),
        ),
      ),
    );
  }
}

class _SurfaceTexturePainter extends CustomPainter {
  final AppThemeMode mode;
  final Color ink;
  final Color light;

  _SurfaceTexturePainter({
    required this.mode,
    required this.ink,
    required this.light,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Fixed seed: the sheet's grain never shimmers between builds.
    final rng = Random(1972);
    switch (mode) {
      case AppThemeMode.paper:
        _paper(canvas, size, rng);
        break;
      case AppThemeMode.clay:
        _clay(canvas, size, rng);
        break;
      case AppThemeMode.cotton:
        _cotton(canvas, size, rng);
        break;
      case AppThemeMode.charcoal:
        _charcoal(canvas, size, rng);
        break;
    }
  }

  Offset _point(Random rng, Size size) =>
      Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height);

  /// Paper — pulp mottling, tiny fibre flecks, a few hair-like strands.
  void _paper(Canvas canvas, Size size, Random rng) {
    _patches(canvas, size, rng,
        count: (size.width * size.height / 60000).round(),
        color: light.withValues(alpha: 0.05),
        minRadius: 30,
        maxRadius: 90);

    final fleck = Paint()..color = ink.withValues(alpha: 0.045);
    final flecks = (size.width * size.height / 1400).round();
    for (var i = 0; i < flecks; i++) {
      canvas.drawCircle(
          _point(rng, size), 0.4 + rng.nextDouble() * 0.7, fleck);
    }

    final fibre = Paint()
      ..color = ink.withValues(alpha: 0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..strokeCap = StrokeCap.round;
    final fibres = (size.width * size.height / 14000).round();
    for (var i = 0; i < fibres; i++) {
      final p = _point(rng, size);
      final angle = rng.nextDouble() * pi;
      final len = 3.0 + rng.nextDouble() * 6.0;
      final d = Offset(cos(angle), sin(angle)) * len;
      final bend = Offset(-d.dy, d.dx) * (rng.nextDouble() - 0.5) * 0.6;
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy)
          ..quadraticBezierTo(p.dx + d.dx / 2 + bend.dx,
              p.dy + d.dy / 2 + bend.dy, p.dx + d.dx, p.dy + d.dy),
        fibre,
      );
    }
  }

  /// Clay — uneven drying blotches and sand-grain pinpricks.
  void _clay(Canvas canvas, Size size, Random rng) {
    _patches(canvas, size, rng,
        count: (size.width * size.height / 30000).round(),
        color: ink.withValues(alpha: 0.035),
        minRadius: 8,
        maxRadius: 26);
    _patches(canvas, size, rng,
        count: (size.width * size.height / 50000).round(),
        color: light.withValues(alpha: 0.06),
        minRadius: 20,
        maxRadius: 70);

    final grain = Paint()..color = ink.withValues(alpha: 0.06);
    final grains = (size.width * size.height / 1000).round();
    for (var i = 0; i < grains; i++) {
      canvas.drawCircle(
          _point(rng, size), 0.4 + rng.nextDouble() * 0.8, grain);
    }
  }

  /// Cotton — a fine woven crosshatch with occasional slub flecks.
  void _cotton(Canvas canvas, Size size, Random rng) {
    final thread = Paint()
      ..color = ink.withValues(alpha: 0.022)
      ..strokeWidth = 0.5;
    const spacing = 4.0;
    for (double y = 0; y < size.height; y += spacing) {
      final jitter = (rng.nextDouble() - 0.5) * 1.2;
      canvas.drawLine(
          Offset(0, y + jitter), Offset(size.width, y + jitter), thread);
    }
    for (double x = 0; x < size.width; x += spacing) {
      final jitter = (rng.nextDouble() - 0.5) * 1.2;
      canvas.drawLine(
          Offset(x + jitter, 0), Offset(x + jitter, size.height), thread);
    }

    // Slubs — the little thickened threads in handwoven cloth.
    final slub = Paint()
      ..color = ink.withValues(alpha: 0.04)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final slubs = (size.width * size.height / 40000).round();
    for (var i = 0; i < slubs; i++) {
      final p = _point(rng, size);
      final horizontal = rng.nextBool();
      final len = 4.0 + rng.nextDouble() * 8.0;
      canvas.drawLine(
          p,
          p + (horizontal ? Offset(len, 0) : Offset(0, len)),
          slub);
    }
  }

  /// Charcoal — broad rubbed smudges, darker and lighter shading, and a
  /// pale grain where the stick skipped over the tooth of the sheet.
  void _charcoal(Canvas canvas, Size size, Random rng) {
    final smudges = (size.width * size.height / 25000).round();
    for (var i = 0; i < smudges; i++) {
      final dark = rng.nextBool();
      final paint = Paint()
        ..color = dark
            ? Colors.black.withValues(alpha: 0.05 + rng.nextDouble() * 0.05)
            : light.withValues(alpha: 0.025 + rng.nextDouble() * 0.03)
        ..strokeWidth = 18.0 + rng.nextDouble() * 42.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
      final p = _point(rng, size);
      // Shading strokes lean the way a hand rubs: down and to the right.
      final angle = pi / 4 + (rng.nextDouble() - 0.5) * 0.5;
      final len = 40.0 + rng.nextDouble() * 90.0;
      canvas.drawLine(
          p, p + Offset(cos(angle), sin(angle)) * len, paint);
    }

    final grain = Paint()..color = light.withValues(alpha: 0.05);
    final grains = (size.width * size.height / 900).round();
    for (var i = 0; i < grains; i++) {
      canvas.drawCircle(
          _point(rng, size), 0.4 + rng.nextDouble() * 0.8, grain);
    }
  }

  void _patches(
    Canvas canvas,
    Size size,
    Random rng, {
    required int count,
    required Color color,
    required double minRadius,
    required double maxRadius,
  }) {
    final paint = Paint()
      ..color = color
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(_point(rng, size),
          minRadius + rng.nextDouble() * (maxRadius - minRadius), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SurfaceTexturePainter old) =>
      old.mode != mode || old.ink != ink || old.light != light;
}
