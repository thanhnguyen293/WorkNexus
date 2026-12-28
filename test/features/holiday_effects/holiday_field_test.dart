import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:work_nexus/features/holiday_effects/domain/entities/holiday.dart';
import 'package:work_nexus/features/holiday_effects/presentation/painting/holiday_field.dart';
import 'package:work_nexus/features/holiday_effects/presentation/painting/holiday_scene.dart';

void main() {
  HolidayField field(Holiday holiday, {bool full = true}) =>
      HolidayField(HolidayScene.of(holiday), full: full, random: Random(1))
        ..resize(const Size(1200, 700));

  void run(HolidayField field, double seconds) {
    for (var t = 0.0; t < seconds; t += 1 / 30) {
      field.step(1 / 30);
    }
  }

  for (final holiday in Holiday.values) {
    test('${holiday.name}: a piece comes in clear and only fades', () {
      final f = field(holiday);
      run(f, 60);
      f.step(1);
      final p = f.drifting.last;
      expect(f.presence(p), greaterThan(0.5));

      var before = f.presence(p);
      var middle = 1.0;
      for (var i = 0; i < 2000 && f.drifting.contains(p); i++) {
        f.step(1 / 30);
        final now = f.presence(p);
        expect(now, lessThanOrEqualTo(before));
        before = now;
        final halfway = f.scene.drift == HolidayDrift.across
            ? (p.at.dx - 600).abs() < 10
            : (p.at.dy - 350).abs() < 10;
        if (halfway) middle = now;
      }
      expect(f.drifting, isNot(contains(p)));
      expect(middle, lessThan(0.15));
      expect(before, lessThan(0.15));
    });

    test('${holiday.name}: pieces keep coming but never pile up', () {
      final f = field(holiday);
      run(f, 120);
      final settled = f.drifting.length;
      expect(settled, greaterThan(0));
      run(f, 240);
      expect(f.drifting.length, lessThan(settled * 3 + 10));
      expect(f.drifting.length, lessThan(400));
    });

    test('${holiday.name}: a burst flies, then is gone', () {
      final f = field(holiday)..burst(const Offset(300, 300));
      expect(f.bursting, isNotEmpty);
      run(f, 2);
      expect(f.bursting, isEmpty);
    });
  }

  test('light drops fewer pieces than full', () {
    final light = field(Holiday.christmas, full: false);
    final full = field(Holiday.christmas);
    run(light, 30);
    run(full, 30);
    expect(light.drifting.length, lessThan(full.drifting.length));
  });

  test('snow gathers along the bottom, up to a limit', () {
    final f = field(Holiday.christmas);
    run(f, 600);
    expect(f.bank.reduce(max), inInclusiveRange(1, 7));
  });
}
