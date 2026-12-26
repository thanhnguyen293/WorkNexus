import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/locator.dart';
import '../../../../core/error/result.dart';
import '../../../../core/platform/app_resume.dart';
import '../../../../core/theme/app_motion.dart';
import '../../domain/entities/holiday.dart';
import '../../domain/entities/holiday_settings.dart';
import '../../domain/repositories/holiday_preference.dart';
import '../../domain/usecases/find_holiday.dart';
import '../painting/holiday_clock.dart';

final holidayPreferenceProvider = Provider<HolidayPreference>(
  (ref) => getIt<HolidayPreference>(),
);

/// The user's holiday-effect settings. Kept for the app's lifetime.
class HolidaySettingsController extends AsyncNotifier<HolidaySettings> {
  @override
  Future<HolidaySettings> build() async =>
      // Unreadable, the effects follow the calendar as they do by default.
      (await ref.read(holidayPreferenceProvider).load()).valueOrNull ??
      const HolidaySettings();

  Future<Result<void>> setChoice(HolidayChoice choice) =>
      _set(_current.copyWith(choice: choice));

  Future<Result<void>> setAnimated(bool animated) =>
      _set(_current.copyWith(animated: animated));

  Future<Result<void>> setFull(bool full) =>
      _set(_current.copyWith(full: full));

  HolidaySettings get _current => state.value ?? const HolidaySettings();

  /// Applies at once, then saves. A failed save keeps the choice for this run
  /// and is returned for the caller to report.
  Future<Result<void>> _set(HolidaySettings next) {
    state = AsyncData(next);
    return ref.read(holidayPreferenceProvider).save(next);
  }
}

final holidaySettingsProvider =
    AsyncNotifierProvider<HolidaySettingsController, HolidaySettings>(
      HolidaySettingsController.new,
      // Settings that cannot be read now won't be on a second try.
      retry: (_, _) => null,
    );

/// Today, looked up again each time the user comes back to the app, so one
/// left open for days still changes with the calendar.
final holidayTodayProvider = Provider<DateTime>((ref) {
  ref.watch(appResumeProvider);
  return DateTime.now();
});

/// What to show now: the holiday, whether it may move, how much of it, and
/// whether the user picked it by hand.
typedef HolidayShow = ({
  Holiday holiday,
  bool animated,
  bool full,
  bool picked,
});

/// Null while the settings load, and on an ordinary day.
final holidayShowProvider = Provider<HolidayShow?>((ref) {
  final settings = ref.watch(holidaySettingsProvider).value;
  if (settings == null) return null;
  final holiday = const FindHoliday()(
    settings.choice,
    ref.watch(holidayTodayProvider),
  );
  if (holiday == null) return null;
  return (
    holiday: holiday,
    animated: settings.animated,
    full: settings.full,
    picked: settings.choice.holiday != null,
  );
});

/// The one clock every holiday drawing moves to.
final holidayClockProvider = Provider<HolidayClock>((ref) {
  final clock = HolidayClock();
  ref.onDispose(clock.dispose);
  return clock;
});

extension HolidayShowMotion on HolidayShow {
  /// Never with animation switched off. Following the calendar, the effects
  /// also keep still for a system that asks for less motion; a holiday picked
  /// by hand is a request to see it move.
  bool moves(BuildContext context) =>
      animated && (picked || !AppMotion.reduced(context));
}
