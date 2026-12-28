import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/holiday_palette.dart';
import 'holiday_canvas.dart';
import 'holiday_clock.dart';
import 'holiday_field.dart';
import 'holiday_pieces.dart';
import 'holiday_scene.dart';

/// Paints a [HolidayField], again on every tick of [clock].
class HolidayFieldPainter extends CustomPainter {
  HolidayFieldPainter({
    required this.field,
    required this.clock,
    required this.dark,
  }) : super(repaint: clock);

  final HolidayField field;
  final HolidayClock clock;
  final bool dark;

  static final _layer = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final scene = field.scene;
    final colors = scene.colorsFor(dark: dark);
    // At their clearest, by the edge they come in from.
    final strength = field.full ? 0.85 : 0.7;
    for (final p in field.drifting) {
      final wave = math.sin(clock.time * p.swayRate + p.phase) * p.sway;
      final across = scene.drift == HolidayDrift.across;
      _paint(
        canvas,
        p,
        colors[p.color % colors.length],
        strength * field.presence(p),
        at: p.at + (across ? Offset(0, wave) : Offset(wave, 0)),
      );
    }
    if (scene.settles) _paintBank(canvas, size);
    for (final (kind, p) in field.bursting) {
      final left = 1 - p.age / (p.life ?? 1);
      _paint(
        canvas,
        p,
        kind.colors[p.color],
        math.min(1, left * 1.6),
        at: p.at,
      );
    }
  }

  void _paint(
    Canvas canvas,
    DriftingPiece p,
    Color color,
    double strength, {
    required Offset at,
  }) {
    if (strength <= 0) return;
    final turn = p.piece.tumbles
        ? p.turn
        : math.sin(clock.time + p.phase) * 0.12;
    final fades = strength < 1;
    final whole = fades && p.piece.layered;
    canvas.at(at.dx, at.dy, turn: turn, scale: p.scale, () {
      if (whole) {
        canvas.saveLayer(
          HolidayPiece.bounds,
          _layer..color = _layer.color.withValues(alpha: strength),
        );
      }
      paintHolidayPiece(
        canvas,
        p.piece,
        fades && !whole ? color.withValues(alpha: color.a * strength) : color,
        time: clock.time,
        phase: p.phase,
      );
      if (whole) canvas.restore();
    });
  }

  void _paintBank(Canvas canvas, Size size) {
    final bank = Path()..moveTo(-2, size.height + 2);
    for (var i = 0; i < field.bank.length; i++) {
      bank.lineTo(i * HolidayField.bankStep, size.height - field.bank[i]);
    }
    bank.lineTo(size.width + 2, size.height + 2);
    canvas.shape(
      bank,
      dark ? HolidayPalette.snowBankDark : HolidayPalette.snowBankLight,
    );
    if (!dark) canvas.outline(bank, HolidayPalette.snowBankEdge, 1);
  }

  @override
  bool shouldRepaint(HolidayFieldPainter old) =>
      old.field != field || old.dark != dark;
}
