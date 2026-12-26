import 'dart:ui';

import '../../../../core/theme/holiday_palette.dart';
import '../../domain/entities/holiday.dart';
import 'holiday_pieces.dart';

/// Which way a scene's pieces go.
enum HolidayDrift { fall, rise, across }

/// What drifts over the app on one holiday, and what a fixed bug sets off.
class HolidayScene {
  const HolidayScene({
    required this.pieces,
    required this.colors,
    this.colorsOnDark,
    required this.calmRate,
    required this.fullRate,
    required this.start,
    required this.scale,
    required this.speed,
    this.drift = HolidayDrift.fall,
    this.settles = false,
    required this.burst,
  });

  /// The usual piece, then one that turns up now and then.
  final (HolidayPiece, HolidayPiece) pieces;
  final List<Color> colors;

  /// On a dark theme, where [colors] would not show.
  final List<Color>? colorsOnDark;

  /// Pieces a second over a window of ordinary size, at each level.
  final double calmRate;
  final double fullRate;

  /// Pieces already in the air when the scene begins.
  final int start;
  final (double, double) scale;

  /// Pixels a second.
  final double speed;
  final HolidayDrift drift;

  /// Whether what falls gathers along the bottom of the window.
  final bool settles;
  final List<HolidayBurst> burst;

  List<Color> colorsFor({required bool dark}) =>
      dark ? colorsOnDark ?? colors : colors;

  static HolidayScene of(Holiday holiday) => switch (holiday) {
    Holiday.christmas => _christmas,
    Holiday.newYear => _newYear,
    Holiday.tet => _tet,
    Holiday.valentine => _valentine,
    Holiday.midAutumn => _midAutumn,
    Holiday.halloween => _halloween,
  };
}

/// One kind of piece thrown out by a burst.
class HolidayBurst {
  const HolidayBurst(
    this.piece,
    this.count,
    this.colors, {
    required this.scale,
    this.speed = (80, 260),
    this.gravity = 120,
    this.upwards = false,
  });

  final HolidayPiece piece;
  final int count;
  final List<Color> colors;
  final (double, double) scale;
  final (double, double) speed;
  final double gravity;

  /// Thrown up in a fan, rather than all round.
  final bool upwards;
}

const _christmas = HolidayScene(
  pieces: (HolidayPiece.snow, HolidayPiece.crystal),
  colors: HolidayPalette.snowLight,
  colorsOnDark: HolidayPalette.snowDark,
  calmRate: 4,
  fullRate: 9,
  start: 34,
  scale: (0.45, 1.25),
  speed: 46,
  settles: true,
  burst: [
    HolidayBurst(
      HolidayPiece.crystal,
      18,
      HolidayPalette.snowBurst,
      scale: (0.5, 1.1),
    ),
    HolidayBurst(
      HolidayPiece.snow,
      18,
      HolidayPalette.snowBurst,
      scale: (0.5, 1.1),
    ),
  ],
);

const _tet = HolidayScene(
  pieces: (HolidayPiece.petal, HolidayPiece.blossom),
  colors: HolidayPalette.petals,
  calmRate: 2,
  fullRate: 4.5,
  start: 20,
  scale: (0.55, 1.05),
  speed: 44,
  burst: [
    HolidayBurst(
      HolidayPiece.envelope,
      10,
      [HolidayPalette.red],
      scale: (0.65, 1),
      speed: (140, 330),
      gravity: 380,
      upwards: true,
    ),
    HolidayBurst(
      HolidayPiece.dot,
      26,
      HolidayPalette.coins,
      scale: (1.6, 3),
      speed: (120, 360),
      gravity: 380,
      upwards: true,
    ),
  ],
);

const _halloween = HolidayScene(
  pieces: (HolidayPiece.bat, HolidayPiece.bat),
  colors: [HolidayPalette.batLight],
  colorsOnDark: [HolidayPalette.batDark],
  calmRate: 0.25,
  fullRate: 0.7,
  start: 2,
  scale: (0.5, 0.9),
  speed: 120,
  drift: HolidayDrift.across,
  burst: [
    HolidayBurst(
      HolidayPiece.bat,
      14,
      [HolidayPalette.batDark],
      scale: (0.4, 0.75),
      speed: (170, 330),
      gravity: -60,
      upwards: true,
    ),
    HolidayBurst(HolidayPiece.dot, 20, HolidayPalette.spooky, scale: (1.4, 3)),
  ],
);

const _newYear = HolidayScene(
  pieces: (HolidayPiece.paper, HolidayPiece.paper),
  colors: HolidayPalette.paper,
  calmRate: 1.6,
  fullRate: 4,
  start: 26,
  scale: (0.6, 1.1),
  speed: 52,
  burst: [
    HolidayBurst(
      HolidayPiece.paper,
      54,
      HolidayPalette.paper,
      scale: (0.7, 1.2),
      speed: (140, 380),
      gravity: 330,
      upwards: true,
    ),
  ],
);

const _midAutumn = HolidayScene(
  pieces: (HolidayPiece.starLantern, HolidayPiece.starLantern),
  colors: HolidayPalette.starLanterns,
  calmRate: 0.35,
  fullRate: 0.8,
  start: 7,
  scale: (0.45, 0.8),
  speed: 30,
  drift: HolidayDrift.rise,
  burst: [
    HolidayBurst(
      HolidayPiece.starLantern,
      8,
      HolidayPalette.starLanterns,
      scale: (0.35, 0.6),
      speed: (110, 260),
      gravity: -40,
    ),
    HolidayBurst(HolidayPiece.dot, 26, HolidayPalette.coins, scale: (1.2, 2.6)),
  ],
);

const _valentine = HolidayScene(
  pieces: (HolidayPiece.heart, HolidayPiece.heart),
  colors: HolidayPalette.hearts,
  calmRate: 1,
  fullRate: 2.4,
  start: 12,
  scale: (0.45, 1.15),
  speed: 38,
  drift: HolidayDrift.rise,
  burst: [
    HolidayBurst(
      HolidayPiece.heart,
      30,
      HolidayPalette.hearts,
      scale: (0.5, 1.1),
      gravity: 60,
    ),
  ],
);
