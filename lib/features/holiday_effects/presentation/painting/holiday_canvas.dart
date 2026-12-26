import 'dart:math' as math;
import 'dart:ui';

/// The few strokes every holiday drawing is made of. The app draws these up to
/// 60 times a second, so paints are reused and glows come from cached shaders
/// (a gradient) rather than a blur.
extension HolidayCanvas on Canvas {
  static final _fill = Paint();
  static final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final _glow = Paint();
  static final _glows = <Color, Shader>{};

  void disc(double x, double y, double r, Color color) =>
      drawCircle(Offset(x, y), r, _fill..color = color);

  void oval(double x, double y, double rx, double ry, Color color) => drawOval(
    Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
    _fill..color = color,
  );

  void block(double x, double y, double w, double h, Color color) =>
      drawRect(Rect.fromLTWH(x, y, w, h), _fill..color = color);

  void shape(Path path, Color color) => drawPath(path, _fill..color = color);

  void outline(Path path, Color color, double width) => drawPath(
    path,
    _stroke
      ..color = color
      ..strokeWidth = width,
  );

  void stroke(List<Offset> points, Color color, double width) => drawPoints(
    PointMode.polygon,
    points,
    _stroke
      ..color = color
      ..strokeWidth = width,
  );

  /// A soft light of [color] round ([x], [y]), [strength] (0–1) at its middle.
  void glow(double x, double y, double r, Color color, double strength) {
    final shader = _glows[color] ??= Gradient.radial(Offset.zero, 1, [
      color,
      color.withValues(alpha: 0),
    ]);
    at(x, y, scale: r, () {
      drawCircle(
        Offset.zero,
        1,
        _glow
          ..shader = shader
          ..color = color.withValues(alpha: strength.clamp(0, 1)),
      );
    });
  }

  /// Runs [draw] with the origin moved to ([x], [y]), turned and scaled.
  void at(
    double x,
    double y,
    void Function() draw, {
    double turn = 0,
    double scale = 1,
  }) {
    save();
    translate(x, y);
    if (turn != 0) rotate(turn);
    if (scale != 1) this.scale(scale);
    draw();
    restore();
  }
}

/// The corners of a five-pointed star, tip up: long and short by turns.
List<Offset> starCorners(double outer, double inner) => [
  for (var i = 0; i < 10; i++)
    Offset.fromDirection(
      i * math.pi / 5 - math.pi / 2,
      i.isOdd ? inner : outer,
    ),
];
