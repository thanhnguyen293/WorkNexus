import 'dart:math' as math;
import 'dart:ui';

import '../../../../core/theme/holiday_palette.dart';
import 'holiday_canvas.dart';
import 'holiday_pieces.dart';

/// The larger figures of the title bar, each drawn about the origin and
/// standing on y = 25 (or hanging from y = 0).

void paintTree(Canvas canvas, double time) {
  canvas.block(-3, 16, 6, 9, HolidayPalette.trunk);
  const tiers = [(17.0, 19.0, 17.0), (7.0, 15.0, 15.0), (-3.0, 11.0, 14.0)];
  for (final (i, (y, w, h)) in tiers.indexed) {
    canvas.shape(
      Path()
        ..moveTo(0, y - h)
        ..lineTo(w, y)
        ..quadraticBezierTo(0, y + 5, -w, y)
        ..close(),
      HolidayPalette.pine[i],
    );
  }
  const lights = [
    Offset(-10, 13),
    Offset(2, 14),
    Offset(11, 15),
    Offset(-6, 4),
    Offset(7, 5),
    Offset(0, -6),
  ];
  for (final (i, at) in lights.indexed) {
    final color = HolidayPalette.bulbs[i % HolidayPalette.bulbs.length];
    canvas
      ..glow(at.dx, at.dy, 8, color, 0.35 + 0.35 * math.sin(time * 3 + i * 2))
      ..disc(at.dx, at.dy, 1.8, color);
  }
  canvas.at(0, -18, () => canvas.shape(_treeStar, HolidayPalette.goldLight));
}

final _treeStar = Path()..addPolygon(starCorners(5.4, 2.1), true);

void paintKumquat(Canvas canvas) {
  canvas
    ..shape(_pot, HolidayPalette.pot)
    ..block(-11, 11, 22, 3.5, HolidayPalette.gold)
    ..stroke(const [Offset(0, 12), Offset(0, 2)], HolidayPalette.branch, 3)
    ..disc(0, -12, 10, HolidayPalette.leaf)
    ..disc(-8, -3, 9, HolidayPalette.leaf)
    ..disc(8, -3, 9, HolidayPalette.leaf)
    ..disc(0, -3, 10, HolidayPalette.leaf);
  const fruit = [
    Offset(-9, -6),
    Offset(-2, -15),
    Offset(6, -10),
    Offset(11, -2),
    Offset(1, -4),
    Offset(-6, 3),
    Offset(5, 4),
    Offset(-13, 0),
  ];
  for (final at in fruit) {
    canvas
      ..disc(at.dx, at.dy, 2.6, HolidayPalette.kumquat)
      ..disc(at.dx - 0.8, at.dy - 0.8, 0.8, HolidayPalette.kumquatShine);
  }
}

final _pot = Path()
  ..addPolygon(const [
    Offset(-10, 13),
    Offset(10, 13),
    Offset(7, 25),
    Offset(-7, 25),
  ], true);

/// A carved pumpkin whose candle flickers.
void paintPumpkin(Canvas canvas, double time) {
  final flame = 0.5 + 0.5 * math.sin(time * 9) * math.sin(time * 3.1);
  canvas.at(0, 12, () {
    canvas.glow(0, 0, 38, HolidayPalette.pumpkinGlow, 0.22 + 0.16 * flame);
    for (final x in const [-10.0, 10.0]) {
      canvas.oval(x, 0, 8, 13, HolidayPalette.pumpkinOuter);
    }
    for (final x in const [-5.0, 5.0]) {
      canvas.oval(x, 0, 8, 13, HolidayPalette.pumpkinInner);
    }
    final light =
        Color.lerp(
          HolidayPalette.pumpkinDim,
          HolidayPalette.pumpkinLit,
          flame,
        ) ??
        HolidayPalette.pumpkinLit;
    canvas
      ..oval(0, 0, 7, 13, HolidayPalette.pumpkinFront)
      ..stroke(
        const [Offset(0, -12), Offset(2, -18), Offset(6, -19)],
        HolidayPalette.pumpkinStem,
        3.4,
      )
      ..shape(_carving, light);
  });
}

final _carving = Path()
  ..addPolygon(const [Offset(-9, -1), Offset(-5.5, -7), Offset(-2, -1)], true)
  ..addPolygon(const [Offset(9, -1), Offset(5.5, -7), Offset(2, -1)], true)
  ..addPolygon(const [Offset(-1.5, 2), Offset(0, -1), Offset(1.5, 2)], true)
  ..moveTo(-11, 3)
  ..quadraticBezierTo(0, 9, 11, 3)
  ..quadraticBezierTo(8, 11, 4, 10)
  ..lineTo(3, 7.6)
  ..lineTo(1, 11)
  ..quadraticBezierTo(-6, 12, -11, 3)
  ..close();

void paintMoonRabbit(Canvas canvas) {
  const r = 21.0;
  canvas
    ..glow(0, 4, r * 1.7, HolidayPalette.moonGlow, 0.45)
    ..disc(0, 4, r, HolidayPalette.cream);
  for (final (x, y, k) in const [
    (-0.35, -0.3, 0.2),
    (0.4, 0.1, 0.15),
    (-0.1, 0.45, 0.22),
    (0.25, -0.5, 0.1),
  ]) {
    canvas.disc(x * r, 4 + y * r, k * r, HolidayPalette.crater);
  }
  canvas.at(0, 7, scale: 0.85, () {
    const c = HolidayPalette.rabbit;
    canvas
      ..oval(-3, 8, 9, 7, c)
      ..disc(6, 1, 5.4, c)
      ..disc(-12, 7, 3, c)
      ..oval(3, 14, 5, 2, c)
      ..at(4, -8, turn: -0.2, () => canvas.oval(0, 0, 1.9, 6.5, c))
      ..at(8.4, -7.6, turn: 0.25, () => canvas.oval(0, 0, 1.9, 6.5, c));
  });
}

/// A round red lantern on a cord of [cord] px.
void paintLantern(Canvas canvas, double cord) {
  canvas.stroke([Offset.zero, Offset(0, cord)], HolidayPalette.cord, 1.2);
  canvas.at(0, cord, () {
    canvas
      ..glow(0, 16, 34, HolidayPalette.lanternGlow, 0.28)
      ..oval(0, 16, 17, 14, HolidayPalette.red)
      ..outline(_ribs, HolidayPalette.lanternRib, 1)
      ..oval(-6, 11, 4, 5, HolidayPalette.lanternShine)
      ..block(-8, 0, 16, 4, HolidayPalette.gold)
      ..block(-8, 28, 16, 4, HolidayPalette.gold)
      ..stroke(const [Offset(0, 32), Offset(0, 38)], HolidayPalette.gold, 1.6);
    for (final d in const [-3.0, 0.0, 3.0]) {
      canvas.stroke(
        [Offset(d * 0.4, 38), Offset(d, 50)],
        HolidayPalette.red,
        1.5,
      );
    }
    canvas.disc(0, 38, 2.2, HolidayPalette.gold);
  });
}

final _ribs = Path()
  ..addOval(Rect.fromCenter(center: const Offset(0, 16), width: 11, height: 28))
  ..addOval(
    Rect.fromCenter(center: const Offset(0, 16), width: 24, height: 28),
  );

/// A flowering branch reaching in from above.
void paintSprig(Canvas canvas, Color flower) {
  const wood = HolidayPalette.branch;
  canvas
    ..stroke(
      const [
        Offset(-54, -22),
        Offset(-46, 16),
        Offset(-20, 26),
        Offset(6, 30),
        Offset(34, 44),
      ],
      wood,
      3,
    )
    ..stroke(const [Offset(-20, 26), Offset(-8, 44)], wood, 2)
    ..stroke(const [Offset(6, 30), Offset(22, 22)], wood, 2);
  for (final (i, (x, y, scale)) in const [
    (-36.0, 22.0, 0.75),
    (-20.0, 27.0, 0.95),
    (-8.0, 46.0, 0.9),
    (6.0, 31.0, 1.05),
    (23.0, 23.0, 0.75),
    (34.0, 45.0, 0.95),
  ].indexed) {
    canvas.at(x, y, turn: i.toDouble(), scale: scale, () {
      paintBlossom(canvas, flower, HolidayPalette.stamen);
    });
  }
}

/// A spider at the end of a thread of [thread] px.
void paintSpider(Canvas canvas, double thread, Color color) {
  canvas
    ..stroke([Offset.zero, Offset(0, thread)], color, 0.8)
    ..oval(0, thread + 7, 5, 6.5, color)
    ..disc(0, thread, 3.2, color);
  for (final s in const [-1.0, 1.0]) {
    for (var i = 0; i < 4; i++) {
      final reach = i.isOdd ? 2 : 0;
      canvas.stroke(
        [
          Offset(s * 3, thread + 3 + i * 2),
          Offset(s * (9 + reach), thread - 3 + i * 4),
          Offset(s * (11 + reach), thread + 4 + i * 4),
        ],
        color,
        1.1,
      );
    }
  }
}

/// A quarter web in a corner, opening down and to the right.
void paintWeb(Canvas canvas, Color color) => canvas.outline(_web, color, 0.8);

final _web = () {
  const spokes = 6;
  const reach = 74.0;
  final path = Path();
  Offset along(double spoke, double r) =>
      Offset.fromDirection(spoke * math.pi / 2 / spokes, r);
  for (var i = 0; i <= spokes; i++) {
    final end = along(i.toDouble(), reach);
    path
      ..moveTo(0, 0)
      ..lineTo(end.dx, end.dy);
  }
  for (var r = 16.0; r < reach; r += 13) {
    path.moveTo(r, 0);
    for (var i = 0; i < spokes; i++) {
      final sag = along(i + 0.5, r * 0.84);
      final end = along(i + 1.0, r);
      path.quadraticBezierTo(sag.dx, sag.dy, end.dx, end.dy);
    }
  }
  return path;
}();
