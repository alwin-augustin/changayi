import 'dart:math' as math;
import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';

/// Aliya's handcrafted icon set — the editorial "anti-design" voice.
///
/// The glyph silhouettes are crude, organic beziers transcribed from the
/// design system's `HandIcon.jsx` (`GLYPHS`). On top of the already-imperfect
/// shapes we apply a per-instance "wobble" — every path is resampled and each
/// point nudged by smooth, seeded noise so the stroke reads as pencil-on-paper,
/// not a machine line (mirroring the JSX `feTurbulence`/`feDisplacementMap`).
///
/// The wobble is deterministic per (icon, seed) and **baked once into a cached
/// `Path`** (see [_wobbledPaths]); painting then just replays the cached path,
/// so there is no per-frame cost. Same [seed] → same wobble, always.
enum AliyaHandIconData {
  menu,
  pebble,
  cairn,
  sprout,
  book,
  person,
  dot,
  send,
  bookmark,
  heart,
  gear,
  plus,
  sun,
  pencil,
}

class AliyaHandIcon extends StatelessWidget {
  final AliyaHandIconData icon;
  final double size;
  final Color? color;
  final bool fill;
  final double strokeWidth;

  /// How far points are displaced — the JSX `rough` scale. 0 = clean.
  final double rough;

  /// Per-instance noise seed (the JSX `seed` prop). When null, derived from
  /// the glyph name so each icon has a stable, distinct hand.
  final int? seed;

  const AliyaHandIcon(
    this.icon, {
    super.key,
    this.size = 24.0,
    this.color,
    this.fill = false,
    this.strokeWidth = 1.6,
    this.rough = 1.8,
    this.seed,
  });

  @override
  Widget build(BuildContext context) {
    final IconThemeData iconTheme = IconTheme.of(context);
    final Color iconColor = color ?? iconTheme.color ?? Colors.black;
    return CustomPaint(
      size: Size(size, size),
      painter: _AliyaHandIconPainter(
        icon: icon,
        color: iconColor,
        fill: fill,
        strokeWidth: strokeWidth,
        rough: rough,
        seed: seed ?? (icon.name.codeUnitAt(0) % 90),
      ),
    );
  }
}

class _AliyaHandIconPainter extends CustomPainter {
  final AliyaHandIconData icon;
  final Color color;
  final bool fill;
  final double strokeWidth;
  final double rough;
  final int seed;

  _AliyaHandIconPainter({
    required this.icon,
    required this.color,
    required this.fill,
    required this.strokeWidth,
    required this.rough,
    required this.seed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Glyphs are authored on a 24×24 grid (matching the JSX viewBox).
    final double s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = fill ? PaintingStyle.fill : PaintingStyle.stroke;

    for (final path in _wobbledPaths(icon, seed, rough)) {
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  /// The wobbled paths for a glyph, baked once per (icon, seed, rough) and
  /// cached for the lifetime of the app. Painting is then a plain path replay
  /// with no bezier resampling — so the hand-drawn look costs nothing per frame.
  static final Map<String, List<Path>> _cache = {};

  List<Path> _wobbledPaths(AliyaHandIconData g, int seed, double rough) {
    final key = '${g.name}|$seed|$rough';
    return _cache.putIfAbsent(key, () {
      final wobble = _Wobble(seed, rough);
      return [for (final p in _glyph(g)) wobble.apply(p)];
    });
  }

  /// Returns the raw (clean) sub-paths for a glyph, transcribed from
  /// `HandIcon.jsx` GLYPHS. Each entry is one `<path d="…">`.
  List<Path> _glyph(AliyaHandIconData g) {
    switch (g) {
      case AliyaHandIconData.menu:
        return [
          _p((p) {
            p.moveTo(4, 7.5);
            p.cubicTo(9, 6.9, 15, 8.1, 20, 7.3);
          }),
          _p((p) {
            p.moveTo(4, 12.2);
            p.cubicTo(10, 11.6, 14, 12.8, 20, 12);
          }),
          _p((p) {
            p.moveTo(4, 16.8);
            p.cubicTo(8, 16.2, 16, 17.2, 20, 16.5);
          }),
        ];
      case AliyaHandIconData.pebble:
        return [
          _p((p) {
            p.moveTo(4.6, 13.4);
            p.cubicTo(4.2, 10.5, 6.8, 8.3, 10.2, 7.8);
            p.cubicTo(13.8, 7.3, 18.2, 7.5, 19.5, 10.3);
            p.cubicTo(20.7, 12.7, 19, 15.5, 15.8, 16.4);
            p.cubicTo(12.3, 17.4, 6.9, 17.2, 5.4, 15.1);
            p.cubicTo(4.9, 14.6, 4.6, 14, 4.6, 13.4);
            p.close();
          }),
        ];
      case AliyaHandIconData.cairn:
        return [
          _p((p) {
            p.moveTo(12, 3.4);
            p.cubicTo(14.4, 3.3, 15.8, 4.4, 15.6, 5.7);
            p.cubicTo(15.4, 7, 13.7, 7.6, 11.9, 7.5);
            p.cubicTo(9.9, 7.4, 8.6, 6.5, 8.8, 5.3);
            p.cubicTo(9, 4.1, 10.2, 3.5, 12, 3.4);
            p.close();
          }),
          _p((p) {
            p.moveTo(11.7, 8.2);
            p.cubicTo(14.8, 8, 16.8, 9, 16.7, 10.4);
            p.cubicTo(16.6, 11.8, 14.3, 12.5, 11.8, 12.4);
            p.cubicTo(9.2, 12.3, 7.4, 11.3, 7.6, 9.9);
            p.cubicTo(7.8, 8.7, 9.3, 8.3, 11.7, 8.2);
            p.close();
          }),
          _p((p) {
            p.moveTo(11.9, 13.1);
            p.cubicTo(15.6, 12.9, 18.2, 14, 18, 15.6);
            p.cubicTo(17.8, 17.2, 14.8, 18.1, 11.7, 18);
            p.cubicTo(8.4, 17.9, 6, 16.7, 6.2, 15);
            p.cubicTo(6.4, 13.6, 8.5, 13.2, 11.9, 13.1);
            p.close();
          }),
        ];
      case AliyaHandIconData.sprout:
        return [
          _p((p) {
            p.moveTo(12, 20);
            p.lineTo(12, 11.5);
          }),
          _p((p) {
            p.moveTo(12, 12.4);
            p.cubicTo(9.6, 12.8, 6.4, 11.4, 5.4, 8.6);
            p.cubicTo(8.2, 7.8, 11.2, 9, 12, 11.8);
          }),
          _p((p) {
            p.moveTo(12, 11.2);
            p.cubicTo(14, 11, 17.2, 9.4, 17.8, 6.4);
            p.cubicTo(15, 6, 12.4, 7.6, 12, 10.6);
          }),
        ];
      case AliyaHandIconData.book:
        return [
          _p((p) {
            p.moveTo(12, 6.2);
            p.cubicTo(9.8, 4.7, 7.2, 4.4, 4.6, 4.9);
            p.lineTo(4.6, 17.4);
            p.cubicTo(7.2, 16.9, 9.8, 17.2, 12, 18.7);
            p.cubicTo(14.2, 17.2, 16.8, 16.9, 19.4, 17.4);
            p.lineTo(19.4, 4.9);
            p.cubicTo(16.8, 4.4, 14.2, 4.7, 12, 6.2);
            p.close();
          }),
          _p((p) {
            p.moveTo(12, 6.4);
            p.lineTo(12, 18.4);
          }),
        ];
      case AliyaHandIconData.person:
        return [
          _p((p) {
            p.moveTo(12, 4.4);
            p.cubicTo(14.1, 4.3, 15.6, 6, 15.5, 8);
            p.cubicTo(15.4, 9.9, 13.9, 11.4, 12, 11.4);
            p.cubicTo(10.1, 11.4, 8.6, 9.9, 8.5, 8);
            p.cubicTo(8.4, 6, 9.9, 4.5, 12, 4.4);
            p.close();
          }),
          _p((p) {
            p.moveTo(5.4, 19.4);
            p.cubicTo(5.6, 15.7, 8.3, 13.4, 12, 13.4);
            p.cubicTo(15.7, 13.4, 18.4, 15.7, 18.6, 19.4);
          }),
        ];
      case AliyaHandIconData.dot:
        return [
          _p((p) {
            p.moveTo(12, 6);
            p.cubicTo(15.6, 6, 18, 8.4, 18, 12);
            p.cubicTo(18, 15.6, 15.6, 18, 12, 18);
            p.cubicTo(8.4, 18, 6, 15.6, 6, 12);
            p.cubicTo(6, 8.4, 8.4, 6, 12, 6);
            p.close();
          }),
        ];
      case AliyaHandIconData.send:
        return [
          _p((p) {
            p.moveTo(20, 4.4);
            p.lineTo(4.6, 11.2);
            p.cubicTo(4, 11.5, 4, 12.2, 4.7, 12.4);
            p.lineTo(10.4, 14);
            p.lineTo(12.3, 19.6);
            p.cubicTo(12.5, 20.2, 13.2, 20.2, 13.5, 19.6);
            p.close();
          }),
          _p((p) {
            p.moveTo(20, 4.4);
            p.lineTo(10.4, 14);
          }),
        ];
      case AliyaHandIconData.bookmark:
        return [
          _p((p) {
            p.moveTo(7.2, 4.6);
            p.cubicTo(7.2, 4.1, 7.6, 3.7, 8.1, 3.7);
            p.lineTo(15.9, 3.7);
            p.cubicTo(16.5, 3.7, 16.9, 4.2, 16.8, 4.8);
            p.lineTo(16.7, 19.9);
            p.cubicTo(16.7, 20.4, 16.2, 20.6, 15.8, 20.2);
            p.lineTo(12, 16.7);
            p.lineTo(8.2, 20.2);
            p.cubicTo(7.8, 20.6, 7.3, 20.4, 7.3, 19.9);
            p.close();
          }),
        ];
      case AliyaHandIconData.heart:
        return [
          _p((p) {
            p.moveTo(12, 19.2);
            p.cubicTo(7, 16, 4.2, 12.8, 4.4, 9.2);
            p.cubicTo(4.6, 6.6, 6.6, 5, 8.8, 5.2);
            p.cubicTo(10.4, 5.4, 11.4, 6.6, 12, 8);
            p.cubicTo(12.6, 6.6, 13.7, 5.4, 15.2, 5.2);
            p.cubicTo(17.4, 5, 19.4, 6.6, 19.6, 9.2);
            p.cubicTo(19.9, 12.8, 17, 16, 12, 19.2);
            p.close();
          }),
        ];
      case AliyaHandIconData.gear:
        return [
          _p((p) {
            p.moveTo(12, 8.6);
            p.cubicTo(13.9, 8.5, 15.5, 10, 15.4, 12);
            p.cubicTo(15.3, 13.9, 13.8, 15.4, 12, 15.4);
            p.cubicTo(10.1, 15.4, 8.6, 13.8, 8.6, 12);
            p.cubicTo(8.6, 10.1, 10.1, 8.7, 12, 8.6);
            p.close();
          }),
          _line(12, 3.4, 12, 5.6),
          _line(12, 18.4, 12, 20.6),
          _line(4.4, 12, 6.6, 12),
          _line(17.4, 12, 19.6, 12),
          _line(6.5, 6.5, 8, 8),
          _line(16, 16, 17.5, 17.5),
          _line(17.5, 6.5, 16, 8),
          _line(8, 16, 6.5, 17.5),
        ];
      case AliyaHandIconData.plus:
        return [
          _p((p) {
            p.moveTo(12, 5.2);
            p.cubicTo(11.9, 8, 12.1, 16, 12, 18.8);
          }),
          _p((p) {
            p.moveTo(5.2, 12);
            p.cubicTo(8, 11.9, 16, 12.1, 18.8, 12);
          }),
        ];
      case AliyaHandIconData.sun:
        return [
          _p((p) {
            p.moveTo(12, 8.2);
            p.cubicTo(14.2, 8.1, 15.9, 9.8, 15.8, 12);
            p.cubicTo(15.7, 14.1, 14.1, 15.8, 12, 15.8);
            p.cubicTo(9.8, 15.8, 8.2, 14.1, 8.2, 12);
            p.cubicTo(8.2, 9.8, 9.8, 8.3, 12, 8.2);
            p.close();
          }),
          _line(12, 2.6, 12, 4.8),
          _line(12, 19.2, 12, 21.4),
          _line(2.6, 12, 4.8, 12),
          _line(19.2, 12, 21.4, 12),
          _line(5.6, 5.6, 7.2, 7.2),
          _line(16.8, 16.8, 18.4, 18.4),
          _line(18.4, 5.6, 16.8, 7.2),
          _line(7.2, 16.8, 5.6, 18.4),
        ];
      case AliyaHandIconData.pencil:
        return [
          _p((p) {
            p.moveTo(5, 19);
            p.lineTo(6.6, 14.4);
            p.lineTo(16.3, 4.7);
            p.cubicTo(17, 4, 18.2, 4, 19, 4.8);
            p.cubicTo(19.8, 5.6, 19.8, 6.8, 19.1, 7.5);
            p.lineTo(9.4, 17.2);
            p.close();
          }),
          _line(14.6, 6.4, 17.4, 9.2),
        ];
    }
  }

  static Path _p(void Function(Path) build) {
    final Path path = Path();
    build(path);
    return path;
  }

  static Path _line(double x1, double y1, double x2, double y2) {
    final Path path = Path();
    path.moveTo(x1, y1);
    path.lineTo(x2, y2);
    return path;
  }

  @override
  bool shouldRepaint(covariant _AliyaHandIconPainter old) {
    return old.icon != icon ||
        old.color != color ||
        old.fill != fill ||
        old.strokeWidth != strokeWidth ||
        old.rough != rough ||
        old.seed != seed;
  }
}

/// Resamples a path and displaces each point by smooth, seeded noise — the Dart
/// stand-in for the SVG turbulence + displacement filter. Run once per glyph and
/// cached by [_AliyaHandIconPainter]; never on the paint hot path per frame.
class _Wobble {
  final double scale;
  late final double _ax;
  late final double _ay;
  late final double _fx;
  late final double _fy;

  _Wobble(int seed, this.scale) {
    final rand = math.Random(seed);
    _ax = rand.nextDouble() * math.pi * 2;
    _ay = rand.nextDouble() * math.pi * 2;
    _fx = 0.18 + rand.nextDouble() * 0.12;
    _fy = 0.18 + rand.nextDouble() * 0.12;
  }

  /// Distance along the path is the noise input, so displacement is continuous
  /// (adjacent points move together) rather than per-point jitter.
  Offset _noise(double t) {
    final double dx =
        math.sin(t * _fx + _ax) + 0.5 * math.sin(t * _fx * 2.3 + _ay);
    final double dy =
        math.cos(t * _fy + _ay) + 0.5 * math.cos(t * _fy * 1.9 + _ax);
    return Offset(dx * scale * 0.5, dy * scale * 0.5);
  }

  Path apply(Path source) {
    if (scale <= 0) return source;
    final Path out = Path();
    for (final metric in source.computeMetrics()) {
      final double len = metric.length;
      if (len == 0) continue;
      // ~2.6px sampling keeps the wobble visible while keeping the segment
      // count (and thus rasterization cost) low.
      final int steps = math.max(2, (len / 2.6).round());
      bool first = true;
      for (int i = 0; i <= steps; i++) {
        final double dist = len * i / steps;
        final tangent = metric.getTangentForOffset(dist);
        if (tangent == null) continue;
        final Offset wp = tangent.position + _noise(dist);
        if (first) {
          out.moveTo(wp.dx, wp.dy);
          first = false;
        } else {
          out.lineTo(wp.dx, wp.dy);
        }
      }
      if (_isClosed(metric)) out.close();
    }
    return out;
  }

  bool _isClosed(PathMetric metric) {
    final start = metric.getTangentForOffset(0)?.position;
    final end = metric.getTangentForOffset(metric.length)?.position;
    if (start == null || end == null) return false;
    return (start - end).distance < 0.5;
  }
}
