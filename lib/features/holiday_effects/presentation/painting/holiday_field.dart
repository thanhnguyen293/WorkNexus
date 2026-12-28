import 'dart:math' as math;
import 'dart:ui';

import 'holiday_pieces.dart';
import 'holiday_scene.dart';

/// One piece in the air. Mutable: moved in place each step, never shared.
class DriftingPiece {
  DriftingPiece({
    required this.piece,
    required this.color,
    required this.at,
    required this.scale,
    required this.velocity,
    required this.phase,
    this.spin = 0,
    this.sway = 0,
    this.swayRate = 0,
    this.gravity = 0,
    this.life,
  });

  final HolidayPiece piece;

  /// An index into the scene's colours, or into the burst's.
  final int color;
  final double scale;
  final double phase;
  final double spin;
  final double sway;
  final double swayRate;
  final double gravity;

  /// Seconds a burst piece lasts; null for one that drifts until it leaves.
  final double? life;

  Offset at;
  Offset velocity;
  double turn = 0;
  double age = 0;
}

/// Everything in the air over the window on one holiday. Plain arithmetic, no
/// Flutter: the overlay steps it, the painter reads it.
class HolidayField {
  HolidayField(this.scene, {required this.full, math.Random? random})
    : _random = random ?? math.Random();

  final HolidayScene scene;
  final bool full;
  final math.Random _random;

  final List<DriftingPiece> drifting = [];
  final List<(HolidayBurst, DriftingPiece)> bursting = [];

  /// Height of what has gathered along the bottom, every [bankStep] px.
  List<double> bank = const [];
  static const bankStep = 6.0;
  static const _bankMax = 7.0;

  /// Off the edges, far enough for the largest piece to be out of sight.
  static const _margin = 60.0;

  /// A piece shows in full for the first [_fadeFrom] of its way across the
  /// window and is gone by [_fadeTo], so it never moves strongly over what the
  /// user is reading.
  static const _fadeFrom = 0.05;
  static const _fadeTo = 0.65;

  /// What is left of a flake as it lands, enough to join the bank.
  static const _landing = 0.12;

  /// The window area the rates are given for, and how far they stretch.
  static const _usualArea = 700000.0;

  Size _size = Size.zero;
  double _due = 0;

  Size get size => _size;

  /// Fits the field to a window of [size], scattering the first pieces.
  void resize(Size size) {
    if (size == _size || size.isEmpty) return;
    final first = _size == Size.zero;
    _size = size;
    if (scene.settles) {
      bank = List.filled((size.width / bankStep).ceil() + 1, 0);
    }
    if (!first) return;
    final count = full ? scene.start : (scene.start * 0.4).ceil();
    for (var i = 0; i < count; i++) {
      drifting.add(
        _drift()
          ..at = Offset(_between(0, size.width), _between(0, size.height)),
      );
    }
  }

  void step(double dt) {
    if (_size.isEmpty) return;
    final area = (_size.width * _size.height / _usualArea).clamp(0.5, 1.8);
    _due += dt * (full ? scene.fullRate : scene.calmRate) * area;
    for (; _due >= 1; _due--) {
      drifting.add(_drift());
    }
    for (final p in drifting) {
      p
        ..at += p.velocity * dt
        ..turn += p.spin * dt;
    }
    drifting.removeWhere((p) => _settled(p) || _gone(p));
    for (var i = 0; i < bank.length; i++) {
      bank[i] *= 1 - 0.012 * dt;
    }

    for (final (_, p) in bursting) {
      // Air slows a thrown piece; its weight then takes over.
      p
        ..velocity = p.velocity * math.pow(0.4, dt).toDouble()
        ..velocity += Offset(0, p.gravity * dt)
        ..at += p.velocity * dt
        ..turn += p.spin * dt
        ..age += dt;
    }
    bursting.removeWhere((b) => b.$2.age >= (b.$2.life ?? 0));
  }

  /// Throws out the scene's burst from [origin].
  void burst(Offset origin) {
    for (final kind in scene.burst) {
      for (var i = 0; i < kind.count; i++) {
        final angle = kind.upwards
            ? _between(-math.pi, 0)
            : _between(0, 2 * math.pi);
        bursting.add((
          kind,
          DriftingPiece(
            piece: kind.piece,
            color: _random.nextInt(kind.colors.length),
            at: origin,
            scale: _between(kind.scale.$1, kind.scale.$2),
            velocity: Offset.fromDirection(
              angle,
              _between(kind.speed.$1, kind.speed.$2),
            ),
            phase: _between(0, 2 * math.pi),
            spin: kind.piece.tumbles ? _between(-4, 4) : 0,
            gravity: kind.gravity,
            life: _between(0.9, 1.6),
          ),
        ));
      }
    }
  }

  DriftingPiece _drift() {
    final across = scene.drift == HolidayDrift.across;
    final fromLeft = _random.nextBool();
    final speed = scene.speed * _between(0.7, 1.4);
    return DriftingPiece(
      piece: _random.nextDouble() < 0.14 ? scene.pieces.$2 : scene.pieces.$1,
      color: _random.nextInt(scene.colors.length),
      at: switch (scene.drift) {
        HolidayDrift.fall => Offset(_between(-0.1, 1) * _size.width, -20),
        HolidayDrift.rise => Offset(
          _between(-0.1, 1) * _size.width,
          _size.height + _margin / 2,
        ),
        HolidayDrift.across => Offset(
          fromLeft ? -40 : _size.width + 40,
          // Above most of the content.
          _between(0.08, 0.35) * _size.height,
        ),
      },
      scale: _between(scene.scale.$1, scene.scale.$2),
      // A light breeze to the right.
      velocity: switch (scene.drift) {
        HolidayDrift.fall => Offset(8, speed),
        HolidayDrift.rise => Offset(8, -speed),
        HolidayDrift.across => Offset(fromLeft ? speed : -speed, 0),
      },
      phase: _between(0, 2 * math.pi),
      spin: scene.pieces.$1.tumbles ? _between(-1.2, 1.2) : 0,
      sway: across ? 26 : _between(10, 28),
      swayRate: across ? _between(1.6, 3) : _between(0.5, 1.4),
    );
  }

  /// How strongly [p] shows, 1 to 0: clear as it comes in, fading along its
  /// way.
  double presence(DriftingPiece p) {
    final way = switch (scene.drift) {
      HolidayDrift.fall => p.at.dy / _size.height,
      HolidayDrift.rise => 1 - p.at.dy / _size.height,
      HolidayDrift.across when p.velocity.dx < 0 => 1 - p.at.dx / _size.width,
      HolidayDrift.across => p.at.dx / _size.width,
    };
    final left =
        1 - ((way - _fadeFrom) / (_fadeTo - _fadeFrom)).clamp(0.0, 1.0);
    // Squared: most of it goes early, before the middle of the window.
    return math.max(left * left, scene.settles ? _landing : 0.0);
  }

  /// Faded out; or, for snow, past the bottom after the window shrank.
  bool _gone(DriftingPiece p) =>
      presence(p) <= 0 || p.at.dy > _size.height + _margin;

  /// Whether [p] has landed on the bank, which it then adds to.
  bool _settled(DriftingPiece p) {
    if (!scene.settles || bank.isEmpty) return false;
    final i = (p.at.dx / bankStep).floor().clamp(0, bank.length - 1);
    if (p.at.dy < _size.height - 3 - bank[i]) return false;
    for (
      var j = math.max(0, i - 6);
      j <= math.min(bank.length - 1, i + 6);
      j++
    ) {
      final d = j - i;
      bank[j] = math.min(
        _bankMax,
        bank[j] + p.scale * 0.5 * math.exp(-d * d / 12),
      );
    }
    return true;
  }

  double _between(double a, double b) => a + _random.nextDouble() * (b - a);
}
