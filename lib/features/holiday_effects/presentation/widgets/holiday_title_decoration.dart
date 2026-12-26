import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../painting/holiday_decoration_painter.dart';
import '../providers/holiday_providers.dart';

/// The current holiday's decoration, filling the free stretch of the title
/// bar it is put in; empty on an ordinary day. Never takes the pointer, so
/// the window still drags by it.
class HolidayTitleDecoration extends ConsumerWidget {
  const HolidayTitleDecoration({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(holidayShowProvider);
    if (show == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: HolidayDecorationPainter(
            holiday: show.holiday,
            dark: Theme.of(context).brightness == Brightness.dark,
            clock: show.moves(context) ? ref.watch(holidayClockProvider) : null,
          ),
        ),
      ),
    );
  }
}
