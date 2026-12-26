import '../entities/holiday.dart';
import '../entities/holiday_settings.dart';

/// The holiday to dress up for on a given day, or null for none.
class FindHoliday {
  const FindHoliday();

  Holiday? call(HolidayChoice choice, DateTime now) => switch (choice) {
    HolidayChoice.off => null,
    HolidayChoice.auto => _onCalendar(now),
    _ => choice.holiday,
  };

  Holiday? _onCalendar(DateTime now) {
    // UTC, so a day is always 24 hours when counting from one to another.
    final day = DateTime.utc(now.year, now.month, now.day);
    bool within((int, int) from, (int, int) to) =>
        !day.isBefore(DateTime.utc(now.year, from.$1, from.$2)) &&
        !day.isAfter(DateTime.utc(now.year, to.$1, to.$2));

    final lunar = _lunarDays[now.year];
    if (lunar != null) {
      final (:kitchenGods, :tet, :midAutumn) = lunar;
      // To the fifth of the first month. Ahead of Valentine's Day, which can
      // fall inside it.
      if (within(kitchenGods, (tet.$1, tet.$2 + 4))) return Holiday.tet;
      if (within((midAutumn.$1, midAutumn.$2 - 5), midAutumn)) {
        return Holiday.midAutumn;
      }
    }
    if (within((12, 31), (12, 31)) || within((1, 1), (1, 2))) {
      return Holiday.newYear;
    }
    if (within((2, 13), (2, 14))) return Holiday.valentine;
    if (within((10, 25), (10, 31))) return Holiday.halloween;
    if (within((12, 18), (12, 26))) return Holiday.christmas;
    return null;
  }
}

/// The lunar days as (month, day) of the solar year, in Vietnam's time zone:
/// the 23rd of the last month, the new year's first day, the full moon of the
/// eighth month. Computed with Hồ Ngọc Đức's algorithm; past the last year
/// these two holidays only show when picked by hand.
const _lunarDays =
    <int, ({(int, int) kitchenGods, (int, int) tet, (int, int) midAutumn})>{
      2026: (kitchenGods: (2, 10), tet: (2, 17), midAutumn: (9, 25)),
      2027: (kitchenGods: (1, 30), tet: (2, 6), midAutumn: (9, 15)),
      2028: (kitchenGods: (1, 19), tet: (1, 26), midAutumn: (10, 3)),
      2029: (kitchenGods: (2, 6), tet: (2, 13), midAutumn: (9, 22)),
      2030: (kitchenGods: (1, 26), tet: (2, 2), midAutumn: (9, 12)),
      2031: (kitchenGods: (1, 16), tet: (1, 23), midAutumn: (10, 1)),
      2032: (kitchenGods: (2, 4), tet: (2, 11), midAutumn: (9, 19)),
      2033: (kitchenGods: (1, 23), tet: (1, 31), midAutumn: (9, 8)),
      2034: (kitchenGods: (2, 11), tet: (2, 19), midAutumn: (9, 26)),
      2035: (kitchenGods: (1, 31), tet: (2, 8), midAutumn: (9, 16)),
      2036: (kitchenGods: (1, 20), tet: (1, 28), midAutumn: (10, 4)),
      2037: (kitchenGods: (2, 7), tet: (2, 15), midAutumn: (9, 24)),
      2038: (kitchenGods: (1, 27), tet: (2, 4), midAutumn: (9, 13)),
      2039: (kitchenGods: (1, 17), tet: (1, 24), midAutumn: (10, 2)),
      2040: (kitchenGods: (2, 5), tet: (2, 12), midAutumn: (9, 20)),
      2041: (kitchenGods: (1, 25), tet: (2, 1), midAutumn: (9, 9)),
      2042: (kitchenGods: (1, 14), tet: (1, 22), midAutumn: (9, 28)),
      2043: (kitchenGods: (2, 2), tet: (2, 10), midAutumn: (9, 17)),
      2044: (kitchenGods: (1, 22), tet: (1, 30), midAutumn: (10, 5)),
      2045: (kitchenGods: (2, 9), tet: (2, 17), midAutumn: (9, 25)),
      2046: (kitchenGods: (1, 29), tet: (2, 6), midAutumn: (9, 15)),
      2047: (kitchenGods: (1, 18), tet: (1, 26), midAutumn: (10, 4)),
      2048: (kitchenGods: (2, 6), tet: (2, 14), midAutumn: (9, 22)),
      2049: (kitchenGods: (1, 26), tet: (2, 2), midAutumn: (9, 11)),
      2050: (kitchenGods: (1, 16), tet: (1, 23), midAutumn: (9, 30)),
    };
