import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/celebration_overlay.dart';
import '../../features/holiday_effects/presentation/providers/holiday_providers.dart';
import '../../features/holiday_effects/presentation/widgets/holiday_overlay.dart';

/// What plays over the whole app: a holiday's drifting pieces and, for a
/// celebration, the holiday's own burst or else the fireworks.
class AppEffects extends ConsumerWidget {
  const AppEffects({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holiday = ref.watch(holidayShowProvider)?.moves(context) ?? false;
    return CelebrationOverlay(
      fireworks: !holiday,
      child: HolidayOverlay(child: child),
    );
  }
}
