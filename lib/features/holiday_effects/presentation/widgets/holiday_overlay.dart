import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/celebration_overlay.dart';
import '../painting/holiday_clock.dart';
import '../painting/holiday_field.dart';
import '../painting/holiday_field_painter.dart';
import '../painting/holiday_scene.dart';
import '../providers/holiday_providers.dart';

/// Lets the current holiday's pieces drift over [child], and has a
/// celebration (a fixed bug) throw out the holiday's burst from where the
/// user last clicked. Never takes the pointer. Everything stops while the
/// window is not in use.
class HolidayOverlay extends ConsumerStatefulWidget {
  const HolidayOverlay({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HolidayOverlay> createState() => _HolidayOverlayState();
}

class _HolidayOverlayState extends ConsumerState<HolidayOverlay> {
  late final HolidayClock _clock = ref.read(holidayClockProvider);
  late final AppLifecycleListener _lifecycle;
  HolidayShow? _show;
  HolidayField? _field;
  Offset? _lastClick;
  bool _inUse = true;

  @override
  void initState() {
    super.initState();
    final now = WidgetsBinding.instance.lifecycleState;
    _inUse = now == null || now == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _inUse = state == AppLifecycleState.resumed;
        _runClock();
      },
    );
    _clock.addListener(_onTick);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _clock
      ..removeListener(_onTick)
      ..run(running: false);
    super.dispose();
  }

  void _onTick() {
    final field = _field;
    if (field == null) return;
    final wasBursting = field.bursting.isNotEmpty;
    field.step(_clock.step);
    if (wasBursting && field.bursting.isEmpty) _runClock();
  }

  void _runClock() {
    final field = _field;
    _clock.run(
      running: field != null && _inUse,
      fast: field != null && field.bursting.isNotEmpty,
    );
  }

  void _celebrate() {
    final field = _field;
    // Unused, the clock is stopped: a burst would wait and go off on return.
    if (field == null || !_inUse) return;
    field.burst(_lastClick ?? field.size.center(Offset.zero));
    _runClock();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(celebrationProvider, (_, _) => _celebrate());
    final show = ref.watch(holidayShowProvider);
    final moving = show != null && show.moves(context) ? show : null;
    if (moving != _show) {
      _show = moving;
      _field = moving == null
          ? null
          : HolidayField(HolidayScene.of(moving.holiday), full: moving.full);
      _runClock();
    }
    final field = _field?..resize(MediaQuery.sizeOf(context));
    return Listener(
      onPointerDown: (event) => _lastClick = event.localPosition,
      child: Stack(
        children: [
          widget.child,
          if (field != null)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: HolidayFieldPainter(
                      field: field,
                      clock: _clock,
                      dark: Theme.of(context).brightness == Brightness.dark,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
