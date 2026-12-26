import '../../../../core/error/result.dart';
import '../entities/holiday_settings.dart';

/// Keeps the user's [HolidaySettings] on this device.
abstract interface class HolidayPreference {
  Future<Result<HolidaySettings>> load();

  Future<Result<void>> save(HolidaySettings settings);
}
