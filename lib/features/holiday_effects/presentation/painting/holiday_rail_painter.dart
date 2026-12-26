import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/holiday_palette.dart';
import '../../domain/entities/holiday.dart';
import 'holiday_canvas.dart';
import 'holiday_clock.dart';
import 'holiday_pieces.dart';

/// A small spray of holiday things in the bottom left corner of the
/// navigation rail, largest in the corner and smaller along both edges, clear
/// of the buttons. Drawn again on every tick of [clock]; without one it keeps
/// still.
class HolidayRailPainter extends CustomPainter {
  HolidayRailPainter({required this.holiday, this.clock})
    : super(repaint: clock);

  final Holiday holiday;
  final HolidayClock? clock;

  /// Where each thing sits, from the corner (y goes up), its size, and which
  /// way is into the rail.
  static const _spots = [
    (x: 13.0, y: 13.0, scale: 1.0, inward: -math.pi / 4),
    (x: 8.5, y: 32.0, scale: 0.75, inward: 0.0),
    (x: 8.0, y: 50.0, scale: 0.58, inward: 0.0),
    (x: 7.0, y: 66.0, scale: 0.42, inward: 0.0),
    (x: 31.0, y: 7.0, scale: 0.6, inward: -math.pi / 2),
    (x: 47.0, y: 5.5, scale: 0.42, inward: -math.pi / 2),
  ];

  static final _stem = Path()
    ..moveTo(7, -74)
    ..cubicTo(10, -40, 4, -8, 20, -8)
    ..quadraticBezierTo(38, -8, 54, -4);

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock?.time ?? 0;
    final (cord, width) = _cord;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(0, size.height)
      ..outline(_stem, cord, width);
    for (final (i, spot) in _spots.indexed) {
      canvas.at(spot.x, -spot.y, scale: spot.scale, () {
        // Coloured alike along both edges, so neighbours always differ.
        _thing(canvas, i < 4 ? i : i - 3, spot.inward, t);
      });
    }
    canvas.restore();
  }

  (Color, double) get _cord => switch (holiday) {
    Holiday.christmas => (HolidayPalette.wire, 1.4),
    Holiday.newYear || Holiday.halloween => (HolidayPalette.bunting, 1),
    Holiday.tet => (HolidayPalette.branch, 2),
    Holiday.valentine => (HolidayPalette.thread, 1),
    Holiday.midAutumn => (HolidayPalette.cord, 1),
  };

  void _thing(Canvas canvas, int i, double inward, double t) {
    final sway = math.sin(t * 1.3 + i * 1.7) * 0.12;
    switch (holiday) {
      case Holiday.christmas:
        _bulb(canvas, i, t, HolidayPalette.bulbs);
      case Holiday.halloween:
        _bulb(canvas, i, t, HolidayPalette.spooky);
      case Holiday.newYear:
        const colors = HolidayPalette.paper;
        canvas.at(0, 0, turn: inward + sway, () {
          canvas.shape(_pennant, colors[i % colors.length]);
        });
      case Holiday.tet:
        canvas.at(0, 0, turn: i + sway, scale: 0.62, () {
          paintBlossom(
            canvas,
            i % 3 == 1 ? HolidayPalette.apricot : HolidayPalette.peach,
            HolidayPalette.stamen,
          );
        });
      case Holiday.valentine:
        const colors = HolidayPalette.hearts;
        canvas.at(0, 0, turn: sway, scale: 0.85, () {
          canvas.shape(heartPath, colors[i % colors.length]);
        });
      case Holiday.midAutumn:
        const colors = HolidayPalette.starLanterns;
        // Turned about its middle: the lantern is drawn 18 px below its cord.
        canvas.at(0, 0, turn: sway, scale: 0.5, () {
          canvas.at(0, -18, () {
            paintStarLantern(canvas, 0, colors[i % colors.length]);
          });
        });
    }
  }

  void _bulb(Canvas canvas, int i, double t, List<Color> colors) {
    final color = colors[i % colors.length];
    final lit = 0.45 + 0.55 * math.pow(math.sin(t * 2.2 + i * 1.9), 2);
    canvas
      ..glow(0, 3, 18, color, lit * 0.5)
      ..block(-2, -4, 4, 3, HolidayPalette.socket)
      ..oval(0, 4, 3.8, 5.8, color.withValues(alpha: 0.45 + lit * 0.55));
  }

  static final _pennant = Path()
    ..addPolygon(const [Offset(0, -8), Offset(0, 8), Offset(14, 0)], true);

  @override
  bool shouldRepaint(HolidayRailPainter old) =>
      old.holiday != holiday || old.clock != clock;
}
