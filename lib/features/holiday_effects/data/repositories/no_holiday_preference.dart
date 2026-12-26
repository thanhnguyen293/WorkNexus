import '../../../../core/error/result.dart';
import '../../domain/entities/holiday_settings.dart';
import '../../domain/repositories/holiday_preference.dart';

/// Holiday effects off, whatever the date. What tests of the app run with.
class NoHolidayPreference implements HolidayPreference {
  const NoHolidayPreference();

  @override
  Future<Result<HolidaySettings>> load() async =>
      const Ok(HolidaySettings(choice: HolidayChoice.off));

  @override
  Future<Result<void>> save(HolidaySettings settings) async => const Ok(null);
}
