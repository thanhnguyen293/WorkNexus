import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../painting/holiday_rail_painter.dart';
import '../providers/holiday_providers.dart';

/// Puts the current holiday's spray in the bottom corner of the navigation
/// rail, behind [child] so the buttons stay clear; only [child] on an ordinary
/// day.
class HolidayRailDecoration extends ConsumerWidget {
  const HolidayRailDecoration({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(holidayShowProvider);
    return Stack(
      // The rail lays its buttons out to the width it is given.
      fit: StackFit.passthrough,
      children: [
        if (show != null)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: HolidayRailPainter(
                    holiday: show.holiday,
                    clock: show.moves(context)
                        ? ref.watch(holidayClockProvider)
                        : null,
                  ),
                ),
              ),
            ),
          ),
        // Keyed: the rail keeps its state as the decoration comes and goes.
        KeyedSubtree(key: const ValueKey('rail'), child: child),
      ],
    );
  }
}
