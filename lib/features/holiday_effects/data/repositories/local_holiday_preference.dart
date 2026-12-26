import '../../../../core/database/app_settings_kv_store.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/holiday_settings.dart';
import '../../domain/repositories/holiday_preference.dart';

/// [HolidayPreference] in the local `app_settings_kv` table.
class LocalHolidayPreference implements HolidayPreference {
  const LocalHolidayPreference(this._store);

  static const _choiceKey = 'holiday_effects.choice';
  static const _animatedKey = 'holiday_effects.animated';
  static const _fullKey = 'holiday_effects.full';

  final AppSettingsKvStore _store;

  @override
  Future<Result<HolidaySettings>> load() async {
    try {
      final choice = await _store.read(_choiceKey);
      return Ok(
        HolidaySettings(
          choice:
              HolidayChoice.values.asNameMap()[choice] ?? HolidayChoice.auto,
          animated: await _store.read(_animatedKey) == 'true',
          full: await _store.read(_fullKey) == 'true',
        ),
      );
    } on Object catch (e) {
      return Err(
        StorageFailure('Could not read the holiday effects', cause: e),
      );
    }
  }

  @override
  Future<Result<void>> save(HolidaySettings settings) async {
    try {
      await _store.write(_choiceKey, settings.choice.name);
      await _store.write(_animatedKey, '${settings.animated}');
      await _store.write(_fullKey, '${settings.full}');
      return const Ok(null);
    } on Object catch (e) {
      return Err(
        StorageFailure('Could not save the holiday effects', cause: e),
      );
    }
  }
}
