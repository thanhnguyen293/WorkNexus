import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_nexus/core/database/app_settings_kv_store.dart';
import 'package:work_nexus/core/database/database.dart';
import 'package:work_nexus/features/holiday_effects/data/repositories/local_holiday_preference.dart';
import 'package:work_nexus/features/holiday_effects/domain/entities/holiday_settings.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('follows the calendar, without moving, until told otherwise', () async {
    final preference = LocalHolidayPreference(AppSettingsKvStore(db));
    expect((await preference.load()).valueOrNull, const HolidaySettings());
  });

  test('keeps what was chosen', () async {
    const chosen = HolidaySettings(
      choice: HolidayChoice.tet,
      animated: true,
      full: true,
    );
    await LocalHolidayPreference(AppSettingsKvStore(db)).save(chosen);
    final again = LocalHolidayPreference(AppSettingsKvStore(db));
    expect((await again.load()).valueOrNull, chosen);
  });
}
