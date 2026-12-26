import 'package:injectable/injectable.dart';

import '../../core/database/app_settings_kv_store.dart';
import '../../core/database/database.dart';
import '../../features/holiday_effects/data/repositories/local_holiday_preference.dart';
import '../../features/holiday_effects/data/repositories/no_holiday_preference.dart';
import '../../features/holiday_effects/domain/repositories/holiday_preference.dart';

/// Wiring for the holiday effects, kept out of the main composition root
/// (`service_locator.dart`) so that file stays within its size budget.
@module
abstract class HolidayEffectsModule {
  @prod
  @lazySingleton
  HolidayPreference holidayPreference(AppDatabase db) =>
      LocalHolidayPreference(AppSettingsKvStore(db));

  /// Off in tests: the effects never stop moving, so a test that settles
  /// would hang on whichever days are a holiday.
  @test
  @lazySingleton
  HolidayPreference get testHolidayPreference => const NoHolidayPreference();
}
