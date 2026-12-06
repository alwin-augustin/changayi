import 'package:flutter/material.dart';
import '../../theme/tokens.dart';
import 'app_hand_icon.dart';

enum AppCardVariant { raised, quiet, outline, clay }

class AppCard extends StatefulWidget {
  final Widget child;
  final AppCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool selected;

  /// Seeds the hand-drawn edge so each card's stroke sits slightly
  /// differently. Pass something stable per card (an id); when null all
  /// cards share one quiet default hand.
  final Object? seed;

  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.raised,
    this.padding,
    this.onTap,
    this.selected = false,
    this.seed,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).app;

    Color bg;
    Color borderColor;
    double strokeWidth = 1.0;
    List<BoxShadow> boxShadow;

    switch (widget.variant) {
      case AppCardVariant.raised:
        bg = _hovered ? theme.bgElevated : theme.surface;
        borderColor = theme.hairline;
        boxShadow = AppShadows.card;
        break;
      case AppCardVariant.quiet:
        bg = theme.surfaceQuiet;
        borderColor = theme.hairline;
        boxShadow = AppShadows.none;
        break;
      case AppCardVariant.outline:
        bg = Colors.transparent;
        borderColor = theme.border;
        boxShadow = AppShadows.none;
        break;
      case AppCardVariant.clay:
        bg = theme.surfaceClay;
        borderColor = theme.hairline;
        boxShadow = AppShadows.soft;
        break;
    }

    if (_focused) {
      borderColor = theme.focusRing;
      strokeWidth = 2.0;
    } else if (widget.selected) {
      borderColor = theme.accentInk;
      strokeWidth = 1.6;
    }

    // The wobbled outline IS the card's shape: shadow, fill and stroke are
    // all drawn from the same hand-drawn path, so nothing square or
    // perfectly-round peeks out at the corners. Theme changes stay smooth —
    // MaterialApp's AnimatedTheme lerps the extension colours frame by
    // frame, and the painter repaints on every colour change.
    Widget content = CustomPaint(
      painter: _HandCardPainter(
        fill: bg,
        stroke: borderColor,
        strokeWidth: strokeWidth,
        shadows: boxShadow,
        seed: widget.seed?.hashCode ?? 7,
      ),
      child: Padding(
        padding: widget.padding ?? const EdgeInsets.all(AppSpacing.gutter),
        child: widget.child,
      ),
    );

    if (widget.onTap != null) {
      content = Semantics(
        button: true,
        selected: widget.selected,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (v) => setState(() => _hovered = v),
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onTap?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: content,
          ),
        ),
      );
    }

    return content;
  }
}

/// Draws the card as one hand-drawn shape: a rounded rect run through
/// [HandWobble] — the same noise that shakes the hand icons — then used for
/// the shadow, the paper fill and the pen stroke alike. Displacement stays
/// well under a pixel and a half: close enough to straight that the eye
/// reads "card", irregular enough that no two edges are the machine-identical
/// line.
class _HandCardPainter extends CustomPainter {
  final Color fill;
  final Color stroke;
  final double strokeWidth;
  final List<BoxShadow> shadows;
  final int seed;

  _HandCardPainter({
    required this.fill,
    required this.stroke,
    required this.strokeWidth,
    required this.shadows,
    required this.seed,
  });

  /// Wobbling resamples the whole perimeter, so bake the path per size and
  /// replay it on subsequent paints (paint runs per frame during scrolls).
  Path? _path;
  Size? _pathSize;

  @override
  void paint(Canvas canvas, Size size) {
    if (_path == null || _pathSize != size) {
      final Path rect = Path()
        ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(AppRadius.lg),
        ));
      _path = HandWobble(seed, 1.2).apply(rect);
      _pathSize = size;
    }
    final Path path = _path!;

    for (final s in shadows) {
      canvas.drawPath(
        path.shift(s.offset),
        Paint()
          ..color = s.color
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            _blurSigma(s.blurRadius),
          ),
      );
    }

    if (fill.a > 0) {
      canvas.drawPath(path, Paint()..color = fill);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// Skia's radius→sigma conversion, so the blur matches what the same
  /// BoxShadow produced under BoxDecoration.
  static double _blurSigma(double radius) =>
      radius > 0 ? radius * 0.57735 + 0.5 : 0.0;

  @override
  bool shouldRepaint(covariant _HandCardPainter old) =>
      old.fill != fill ||
      old.stroke != stroke ||
      old.strokeWidth != strokeWidth ||
      old.seed != seed ||
      !listEquals(old.shadows, shadows);

  static bool listEquals(List<BoxShadow> a, List<BoxShadow> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
