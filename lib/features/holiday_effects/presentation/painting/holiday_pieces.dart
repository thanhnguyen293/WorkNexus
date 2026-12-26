import 'dart:math' as math;
import 'dart:ui';

import '../../../../core/theme/holiday_palette.dart';
import 'holiday_canvas.dart';

/// The small things that fall, rise or burst.
enum HolidayPiece {
  dot,
  snow,
  crystal,
  petal,
  blossom,
  paper,
  heart,
  starLantern,
  envelope,
  bat;

  /// Whether it tumbles as it moves; the rest only sway.
  bool get tumbles => switch (this) {
    heart || starLantern || bat => false,
    _ => true,
  };

  /// Whether it is drawn in several colours or overlapping parts, and so has
  /// to be faded as a whole.
  bool get layered => switch (this) {
    blossom || starLantern || envelope || bat => true,
    _ => false,
  };

  /// Everything [paintHolidayPiece] draws falls inside this.
  static const bounds = Rect.fromLTRB(-37, -20, 37, 56);
}

/// Draws [piece] about the origin, some 20 px across. [time] and [phase] move
/// its own parts (a flap, a flutter), each piece out of step with the others.
void paintHolidayPiece(
  Canvas canvas,
  HolidayPiece piece,
  Color color, {
  required double time,
  required double phase,
}) {
  switch (piece) {
    case HolidayPiece.dot:
      canvas.disc(0, 0, 1, color);
    case HolidayPiece.snow:
      canvas.disc(0, 0, 2.4, color);
    case HolidayPiece.crystal:
      canvas.outline(_crystal, color, 1.2);
    case HolidayPiece.petal:
      canvas
        ..scale(1, 0.35 + 0.65 * math.cos(time * 1.7 + phase).abs())
        ..shape(_petal, color);
    case HolidayPiece.blossom:
      paintBlossom(canvas, color, HolidayPalette.gold);
    case HolidayPiece.paper:
      canvas
        ..scale(1, math.cos(time * 5 + phase))
        ..block(-4, -2.6, 8, 5.2, color);
    case HolidayPiece.heart:
      canvas.shape(heartPath, color);
    case HolidayPiece.starLantern:
      paintStarLantern(canvas, 0, color);
    case HolidayPiece.envelope:
      canvas
        ..block(-7, -10, 14, 20, HolidayPalette.red)
        ..shape(_flap, HolidayPalette.redDark)
        ..disc(0, -1, 3.2, HolidayPalette.goldLight);
    case HolidayPiece.bat:
      _paintBat(canvas, math.sin(time * 13 + phase), color);
  }
}

void paintBlossom(Canvas canvas, Color color, Color middle) {
  for (var i = 0; i < 5; i++) {
    canvas
      ..save()
      ..rotate(i * 2 * math.pi / 5)
      ..translate(0, -7)
      ..scale(0.8, 0.85)
      ..shape(_petal, color)
      ..restore();
  }
  canvas.disc(0, 0, 2.6, middle);
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5 + 0.6;
    canvas.disc(math.sin(a) * 4.6, math.cos(a) * 4.6, 0.8, middle);
  }
}

/// A star lantern hung from the origin on a cord of [cord] px.
void paintStarLantern(Canvas canvas, double cord, Color color) {
  if (cord > 0) {
    canvas.stroke([Offset.zero, Offset(0, cord)], HolidayPalette.cord, 1.2);
  }
  canvas.at(0, cord + 18, () {
    canvas
      ..glow(0, 0, 36, HolidayPalette.goldLight, 0.35)
      ..outline(_ring, HolidayPalette.starRing, 1.6);
    for (var i = 0; i < 10; i++) {
      canvas.shape(_facets[i], i.isOdd ? color : HolidayPalette.goldLight);
    }
    canvas.disc(0, 0, 3, HolidayPalette.cream);
    for (final d in const [-7.0, 0.0, 7.0]) {
      canvas.stroke([Offset(d * 0.4, 18), Offset(d, 30)], color, 1.6);
    }
  });
}

/// [flap] runs from -1 (wings down) to 1 (up).
void _paintBat(Canvas canvas, double flap, Color color) {
  final up = -10 * flap;
  final wings = Path();
  for (final s in const [-1.0, 1.0]) {
    wings
      ..moveTo(0, -2)
      ..quadraticBezierTo(s * 8, -6 + up * 0.6, s * 22, up - 2)
      ..quadraticBezierTo(s * 19, up * 0.5 + 3, s * 18, up * 0.4 + 7)
      ..quadraticBezierTo(s * 13, up * 0.2 + 2, s * 10, up * 0.1 + 7)
      ..quadraticBezierTo(s * 6, 3, s * 2, 7)
      ..lineTo(0, 5)
      ..close();
  }
  canvas
    ..shape(wings, color)
    ..oval(0, 2, 3, 6, color)
    ..disc(0, -4, 3.4, color)
    ..shape(_ears, color)
    ..disc(-1.2, -4.3, 0.7, HolidayPalette.batEye)
    ..disc(1.2, -4.3, 0.7, HolidayPalette.batEye);
}

final heartPath = Path()
  ..moveTo(0, 9)
  ..cubicTo(-13, 0, -10, -10, -4.5, -9.5)
  ..cubicTo(-2, -9.3, -0.6, -7.6, 0, -6)
  ..cubicTo(0.6, -7.6, 2, -9.3, 4.5, -9.5)
  ..cubicTo(10, -10, 13, 0, 0, 9)
  ..close();

final _petal = Path()
  ..moveTo(0, 9)
  ..cubicTo(-7, 4, -8, -4, -3, -9)
  ..lineTo(0, -6)
  ..lineTo(3, -9)
  ..cubicTo(8, -4, 7, 4, 0, 9)
  ..close();

final _flap = Path()
  ..addPolygon(const [Offset(-7, -10), Offset(7, -10), Offset(0, -2)], true);

final _ears = Path()
  ..addPolygon(const [
    Offset(-3, -6),
    Offset(-2.6, -10),
    Offset(-0.6, -7),
  ], true)
  ..addPolygon(const [Offset(3, -6), Offset(2.6, -10), Offset(0.6, -7)], true);

final _crystal = () {
  final path = Path();
  for (var i = 0; i < 6; i++) {
    final arm = Offset.fromDirection(i * math.pi / 3);
    final side = Offset(-arm.dy, arm.dx);
    path
      ..moveTo(0, 0)
      ..lineTo(arm.dx * 9, arm.dy * 9);
    for (final s in const [-3.0, 3.0]) {
      final tip = arm * 8 + side * s;
      path
        ..moveTo(arm.dx * 5, arm.dy * 5)
        ..lineTo(tip.dx, tip.dy);
    }
  }
  return path;
}();

final _ring = Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 18));

final _facets = () {
  final corners = starCorners(18, 7.4);
  return [
    for (var i = 0; i < 10; i++)
      Path()
        ..addPolygon([Offset.zero, corners[i], corners[(i + 1) % 10]], true),
  ];
}();
