import 'package:flutter/material.dart';

enum AppIconData { share, bookmark, heart, plus, x, trash, back }

class AppIcon extends StatelessWidget {
  final AppIconData icon;
  final double size;
  final Color? color;
  final bool fill;

  const AppIcon(
    this.icon, {
    super.key,
    this.size = 24.0,
    this.color,
    this.fill = false,
  });

  @override
  Widget build(BuildContext context) {
    final IconThemeData iconTheme = IconTheme.of(context);
    final Color iconColor = color ?? iconTheme.color ?? Colors.black;

    return CustomPaint(
      size: Size(size, size),
      painter: _AppIconPainter(icon: icon, color: iconColor, fill: fill),
    );
  }
}

class _AppIconPainter extends CustomPainter {
  final AppIconData icon;
  final Color color;
  final bool fill;

  _AppIconPainter({
    required this.icon,
    required this.color,
    required this.fill,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 24.0;
    canvas.scale(s, s);

    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = fill ? PaintingStyle.fill : PaintingStyle.stroke;

    switch (icon) {
      case AppIconData.share:
        _drawShare(canvas, paint);
        break;
      case AppIconData.bookmark:
        _drawBookmark(canvas, paint);
        break;
      case AppIconData.heart:
        _drawHeart(canvas, paint);
        break;
      case AppIconData.plus:
        _drawPlus(canvas, paint);
        break;
      case AppIconData.x:
        _drawX(canvas, paint);
        break;
      case AppIconData.trash:
        _drawTrash(canvas, paint);
        break;
      case AppIconData.back:
        _drawBack(canvas, paint);
        break;
    }
  }

  void _drawShare(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    final Path path = Path();
    path.moveTo(4, 12);
    path.lineTo(4, 20);
    path.arcToPoint(
      const Offset(6, 22),
      radius: const Radius.circular(2),
      clockwise: false,
    );
    path.lineTo(18, 22);
    path.arcToPoint(
      const Offset(20, 20),
      radius: const Radius.circular(2),
      clockwise: false,
    );
    path.lineTo(20, 12);

    path.moveTo(12, 15);
    path.lineTo(12, 3);
    path.moveTo(8, 7);
    path.lineTo(12, 3);
    path.lineTo(16, 7);
    canvas.drawPath(path, paint);
  }

  void _drawBookmark(Canvas canvas, Paint paint) {
    final Path path = Path();
    path.moveTo(19, 21);
    path.lineTo(12, 16);
    path.lineTo(5, 21);
    path.lineTo(5, 5);
    path.arcToPoint(const Offset(7, 3), radius: const Radius.circular(2));
    path.lineTo(17, 3);
    path.arcToPoint(const Offset(19, 5), radius: const Radius.circular(2));
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawHeart(Canvas canvas, Paint paint) {
    final Path path = Path();
    path.moveTo(12, 21);
    path.arcToPoint(
      const Offset(5, 14),
      radius: const Radius.circular(7),
      clockwise: false,
    );
    path.arcToPoint(
      const Offset(12, 7),
      radius: const Radius.circular(5.5),
      clockwise: true,
    );
    path.arcToPoint(
      const Offset(19, 14),
      radius: const Radius.circular(5.5),
      clockwise: true,
    );
    path.arcToPoint(
      const Offset(12, 21),
      radius: const Radius.circular(7),
      clockwise: false,
    );
    canvas.drawPath(path, paint);
  }

  void _drawPlus(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(12, 5), const Offset(12, 19), paint);
    canvas.drawLine(const Offset(5, 12), const Offset(19, 12), paint);
  }

  void _drawX(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(18, 6), const Offset(6, 18), paint);
    canvas.drawLine(const Offset(6, 6), const Offset(18, 18), paint);
  }

  void _drawTrash(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    final Path path = Path();
    path.moveTo(3, 6);
    path.lineTo(21, 6);
    path.moveTo(19, 6);
    path.lineTo(19, 20);
    path.arcToPoint(const Offset(17, 22), radius: const Radius.circular(2));
    path.lineTo(7, 22);
    path.arcToPoint(const Offset(5, 20), radius: const Radius.circular(2));
    path.lineTo(5, 6);
    path.moveTo(8, 6);
    path.lineTo(8, 4);
    path.arcToPoint(const Offset(10, 2), radius: const Radius.circular(2));
    path.lineTo(14, 2);
    path.arcToPoint(const Offset(16, 4), radius: const Radius.circular(2));
    path.lineTo(16, 6);
    canvas.drawPath(path, paint);
  }

  void _drawBack(Canvas canvas, Paint paint) {
    canvas.drawLine(const Offset(19, 12), const Offset(5, 12), paint);
    canvas.drawLine(const Offset(11, 6), const Offset(5, 12), paint);
    canvas.drawLine(const Offset(5, 12), const Offset(11, 18), paint);
  }

  @override
  bool shouldRepaint(covariant _AppIconPainter oldDelegate) {
    return oldDelegate.icon != icon ||
        oldDelegate.color != color ||
        oldDelegate.fill != fill;
  }
}
