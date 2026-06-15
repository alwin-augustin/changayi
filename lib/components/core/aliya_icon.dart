import 'dart:math';
import 'package:flutter/material.dart';

enum AliyaIconData {
  // Brand
  home,
  stones,
  sunrise,
  // Lucide equivalents
  share,
  bookmark,
  heart,
  settings,
  pencil,
  smile,
  search,
  plus,
  x,
  trash,
  check,
  chevronLeft,
  chevronRight,
  sun,
  moon,
  moreVertical,
}

class AliyaIcon extends StatelessWidget {
  final AliyaIconData icon;
  final double size;
  final Color? color;
  final bool fill;

  const AliyaIcon(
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
      painter: _AliyaIconPainter(
        icon: icon,
        color: iconColor,
        fill: fill,
      ),
    );
  }
}

class _AliyaIconPainter extends CustomPainter {
  final AliyaIconData icon;
  final Color color;
  final bool fill;

  _AliyaIconPainter({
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
      case AliyaIconData.home:
        _drawHome(canvas, paint);
        break;
      case AliyaIconData.stones:
        _drawStones(canvas, paint);
        break;
      case AliyaIconData.sunrise:
        _drawSunrise(canvas, paint);
        break;
      case AliyaIconData.share:
        _drawShare(canvas, paint);
        break;
      case AliyaIconData.bookmark:
        _drawBookmark(canvas, paint);
        break;
      case AliyaIconData.heart:
        _drawHeart(canvas, paint);
        break;
      case AliyaIconData.settings:
        _drawSettings(canvas, paint);
        break;
      case AliyaIconData.pencil:
        _drawPencil(canvas, paint);
        break;
      case AliyaIconData.smile:
        _drawSmile(canvas, paint);
        break;
      case AliyaIconData.search:
        _drawSearch(canvas, paint);
        break;
      case AliyaIconData.plus:
        _drawPlus(canvas, paint);
        break;
      case AliyaIconData.x:
        _drawX(canvas, paint);
        break;
      case AliyaIconData.trash:
        _drawTrash(canvas, paint);
        break;
      case AliyaIconData.check:
        _drawCheck(canvas, paint);
        break;
      case AliyaIconData.chevronLeft:
        _drawChevronLeft(canvas, paint);
        break;
      case AliyaIconData.chevronRight:
        _drawChevronRight(canvas, paint);
        break;
      case AliyaIconData.sun:
        _drawSun(canvas, paint);
        break;
      case AliyaIconData.moon:
        _drawMoon(canvas, paint);
        break;
      case AliyaIconData.moreVertical:
        _drawMoreVertical(canvas, paint);
        break;
    }
  }

  void _drawHome(Canvas canvas, Paint paint) {
    final Path path = Path();
    path.moveTo(3, 10);
    path.lineTo(12, 3);
    path.lineTo(21, 10);
    path.lineTo(21, 20);
    path.arcToPoint(const Offset(19, 22), radius: const Radius.circular(2));
    path.lineTo(5, 22);
    path.arcToPoint(const Offset(3, 20), radius: const Radius.circular(2));
    path.close();

    final Path door = Path();
    door.moveTo(9, 22);
    door.lineTo(9, 14);
    door.lineTo(15, 14);
    door.lineTo(15, 22);

    if (fill) {
      canvas.drawPath(path, paint);
      paint.color = Colors.white.withValues(alpha: 0.5);
      canvas.drawPath(door, paint);
    } else {
      canvas.drawPath(path, paint);
      canvas.drawPath(door, paint);
    }
  }

  void _drawStones(Canvas canvas, Paint paint) {
    // Two organic ovals
    final Path path1 = Path();
    path1.addOval(Rect.fromCenter(center: const Offset(10, 15), width: 12, height: 8));
    final Path path2 = Path();
    path2.addOval(Rect.fromCenter(center: const Offset(16, 11), width: 10, height: 6));
    
    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
  }

  void _drawSunrise(Canvas canvas, Paint paint) {
    final Path path = Path();
    path.moveTo(4, 18);
    path.lineTo(20, 18);
    path.moveTo(12, 18);
    path.arcTo(Rect.fromCenter(center: const Offset(12, 18), width: 12, height: 12), -pi, pi, false);
    
    final Paint linePaint = Paint()
      ..color = paint.color
      ..strokeWidth = paint.strokeWidth
      ..strokeCap = paint.strokeCap
      ..style = PaintingStyle.stroke;
      
    if (fill) {
      final Path fillPath = Path();
      fillPath.arcTo(Rect.fromCenter(center: const Offset(12, 18), width: 12, height: 12), -pi, pi, false);
      fillPath.close();
      canvas.drawPath(fillPath, paint);
      canvas.drawLine(const Offset(4, 18), const Offset(20, 18), linePaint);
    } else {
      canvas.drawPath(path, paint);
    }
    
    // Rays
    canvas.drawLine(const Offset(12, 4), const Offset(12, 8), linePaint);
    canvas.drawLine(const Offset(6.3, 9.7), const Offset(9.2, 12.5), linePaint);
    canvas.drawLine(const Offset(17.7, 9.7), const Offset(14.8, 12.5), linePaint);
  }

  void _drawShare(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    final Path path = Path();
    path.moveTo(4, 12);
    path.lineTo(4, 20);
    path.arcToPoint(const Offset(6, 22), radius: const Radius.circular(2), clockwise: false);
    path.lineTo(18, 22);
    path.arcToPoint(const Offset(20, 20), radius: const Radius.circular(2), clockwise: false);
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
    path.arcToPoint(const Offset(5, 14), radius: const Radius.circular(7), clockwise: false);
    path.arcToPoint(const Offset(12, 7), radius: const Radius.circular(5.5), clockwise: true);
    path.arcToPoint(const Offset(19, 14), radius: const Radius.circular(5.5), clockwise: true);
    path.arcToPoint(const Offset(12, 21), radius: const Radius.circular(7), clockwise: false);
    canvas.drawPath(path, paint);
  }

  void _drawSettings(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    canvas.drawCircle(const Offset(12, 12), 3, paint);
    final Path path = Path();
    // Simplified gear
    path.addOval(Rect.fromCenter(center: const Offset(12, 12), width: 14, height: 14));
    canvas.drawPath(path, paint);
  }

  void _drawPencil(Canvas canvas, Paint paint) {
    final Path path = Path();
    path.moveTo(12, 20);
    path.lineTo(21, 20);
    path.moveTo(16.5, 3.5);
    path.lineTo(20.5, 7.5);
    path.lineTo(7, 21);
    path.lineTo(3, 21);
    path.lineTo(3, 17);
    path.close();
    if(fill) {
        paint.style = PaintingStyle.stroke;
    }
    canvas.drawPath(path, paint);
  }

  void _drawSmile(Canvas canvas, Paint paint) {
    final Path path = Path();
    path.addOval(Rect.fromCenter(center: const Offset(12, 12), width: 18, height: 18));
    path.moveTo(8, 14);
    path.quadraticBezierTo(12, 18, 16, 14);
    
    if(fill) {
        canvas.drawCircle(const Offset(12, 12), 9, paint);
        paint.color = Colors.white;
        paint.style = PaintingStyle.stroke;
        canvas.drawPath(path, paint);
    } else {
        canvas.drawPath(path, paint);
        canvas.drawCircle(const Offset(9, 9), 1, paint..style=PaintingStyle.fill);
        canvas.drawCircle(const Offset(15, 9), 1, paint);
    }
  }

  void _drawSearch(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    canvas.drawCircle(const Offset(11, 11), 6, paint);
    canvas.drawLine(const Offset(15.24, 15.24), const Offset(20, 20), paint);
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

  void _drawCheck(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    final Path path = Path();
    path.moveTo(20, 6);
    path.lineTo(9, 17);
    path.lineTo(4, 12);
    canvas.drawPath(path, paint);
  }

  void _drawChevronLeft(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    final Path path = Path();
    path.moveTo(15, 18);
    path.lineTo(9, 12);
    path.lineTo(15, 6);
    canvas.drawPath(path, paint);
  }

  void _drawChevronRight(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    final Path path = Path();
    path.moveTo(9, 18);
    path.lineTo(15, 12);
    path.lineTo(9, 6);
    canvas.drawPath(path, paint);
  }

  void _drawSun(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.stroke;
    canvas.drawCircle(const Offset(12, 12), 4, paint);
    final List<Offset> rays = [
      const Offset(12, 3), const Offset(12, 5),
      const Offset(12, 19), const Offset(12, 21),
      const Offset(3, 12), const Offset(5, 12),
      const Offset(19, 12), const Offset(21, 12),
      const Offset(5.6, 5.6), const Offset(7, 7),
      const Offset(17, 17), const Offset(18.4, 18.4),
      const Offset(18.4, 5.6), const Offset(17, 7),
      const Offset(7, 17), const Offset(5.6, 18.4),
    ];
    for (int i = 0; i < rays.length; i += 2) {
      canvas.drawLine(rays[i], rays[i + 1], paint);
    }
  }

  void _drawMoon(Canvas canvas, Paint paint) {
    final Path path = Path();
    path.moveTo(21, 12.79);
    path.arcToPoint(
      const Offset(11.21, 3),
      radius: const Radius.circular(9),
      clockwise: false,
    );
    path.arcToPoint(
      const Offset(21, 12.79),
      radius: const Radius.circular(9),
      clockwise: false,
    );
    if(fill) {
      canvas.drawPath(path, paint);
    } else {
      paint.style = PaintingStyle.stroke;
      canvas.drawPath(path, paint);
    }
  }

  void _drawMoreVertical(Canvas canvas, Paint paint) {
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(12, 5), 1.5, paint);
    canvas.drawCircle(const Offset(12, 12), 1.5, paint);
    canvas.drawCircle(const Offset(12, 19), 1.5, paint);
  }

  @override
  bool shouldRepaint(covariant _AliyaIconPainter oldDelegate) {
    return oldDelegate.icon != icon ||
        oldDelegate.color != color ||
        oldDelegate.fill != fill;
  }
}
