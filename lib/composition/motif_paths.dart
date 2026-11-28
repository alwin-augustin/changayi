import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'motif_resolver.dart';

Path _p(void Function(Path) build) {
  final path = Path();
  build(path);
  return path;
}

Path _oval(
  double cx,
  double cy,
  double rx,
  double ry, [
  double tilt = 0,
]) {
  final dx = math.cos(tilt);
  final dy = math.sin(tilt);
  Offset pt(double lx, double ly) =>
      Offset(cx + lx * dx - ly * dy, cy + lx * dy + ly * dx);

  return _p((p) {
    const k = 0.55228475;
    final right = pt(rx, 0);
    final bottom = pt(0, ry);
    final left = pt(-rx, 0);
    final top = pt(0, -ry);
    p.moveTo(right.dx, right.dy);
    var c1 = pt(rx, ry * k);
    var c2 = pt(rx * k, ry);
    p.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, bottom.dx, bottom.dy);
    c1 = pt(-rx * k, ry);
    c2 = pt(-rx, ry * k);
    p.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, left.dx, left.dy);
    c1 = pt(-rx, -ry * k);
    c2 = pt(-rx * k, -ry);
    p.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, top.dx, top.dy);
    c1 = pt(rx * k, -ry);
    c2 = pt(rx, -ry * k);
    p.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, right.dx, right.dy);
    p.close();
  });
}

/// Tapered raindrop at ([cx], [cy]) with height [h].
List<Path> _teardrop(double cx, double cy, double h) {
  final top = Offset(cx + h * 0.14, cy - h * 0.52);
  final bot = Offset(cx - h * 0.10, cy + h * 0.45);
  return [
    _p((p) {
      p.moveTo(top.dx, top.dy);
      p.cubicTo(
        cx + h * 0.50,
        cy + h * 0.15,
        cx + h * 0.25,
        bot.dy + h * 0.08,
        bot.dx,
        bot.dy,
      );
      p.cubicTo(
        cx - h * 0.42,
        bot.dy + h * 0.02,
        cx - h * 0.22,
        cy - h * 0.05,
        top.dx,
        top.dy,
      );
      p.close();
    }),
  ];
}

/// Side-profile walking ant with rounded segments, bent legs, and curved antennae.
List<Path> _sideAnt(double cx, double cy, double tilt) {
  final dx = math.cos(tilt);
  final dy = math.sin(tilt);
  Offset pt(double along, double up) =>
      Offset(cx + along * dx + up * dy, cy + along * dy - up * dx);

  return [
    _oval(pt(-10.5, 2.0).dx, pt(-10.5, 2.0).dy, 6.2, 4.4, tilt - 0.12),
    _oval(pt(-0.8, 2.8).dx, pt(-0.8, 2.8).dy, 3.6, 2.6, tilt),
    _oval(pt(6.8, 4.0).dx, pt(6.8, 4.0).dy, 3.6, 3.2, tilt + 0.08),
    _p((p) {
      final s = pt(9.0, 6.2);
      final m = pt(12.2, 10.6);
      final e = pt(16.2, 11.4);
      p.moveTo(s.dx, s.dy);
      p.quadraticBezierTo(m.dx, m.dy, e.dx, e.dy);
    }),
    _p((p) {
      final s = pt(9.8, 4.8);
      final m = pt(13.8, 7.0);
      final e = pt(17.4, 5.2);
      p.moveTo(s.dx, s.dy);
      p.quadraticBezierTo(m.dx, m.dy, e.dx, e.dy);
    }),
    _p((p) {
      final a = pt(-2.2, 0.6);
      final k = pt(-7.0, -3.4);
      final f = pt(-11.4, -10.4);
      p.moveTo(a.dx, a.dy);
      p.lineTo(k.dx, k.dy);
      p.lineTo(f.dx, f.dy);
    }),
    _p((p) {
      final a = pt(-0.4, 0.4);
      final k = pt(-1.6, -4.4);
      final f = pt(-2.6, -11.0);
      p.moveTo(a.dx, a.dy);
      p.lineTo(k.dx, k.dy);
      p.lineTo(f.dx, f.dy);
    }),
    _p((p) {
      final a = pt(1.8, 0.6);
      final k = pt(5.6, -2.6);
      final f = pt(8.4, -10.2);
      p.moveTo(a.dx, a.dy);
      p.lineTo(k.dx, k.dy);
      p.lineTo(f.dx, f.dy);
    }),
  ];
}

/// Authored vector paths on a normalized 128×88 canvas for each [ObservationMotif].
List<Path> buildMotifPaths(ObservationMotif motif) {
  switch (motif) {
    case ObservationMotif.antsTrail:
      return [
        _p((p) {
          p.moveTo(14, 70);
          p.cubicTo(24, 68, 34, 67, 44, 66);
        }),
        _p((p) {
          p.moveTo(54, 64.5);
          p.cubicTo(64, 63, 74, 61.5, 83, 60);
        }),
        _p((p) {
          p.moveTo(93, 58.5);
          p.cubicTo(101, 57, 108, 55.5, 115, 54);
        }),
        ..._sideAnt(34, 49, -0.14),
        ..._sideAnt(82, 41, -0.14),
      ];
    case ObservationMotif.teaCup:
      return [
        _p((p) {
          p.moveTo(40, 36);
          p.cubicTo(40, 41, 84, 41, 84, 36);
          p.cubicTo(84, 31.6, 40, 31.6, 40, 36);
        }),
        _p((p) {
          p.moveTo(41, 37);
          p.cubicTo(42, 58, 47, 69, 52, 70);
          p.lineTo(72, 70);
          p.cubicTo(77, 69, 82, 58, 83, 37);
        }),
        _p((p) {
          p.moveTo(83, 43);
          p.cubicTo(95, 42, 96, 58, 81, 59);
        }),
        _p((p) {
          p.moveTo(30, 75);
          p.cubicTo(52, 77, 74, 77, 94, 75);
        }),
        _p((p) {
          p.moveTo(54, 27);
          p.cubicTo(51, 21, 59, 17, 55, 10);
        }),
        _p((p) {
          p.moveTo(70, 25);
          p.cubicTo(67, 19, 74, 15, 71, 9);
        }),
      ];
    case ObservationMotif.rainDrops:
      return [
        ..._teardrop(38, 28, 12),
        ..._teardrop(64, 21, 13),
        ..._teardrop(88, 30, 11.5),
        ..._teardrop(51, 44, 10),
        _p((p) {
          p.moveTo(28, 66);
          p.cubicTo(28, 72, 74, 72, 74, 66);
          p.cubicTo(74, 61.5, 28, 61.5, 28, 66);
        }),
        _p((p) {
          p.moveTo(62, 72);
          p.cubicTo(62, 77, 102, 77, 102, 72);
          p.cubicTo(102, 68, 62, 68, 62, 72);
        }),
      ];
    case ObservationMotif.umbrella:
      return [
        _p((p) {
          p.moveTo(28, 46);
          p.cubicTo(34, 22, 94, 22, 100, 46);
        }),
        _p((p) {
          p.moveTo(28, 46);
          p.cubicTo(38, 42.4, 46, 42.4, 52, 45.6);
          p.cubicTo(60, 42.4, 68, 42.4, 76, 45.6);
          p.cubicTo(82, 42.4, 90, 42.4, 100, 46);
        }),
        _p((p) {
          p.moveTo(64, 18);
          p.lineTo(64, 68);
          p.cubicTo(64, 77, 51, 77, 51, 69);
        }),
      ];
    case ObservationMotif.leaf:
      return [
        _p((p) {
          p.moveTo(32, 72);
          p.cubicTo(48, 60, 72, 42, 94, 20);
        }),
        _p((p) {
          p.moveTo(46, 61);
          p.cubicTo(42, 38, 66, 20, 94, 20);
          p.cubicTo(94, 46, 74, 66, 46, 61);
        }),
        _p((p) {
          p.moveTo(60, 50);
          p.lineTo(64, 36);
        }),
        _p((p) {
          p.moveTo(70, 41);
          p.lineTo(82, 40);
        }),
      ];
    case ObservationMotif.openBook:
      return [
        _p((p) {
          p.moveTo(64, 28);
          p.lineTo(64, 70);
        }),
        _p((p) {
          p.moveTo(64, 28);
          p.cubicTo(50, 21, 34, 21, 22, 26);
          p.lineTo(22, 66);
          p.cubicTo(34, 61, 50, 63, 64, 70);
        }),
        _p((p) {
          p.moveTo(64, 28);
          p.cubicTo(78, 21, 94, 21, 106, 26);
          p.lineTo(106, 66);
          p.cubicTo(94, 61, 78, 63, 64, 70);
        }),
        _p((p) {
          p.moveTo(32, 39);
          p.cubicTo(40, 37, 48, 37, 54, 39.6);
        }),
        _p((p) {
          p.moveTo(32, 49);
          p.cubicTo(40, 47, 48, 47.6, 54, 50);
        }),
      ];
    case ObservationMotif.window:
      return [
        _p((p) {
          p.moveTo(36, 14);
          p.lineTo(92, 14);
          p.lineTo(92, 72);
          p.lineTo(36, 72);
          p.close();
        }),
        _p((p) {
          p.moveTo(64, 14);
          p.lineTo(64, 72);
        }),
        _p((p) {
          p.moveTo(36, 43);
          p.lineTo(92, 43);
        }),
        _p((p) {
          p.moveTo(26, 72);
          p.lineTo(102, 72);
        }),
      ];
    case ObservationMotif.door:
      return [
        _p((p) {
          p.moveTo(42, 74);
          p.lineTo(42, 14);
          p.lineTo(86, 14);
          p.lineTo(86, 74);
        }),
        _p((p) {
          p.moveTo(42, 14);
          p.lineTo(70, 21);
          p.lineTo(70, 69);
          p.lineTo(42, 74);
        }),
        _p((p) {
          p.moveTo(63, 43);
          p.lineTo(63, 46.5);
        }),
        _p((p) {
          p.moveTo(30, 74);
          p.lineTo(98, 74);
        }),
      ];
    case ObservationMotif.key:
      return [
        _oval(36, 44, 14, 14),
        _p((p) {
          p.moveTo(50, 44);
          p.lineTo(102, 44);
        }),
        _p((p) {
          p.moveTo(86, 44);
          p.lineTo(86, 58);
        }),
        _p((p) {
          p.moveTo(98, 44);
          p.lineTo(98, 54);
        }),
      ];
    case ObservationMotif.lamp:
      return [
        _p((p) {
          p.moveTo(40, 58);
          p.lineTo(88, 58);
          p.cubicTo(84, 69, 74, 73, 64, 73);
          p.cubicTo(54, 73, 44, 69, 40, 58);
        }),
        _p((p) {
          p.moveTo(52, 76);
          p.lineTo(76, 76);
        }),
        _p((p) {
          p.moveTo(64, 53);
          p.cubicTo(57, 44, 59, 32, 64, 21);
          p.cubicTo(69, 32, 71, 44, 64, 53);
        }),
        _p((p) {
          p.moveTo(48, 30);
          p.lineTo(53, 33);
        }),
        _p((p) {
          p.moveTo(80, 30);
          p.lineTo(75, 33);
        }),
      ];
    case ObservationMotif.moonStars:
      return [
        _p((p) {
          p.moveTo(68, 18);
          p.cubicTo(46, 22, 40, 50, 56, 66);
          p.cubicTo(64, 72, 74, 71, 80, 66);
          p.cubicTo(62, 67, 55, 46, 61, 29);
          p.cubicTo(63, 24, 65.6, 20.4, 68, 18);
        }),
        _p((p) {
          p.moveTo(88, 24);
          p.lineTo(88, 34);
        }),
        _p((p) {
          p.moveTo(83, 29);
          p.lineTo(93, 29);
        }),
        _p((p) {
          p.moveTo(96, 44);
          p.lineTo(96, 51);
        }),
        _p((p) {
          p.moveTo(92.4, 47.6);
          p.lineTo(99.6, 47.6);
        }),
      ];
    case ObservationMotif.road:
      return [
        _p((p) {
          p.moveTo(14, 38);
          p.cubicTo(28, 36.5, 44, 37.5, 58, 37);
        }),
        _p((p) {
          p.moveTo(68, 37);
          p.cubicTo(82, 37.5, 98, 36.5, 114, 38);
        }),
        _p((p) {
          p.moveTo(20, 37.5);
          p.cubicTo(30, 23, 45, 23, 55, 37);
        }),
        _p((p) {
          p.moveTo(74, 37);
          p.cubicTo(86, 26, 100, 27, 109, 37.5);
        }),
        _p((p) {
          p.moveTo(22, 76);
          p.cubicTo(48, 63, 66, 51, 59, 37);
        }),
        _p((p) {
          p.moveTo(92, 76);
          p.cubicTo(84, 59, 76, 49, 67, 37);
        }),
        _p((p) {
          p.moveTo(57, 69);
          p.lineTo(64, 60);
        }),
        _p((p) {
          p.moveTo(65, 52);
          p.lineTo(65.5, 45);
        }),
      ];
    case ObservationMotif.busWindow:
      return [
        _p((p) {
          p.moveTo(26, 24);
          p.cubicTo(26, 17, 31, 15, 37, 15);
          p.lineTo(91, 15);
          p.cubicTo(97, 15, 102, 17, 102, 24);
          p.lineTo(102, 63);
          p.cubicTo(102, 70, 97, 72, 91, 72);
          p.lineTo(37, 72);
          p.cubicTo(31, 72, 26, 70, 26, 63);
          p.close();
        }),
        _p((p) {
          p.moveTo(26, 53);
          p.lineTo(102, 53);
        }),
        _p((p) {
          p.moveTo(31, 45);
          p.cubicTo(46, 35, 62, 42, 76, 37);
          p.cubicTo(84, 34, 92, 37, 97, 42);
        }),
        _oval(47, 29, 4.5, 4.5),
        _p((p) {
          p.moveTo(34, 62);
          p.lineTo(54, 62);
        }),
      ];
    case ObservationMotif.boat:
      return [
        _p((p) {
          p.moveTo(22, 46);
          p.cubicTo(48, 47, 80, 47, 106, 43);
          p.cubicTo(94, 58, 78, 62, 62, 62);
          p.cubicTo(44, 62, 30, 58, 22, 46);
        }),
        _p((p) {
          p.moveTo(56, 52);
          p.lineTo(78, 24);
        }),
        _p((p) {
          p.moveTo(32, 71);
          p.cubicTo(50, 68, 74, 74, 96, 70);
        }),
      ];
    case ObservationMotif.clock:
      return [
        _oval(64, 44, 28, 28),
        _p((p) {
          p.moveTo(64, 44);
          p.lineTo(64, 27);
        }),
        _p((p) {
          p.moveTo(64, 44);
          p.lineTo(78, 50);
        }),
      ];
    case ObservationMotif.bird:
      return [
        _p((p) {
          p.moveTo(20, 69);
          p.cubicTo(48, 66, 78, 62, 108, 56);
        }),
        _p((p) {
          p.moveTo(95, 58.5);
          p.cubicTo(98, 50, 106, 46, 111, 49);
          p.cubicTo(106, 54, 100, 57, 95, 58.5);
        }),
        _p((p) {
          p.moveTo(42, 49);
          p.cubicTo(46, 33, 62, 23, 74, 24);
          p.cubicTo(81, 24.5, 85, 29, 86, 33);
          p.lineTo(93, 35);
          p.lineTo(85.5, 38.5);
          p.cubicTo(82, 49, 71, 55, 56, 54);
          p.lineTo(31, 46);
          p.lineTo(42, 49);
        }),
        _p((p) {
          p.moveTo(52, 40);
          p.cubicTo(60, 44, 68, 43, 74, 38);
        }),
        _p((p) {
          p.moveTo(62, 54);
          p.lineTo(63, 64);
        }),
        _p((p) {
          p.moveTo(70, 53);
          p.lineTo(71, 63);
        }),
        _oval(77, 30.5, 1.3, 1.3),
      ];
    case ObservationMotif.penNib:
      return [
        _p((p) {
          p.moveTo(34, 60);
          p.lineTo(46, 37);
          p.lineTo(66, 26);
          p.lineTo(77, 37);
          p.lineTo(66, 57);
          p.close();
        }),
        _p((p) {
          p.moveTo(66, 26);
          p.lineTo(86, 12);
        }),
        _p((p) {
          p.moveTo(77, 37);
          p.lineTo(97, 23);
        }),
        _p((p) {
          p.moveTo(34, 60);
          p.lineTo(54, 44);
        }),
        _oval(58, 41, 3.2, 3.2),
        _p((p) {
          p.moveTo(26, 67);
          p.cubicTo(48, 63, 72, 70, 102, 65);
        }),
      ];
    case ObservationMotif.shoes:
      return [
        _p((p) {
          p.moveTo(44, 22);
          p.cubicTo(52, 22, 55, 32, 54, 50);
          p.cubicTo(53, 64, 50, 70, 44, 70);
          p.cubicTo(38, 70, 36, 62, 36.4, 48);
          p.cubicTo(37, 30, 39, 22, 44, 22);
          p.close();
        }),
        _p((p) {
          p.moveTo(38, 40);
          p.lineTo(45, 33);
          p.lineTo(52.4, 40);
        }),
        _p((p) {
          p.moveTo(78, 26);
          p.cubicTo(86, 26, 89, 36, 88, 54);
          p.cubicTo(87, 68, 84, 74, 78, 74);
          p.cubicTo(72, 74, 70, 66, 70.4, 52);
          p.cubicTo(71, 34, 73, 26, 78, 26);
          p.close();
        }),
        _p((p) {
          p.moveTo(72, 44);
          p.lineTo(79, 37);
          p.lineTo(86.4, 44);
        }),
      ];
    case ObservationMotif.fan:
      return [
        _oval(64, 44, 5, 5),
        _p((p) {
          p.moveTo(64, 38);
          p.cubicTo(60, 24, 62, 12, 66, 12);
          p.cubicTo(70, 12, 70, 24, 66, 38);
        }),
        _p((p) {
          p.moveTo(59, 47);
          p.cubicTo(44, 54, 33, 60, 35, 64);
          p.cubicTo(37, 67.6, 48, 61, 61, 49);
        }),
        _p((p) {
          p.moveTo(69, 47);
          p.cubicTo(84, 54, 95, 60, 93, 64);
          p.cubicTo(91, 67.6, 80, 61, 67, 49);
        }),
      ];
    case ObservationMotif.chair:
      return [
        _p((p) {
          p.moveTo(46, 16);
          p.lineTo(46, 74);
        }),
        _p((p) {
          p.moveTo(78, 14);
          p.lineTo(78, 44);
        }),
        _p((p) {
          p.moveTo(46, 22);
          p.lineTo(78, 20);
        }),
        _p((p) {
          p.moveTo(46, 48);
          p.lineTo(84, 44);
          p.lineTo(84, 70);
        }),
        _p((p) {
          p.moveTo(52, 48);
          p.lineTo(52, 70);
        }),
      ];
    case ObservationMotif.sunHorizon:
      return [
        _p((p) {
          p.moveTo(20, 62);
          p.cubicTo(48, 60, 80, 60, 108, 62);
        }),
        _p((p) {
          p.moveTo(40, 61);
          p.cubicTo(41, 41, 52, 33, 64, 33);
          p.cubicTo(76, 33, 87, 41, 88, 61);
        }),
        _p((p) {
          p.moveTo(64, 15);
          p.lineTo(64, 24);
        }),
        _p((p) {
          p.moveTo(39, 25);
          p.lineTo(45, 31);
        }),
        _p((p) {
          p.moveTo(89, 25);
          p.lineTo(83, 31);
        }),
        _p((p) {
          p.moveTo(26, 44);
          p.lineTo(34, 46);
        }),
        _p((p) {
          p.moveTo(102, 44);
          p.lineTo(94, 46);
        }),
      ];
    case ObservationMotif.waves:
      return [
        _p((p) {
          p.moveTo(22, 33);
          p.cubicTo(36, 26, 48, 26, 62, 33);
          p.cubicTo(76, 40, 90, 40, 106, 33);
        }),
        _p((p) {
          p.moveTo(18, 49);
          p.cubicTo(32, 42, 46, 42, 60, 49);
          p.cubicTo(74, 56, 88, 56, 102, 49);
        }),
        _p((p) {
          p.moveTo(26, 65);
          p.cubicTo(40, 58, 54, 58, 68, 65);
          p.cubicTo(82, 72, 94, 72, 108, 65);
        }),
      ];
    case ObservationMotif.clouds:
      return [
        _p((p) {
          p.moveTo(34, 52);
          p.cubicTo(24, 52, 22, 40, 32, 38);
          p.cubicTo(33, 25, 50, 21, 59, 30);
          p.cubicTo(66, 22, 84, 25, 86, 37);
          p.cubicTo(97, 37, 100, 51, 88, 52);
          p.close();
        }),
        _p((p) {
          p.moveTo(26, 64);
          p.cubicTo(40, 62, 54, 62, 68, 64);
        }),
        _p((p) {
          p.moveTo(76, 66);
          p.cubicTo(86, 64, 96, 64, 104, 66);
        }),
      ];
    case ObservationMotif.cookingPot:
      return [
        _p((p) {
          p.moveTo(40, 36);
          p.cubicTo(40, 41, 88, 41, 88, 36);
          p.cubicTo(88, 31.5, 40, 31.5, 40, 36);
        }),
        _p((p) {
          p.moveTo(41, 38);
          p.cubicTo(36, 56, 44, 72, 64, 72);
          p.cubicTo(84, 72, 92, 56, 87, 38);
        }),
        _p((p) {
          p.moveTo(71, 37);
          p.lineTo(89, 17);
        }),
        _p((p) {
          p.moveTo(55, 25);
          p.cubicTo(52, 19, 59, 15, 55, 9);
        }),
        _p((p) {
          p.moveTo(67, 24);
          p.cubicTo(65, 19, 71, 15, 68, 10);
        }),
      ];
    case ObservationMotif.phone:
      return [
        _p((p) {
          p.moveTo(42, 20);
          p.cubicTo(42, 14, 46, 13, 50, 13);
          p.lineTo(74, 13);
          p.cubicTo(78, 13, 82, 14, 82, 20);
          p.lineTo(82, 68);
          p.cubicTo(82, 74, 78, 75, 74, 75);
          p.lineTo(50, 75);
          p.cubicTo(46, 75, 42, 74, 42, 68);
          p.close();
        }),
        _p((p) {
          p.moveTo(48, 24);
          p.lineTo(76, 24);
          p.lineTo(76, 61);
          p.lineTo(48, 61);
          p.close();
        }),
        _oval(62, 68, 2.3, 2.3),
        _p((p) {
          p.moveTo(89, 24);
          p.cubicTo(94, 29, 94, 37, 89, 42);
        }),
        _p((p) {
          p.moveTo(95, 19);
          p.cubicTo(102, 27, 102, 39, 95, 47);
        }),
      ];
    case ObservationMotif.radio:
      return [
        _p((p) {
          p.moveTo(28, 34);
          p.cubicTo(28, 30, 31, 28, 35, 28);
          p.lineTo(93, 28);
          p.cubicTo(97, 28, 100, 30, 100, 34);
          p.lineTo(100, 68);
          p.cubicTo(100, 72, 97, 74, 93, 74);
          p.lineTo(35, 74);
          p.cubicTo(31, 74, 28, 72, 28, 68);
          p.close();
        }),
        _p((p) {
          p.moveTo(41, 28);
          p.lineTo(70, 10);
        }),
        _oval(47, 51, 11, 11),
        _p((p) {
          p.moveTo(67, 42);
          p.lineTo(91, 42);
        }),
        _oval(72, 57, 3.6, 3.6),
        _oval(86, 57, 3.6, 3.6),
      ];
    case ObservationMotif.threadSpool:
      return [
        _p((p) {
          p.moveTo(38, 20);
          p.lineTo(74, 20);
        }),
        _p((p) {
          p.moveTo(38, 68);
          p.lineTo(74, 68);
        }),
        _p((p) {
          p.moveTo(43, 20);
          p.cubicTo(45, 34, 45, 54, 43, 68);
        }),
        _p((p) {
          p.moveTo(69, 20);
          p.cubicTo(67, 34, 67, 54, 69, 68);
        }),
        _p((p) {
          p.moveTo(44.5, 31);
          p.lineTo(67.5, 35);
        }),
        _p((p) {
          p.moveTo(45, 41);
          p.lineTo(67, 45);
        }),
        _p((p) {
          p.moveTo(44.5, 51);
          p.lineTo(67.5, 55);
        }),
        _p((p) {
          p.moveTo(68, 59);
          p.cubicTo(86, 58, 92, 42, 104, 46);
          p.cubicTo(112, 49, 102, 67, 94, 71);
        }),
      ];
    case ObservationMotif.mirror:
      return [
        _oval(64, 37, 21, 26),
        _p((p) {
          p.moveTo(52, 28);
          p.lineTo(63, 17);
        }),
        _p((p) {
          p.moveTo(52, 39);
          p.lineTo(70, 21);
        }),
        _p((p) {
          p.moveTo(64, 63);
          p.lineTo(64, 73);
        }),
        _p((p) {
          p.moveTo(44, 73);
          p.cubicTo(56, 71.5, 72, 71.5, 84, 73);
        }),
      ];
    case ObservationMotif.camera:
      return [
        _p((p) {
          p.moveTo(26, 30);
          p.lineTo(48, 30);
          p.lineTo(54, 20);
          p.lineTo(74, 20);
          p.lineTo(80, 30);
          p.lineTo(102, 30);
          p.lineTo(102, 70);
          p.lineTo(26, 70);
          p.close();
        }),
        _oval(64, 50, 13, 13),
        _oval(64, 50, 6, 6),
        _oval(37, 40, 3, 3),
        _p((p) {
          p.moveTo(88, 24);
          p.lineTo(88, 30);
        }),
      ];
    case ObservationMotif.bag:
      return [
        _p((p) {
          p.moveTo(39, 34);
          p.lineTo(89, 34);
          p.lineTo(93, 68);
          p.cubicTo(93, 73, 88, 75, 82, 75);
          p.lineTo(46, 75);
          p.cubicTo(40, 75, 35, 73, 35, 68);
          p.close();
        }),
        _p((p) {
          p.moveTo(50, 34);
          p.cubicTo(50, 15, 78, 15, 78, 34);
        }),
        _p((p) {
          p.moveTo(44, 53);
          p.cubicTo(56, 55, 72, 55, 84, 53);
        }),
      ];
    case ObservationMotif.pillow:
      return [
        _p((p) {
          p.moveTo(26, 26);
          p.cubicTo(50, 30, 78, 30, 102, 26);
          p.cubicTo(98, 39, 98, 51, 102, 64);
          p.cubicTo(78, 60, 50, 60, 26, 64);
          p.cubicTo(30, 51, 30, 39, 26, 26);
          p.close();
        }),
        _p((p) {
          p.moveTo(33, 33);
          p.lineTo(41, 38);
        }),
        _p((p) {
          p.moveTo(95, 57);
          p.lineTo(87, 52);
        }),
        _p((p) {
          p.moveTo(52, 46);
          p.cubicTo(60, 48, 68, 48, 76, 46);
        }),
      ];
    case ObservationMotif.pottery:
      return [
        _p((p) {
          p.moveTo(50, 18);
          p.cubicTo(58, 20, 70, 20, 78, 18);
        }),
        _p((p) {
          p.moveTo(52, 18.5);
          p.lineTo(56, 28);
          p.cubicTo(37, 36, 36, 62, 50, 71);
          p.lineTo(78, 71);
          p.cubicTo(92, 62, 91, 36, 72, 28);
          p.lineTo(76, 18.5);
        }),
        _p((p) {
          p.moveTo(32, 75);
          p.cubicTo(54, 76.5, 74, 76.5, 96, 75);
        }),
      ];
    case ObservationMotif.cairn:
      return [
        _oval(64, 65, 28, 9),
        _oval(63, 45, 20, 8, -0.04),
        _oval(64, 26, 13, 6.5, 0.05),
      ];
    case ObservationMotif.paperNote:
      return [
        _p((p) {
          p.moveTo(36, 14);
          p.lineTo(82, 14);
          p.lineTo(94, 26);
          p.lineTo(94, 74);
          p.lineTo(36, 74);
          p.close();
        }),
        _p((p) {
          p.moveTo(82, 14);
          p.lineTo(82, 26);
          p.lineTo(94, 26);
        }),
        _p((p) {
          p.moveTo(46, 38);
          p.lineTo(78, 38);
        }),
        _p((p) {
          p.moveTo(46, 49);
          p.lineTo(82, 49);
        }),
        _p((p) {
          p.moveTo(46, 60);
          p.lineTo(68, 60);
        }),
      ];
  }
}
