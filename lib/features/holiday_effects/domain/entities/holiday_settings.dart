import 'package:freezed_annotation/freezed_annotation.dart';

import 'holiday.dart';

part 'holiday_settings.freezed.dart';

/// Which holiday's effects show: the calendar's, none, or one picked by hand
/// (shown whatever the date).
enum HolidayChoice {
  auto(null),
  off(null),
  christmas(Holiday.christmas),
  newYear(Holiday.newYear),
  tet(Holiday.tet),
  valentine(Holiday.valentine),
  midAutumn(Holiday.midAutumn),
  halloween(Holiday.halloween);

  const HolidayChoice(this.holiday);

  /// The holiday picked by hand; null for [auto] and [off].
  final Holiday? holiday;
}

/// The user's holiday-effect settings, kept on this device.
@freezed
abstract class HolidaySettings with _$HolidaySettings {
  const factory HolidaySettings({
    @Default(HolidayChoice.auto) HolidayChoice choice,

    /// Whether anything moves. Off until asked for: only the still
    /// decorations of the title bar and the rail show.
    @Default(false) bool animated,

    /// More falling pieces; off, only a few drift by.
    @Default(false) bool full,
  }) = _HolidaySettings;
}
