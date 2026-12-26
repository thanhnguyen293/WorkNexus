import 'package:flutter_test/flutter_test.dart';
import 'package:work_nexus/features/holiday_effects/domain/entities/holiday.dart';
import 'package:work_nexus/features/holiday_effects/domain/entities/holiday_settings.dart';
import 'package:work_nexus/features/holiday_effects/domain/usecases/find_holiday.dart';

void main() {
  Holiday? on(int year, int month, int day) => const FindHoliday()(
    HolidayChoice.auto,
    DateTime(year, month, day, 23, 30),
  );

  test('each holiday starts and ends on its days', () {
    for (final (holiday, first, last) in [
      (Holiday.christmas, DateTime(2026, 12, 18), DateTime(2026, 12, 26)),
      (Holiday.newYear, DateTime(2026, 12, 31), DateTime(2027, 1, 2)),
      (Holiday.tet, DateTime(2027, 1, 30), DateTime(2027, 2, 10)),
      (Holiday.valentine, DateTime(2027, 2, 13), DateTime(2027, 2, 14)),
      (Holiday.midAutumn, DateTime(2027, 9, 10), DateTime(2027, 9, 15)),
      (Holiday.halloween, DateTime(2027, 10, 25), DateTime(2027, 10, 31)),
    ]) {
      Holiday? at(DateTime d) => on(d.year, d.month, d.day);
      expect(at(first), holiday);
      expect(at(last), holiday);
      expect(at(first.subtract(const Duration(days: 1))), isNot(holiday));
      expect(at(last.add(const Duration(days: 1))), isNot(holiday));
    }
  });

  test('windows that cross into another month hold', () {
    // Tết 31/1/2033, to 4/2; the full moon of 1/10/2031, from 26/9.
    expect(on(2033, 2, 4), Holiday.tet);
    expect(on(2033, 2, 5), isNull);
    expect(on(2031, 9, 26), Holiday.midAutumn);
    expect(on(2031, 9, 25), isNull);
  });

  test('Tết wins over a Valentine that falls inside it', () {
    expect(on(2029, 2, 14), Holiday.tet);
  });

  test('past the lunar table only the fixed days are known', () {
    expect(on(2051, 2, 14), Holiday.valentine);
    expect(on(2051, 2, 11), isNull);
  });

  test('a choice by hand ignores the date; off shows nothing', () {
    const find = FindHoliday();
    final ordinary = DateTime(2027, 6, 15);
    expect(find(HolidayChoice.auto, ordinary), isNull);
    expect(find(HolidayChoice.tet, ordinary), Holiday.tet);
    expect(find(HolidayChoice.off, DateTime(2026, 12, 24)), isNull);
  });
}
