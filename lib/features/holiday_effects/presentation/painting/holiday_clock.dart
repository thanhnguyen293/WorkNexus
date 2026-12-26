import 'dart:async';

import 'package:flutter/foundation.dart';

/// Moves the holiday drawings. A timer rather than a `Ticker`: a ticker has
/// the whole window drawn at the display's full rate (120 Hz) for as long as
/// it runs, which drifting snow does not need.
class HolidayClock extends ChangeNotifier {
  static const _calm = Duration(milliseconds: 33);

  /// While a burst flies, whose pieces are quick enough to stutter.
  static const _quick = Duration(milliseconds: 16);

  /// The longest step taken at once, so nothing leaps after a stall.
  static const _maxStep = 0.1;

  final _watch = Stopwatch();
  Timer? _timer;
  bool _fast = false;

  /// Seconds run so far, and in the latest step.
  double time = 0;
  double step = 0;

  bool get isRunning => _timer != null;

  void run({required bool running, bool fast = false}) {
    if (running == isRunning && fast == _fast) return;
    _fast = fast;
    _timer?.cancel();
    _timer = running ? Timer.periodic(fast ? _quick : _calm, _tick) : null;
    if (!running) {
      _watch.stop();
    } else if (!_watch.isRunning) {
      _watch
        ..reset()
        ..start();
    }
  }

  void _tick(Timer _) {
    step = (_watch.elapsedMicroseconds / Duration.microsecondsPerSecond).clamp(
      0,
      _maxStep,
    );
    _watch.reset();
    time += step;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
