import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/holiday_palette.dart';
import '../../domain/entities/holiday.dart';
import 'holiday_canvas.dart';
import 'holiday_clock.dart';
import 'holiday_figures.dart';
import 'holiday_pieces.dart';

/// Dresses the free stretch of the title bar: something strung or hung along
/// it and, for some holidays, a figure standing at its right end. Drawn again
/// on every tick of [clock]; without one it keeps still.
class HolidayDecorationPainter extends CustomPainter {
  HolidayDecorationPainter({
    required this.holiday,
    required this.dark,
    this.clock,
  }) : super(repaint: clock);

  final Holiday holiday;
  final bool dark;
  final HolidayClock? clock;

  /// Room for the figure at the end; narrower than this, nothing fits.
  static const _figureWidth = 56.0;
  static const _figureScale = 0.74;

  /// The figures stand on this line of their own drawing.
  static const _figureFoot = 25.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < _figureWidth) return;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final t = clock?.time ?? 0;
    final figure = _figure(canvas, t);
    final strung = figure == null ? size.width : size.width - _figureWidth;
    if (strung > _figureWidth * 2) _string(canvas, strung, t);
    if (figure != null) {
      canvas.at(
        size.width - _figureWidth / 2,
        size.height - 1 - _figureFoot * _figureScale,
        scale: _figureScale,
        figure,
      );
    }
    canvas.restore();
  }

  void Function()? _figure(Canvas canvas, double t) => switch (holiday) {
    Holiday.christmas => () => paintTree(canvas, t),
    Holiday.tet => () => paintKumquat(canvas),
    Holiday.halloween => () => paintPumpkin(canvas, t),
    Holiday.midAutumn => () => paintMoonRabbit(canvas),
    Holiday.newYear || Holiday.valentine => null,
  };

  void _string(Canvas canvas, double width, double t) {
    switch (holiday) {
      case Holiday.christmas:
        _lights(canvas, width, t);
      case Holiday.newYear:
        _bunting(canvas, width, t);
      case Holiday.tet:
        _hang(canvas, width, t, apart: 130, scale: 0.6, (i) {
          if (i.isEven) return paintLantern(canvas, 6);
          paintSprig(
            canvas,
            i % 4 == 1 ? HolidayPalette.peach : HolidayPalette.apricot,
          );
        });
      case Holiday.midAutumn:
        _hang(canvas, width, t, apart: 130, scale: 0.72, (i) {
          const colors = HolidayPalette.starLanterns;
          paintStarLantern(canvas, 4, colors[i % colors.length]);
        });
      case Holiday.valentine:
        _hang(canvas, width, t, apart: 80, scale: 0.8, (i) {
          final cord = 14.0 + i % 3 * 7;
          canvas
            ..stroke([Offset.zero, Offset(0, cord)], HolidayPalette.thread, 1)
            ..at(0, cord + 8, scale: 1 + 0.1 * math.sin(t * 4 + i), () {
              const colors = HolidayPalette.hearts;
              canvas.shape(heartPath, colors[i % 3]);
            });
        });
      case Holiday.halloween:
        final web = dark ? HolidayPalette.webDark : HolidayPalette.webLight;
        paintWeb(canvas, web);
        canvas.at(
          width * 0.55,
          0,
          turn: math.sin(t * 1.1) * 0.08,
          () => paintSpider(
            canvas,
            12 + 7 * math.sin(t * 0.9),
            dark ? HolidayPalette.spiderDark : HolidayPalette.spiderLight,
          ),
        );
    }
  }

  /// Hangs [draw] from the top edge, about every [apart] px, eight at most,
  /// swinging a little.
  void _hang(
    Canvas canvas,
    double width,
    double t,
    void Function(int i) draw, {
    required double apart,
    required double scale,
  }) {
    final count = (width / apart).floor().clamp(1, 8);
    for (var i = 0; i < count; i++) {
      canvas.at(
        (i + 0.5) * width / count,
        0,
        turn: math.sin(t * 1.3 + i * 1.7) * 0.07,
        scale: scale,
        () => draw(i),
      );
    }
  }

  void _lights(Canvas canvas, double width, double t) {
    final sag = _wire(canvas, width, HolidayPalette.wire, top: 6, depth: 13);
    final count = (width / 46).floor();
    const colors = HolidayPalette.bulbs;
    for (var i = 0; i < count; i++) {
      final x = (i + 0.5) * width / count;
      final y = sag(x);
      final color = colors[i % colors.length];
      final lit = 0.45 + 0.55 * math.pow(math.sin(t * 2.2 + i * 1.9), 2);
      canvas
        ..glow(x, y + 8, 19, color, lit * 0.55)
        ..block(x - 2, y, 4, 3, HolidayPalette.socket)
        ..oval(x, y + 8, 3.6, 5.6, color.withValues(alpha: 0.45 + lit * 0.55));
    }
  }

  void _bunting(Canvas canvas, double width, double t) {
    final sag = _wire(canvas, width, HolidayPalette.bunting, top: 3, depth: 11);
    final count = (width / 38).floor();
    const colors = HolidayPalette.paper;
    for (var i = 0; i < count; i++) {
      final x = (i + 0.5) * width / count;
      canvas.at(x, sag(x), turn: math.sin(t * 1.8 + i * 0.8) * 0.13, () {
        canvas.shape(_flag, colors[i % colors.length]);
      });
    }
  }

  /// Strings a wire across [width] in even swags and returns its height at x.
  double Function(double x) _wire(
    Canvas canvas,
    double width,
    Color color, {
    required double top,
    required double depth,
  }) {
    final swags = math.max(1, (width / 150).round());
    double sag(double x) =>
        top + math.sin(x / width * math.pi * swags).abs() * depth;
    canvas.stroke(
      [for (var x = 0.0; x <= width; x += 5) Offset(x, sag(x))],
      color,
      1.4,
    );
    return sag;
  }

  static final _flag = Path()
    ..addPolygon(const [Offset(-9, 0), Offset(9, 0), Offset(0, 19)], true);

  @override
  bool shouldRepaint(HolidayDecorationPainter old) =>
      old.holiday != holiday || old.dark != dark || old.clock != clock;
}
