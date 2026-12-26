import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:work_nexus/app/shell/app_effects.dart';
import 'package:work_nexus/core/error/result.dart';
import 'package:work_nexus/core/theme/app_palette.dart';
import 'package:work_nexus/core/theme/app_theme.dart';
import 'package:work_nexus/core/widgets/celebration_overlay.dart';
import 'package:work_nexus/core/widgets/fireworks_painter.dart';
import 'package:work_nexus/features/holiday_effects/domain/entities/holiday_settings.dart';
import 'package:work_nexus/features/holiday_effects/domain/repositories/holiday_preference.dart';
import 'package:work_nexus/features/holiday_effects/presentation/painting/holiday_decoration_painter.dart';
import 'package:work_nexus/features/holiday_effects/presentation/painting/holiday_field_painter.dart';
import 'package:work_nexus/features/holiday_effects/presentation/painting/holiday_rail_painter.dart';
import 'package:work_nexus/features/holiday_effects/presentation/providers/holiday_providers.dart';
import 'package:work_nexus/features/holiday_effects/presentation/widgets/holiday_quick_settings.dart';
import 'package:work_nexus/features/holiday_effects/presentation/widgets/holiday_rail_decoration.dart';
import 'package:work_nexus/features/holiday_effects/presentation/widgets/holiday_title_decoration.dart';
import 'package:work_nexus/l10n/app_localizations.dart';

class _MockPreference extends Mock implements HolidayPreference {}

Finder _painted<T extends CustomPainter>() =>
    find.byWidgetPredicate((w) => w is CustomPaint && w.painter is T);

void main() {
  setUpAll(() => registerFallbackValue(const HolidaySettings()));

  late _MockPreference preference;
  var taps = 0;

  Future<ProviderContainer> pump(
    WidgetTester tester,
    HolidaySettings settings, {
    DateTime? today,
    bool reduceMotion = false,
  }) async {
    taps = 0;
    preference = _MockPreference();
    when(() => preference.load()).thenAnswer((_) async => Ok(settings));
    when(() => preference.save(any())).thenAnswer((_) async => const Ok(null));
    final container = ProviderContainer(
      overrides: [
        holidayPreferenceProvider.overrideWithValue(preference),
        holidayTodayProvider.overrideWithValue(today ?? DateTime(2027, 6, 15)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppL10n.localizationsDelegates,
          supportedLocales: AppL10n.supportedLocales,
          theme: buildAppTheme(
            variant: AppThemeVariant.light,
            surface: SurfaceStyle.outline,
            density: AppDensity.comfortable,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reduceMotion),
            child: AppEffects(child: child ?? const SizedBox.shrink()),
          ),
          home: Scaffold(
            body: Column(
              children: [
                const SizedBox(height: 52, child: HolidayTitleDecoration()),
                HolidayRailDecoration(
                  child: TextButton(
                    onPressed: () => taps++,
                    child: const Text('tap'),
                  ),
                ),
                const HolidayQuickSettings(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return container;
  }

  testWidgets('an ordinary day shows nothing and keeps no clock running', (
    tester,
  ) async {
    final container = await pump(tester, const HolidaySettings());
    expect(_painted<HolidayFieldPainter>(), findsNothing);
    expect(_painted<HolidayDecorationPainter>(), findsNothing);
    expect(_painted<HolidayRailPainter>(), findsNothing);
    expect(container.read(holidayClockProvider).isRunning, isFalse);
  });

  for (final choice in HolidayChoice.values.where((c) => c.holiday != null)) {
    testWidgets('${choice.name} draws, and lets clicks through', (
      tester,
    ) async {
      final container = await pump(
        tester,
        HolidaySettings(choice: choice, animated: true, full: true),
      );
      expect(_painted<HolidayFieldPainter>(), findsOneWidget);
      expect(_painted<HolidayDecorationPainter>(), findsOneWidget);
      expect(_painted<HolidayRailPainter>(), findsOneWidget);
      await tester.tap(find.text('tap'));
      expect(taps, 1);

      // The holiday's burst takes the place of the fireworks.
      container.read(celebrationProvider.notifier).celebrate();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(_painted<FireworksPainter>(), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the clock stops while the window is not in use', (tester) async {
    final container = await pump(
      tester,
      const HolidaySettings(choice: HolidayChoice.tet, animated: true),
    );
    final clock = container.read(holidayClockProvider);
    expect(clock.isRunning, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(clock.isRunning, isFalse);

    // A bug fixed meanwhile does not go off on return.
    container.read(celebrationProvider.notifier).celebrate();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(clock.isRunning, isTrue);
    final painter =
        tester.widget<CustomPaint>(_painted<HolidayFieldPainter>()).painter!
            as HolidayFieldPainter;
    expect(painter.field.bursting, isEmpty);
  });

  testWidgets('by default only still decorations show', (tester) async {
    final container = await pump(
      tester,
      const HolidaySettings(choice: HolidayChoice.christmas),
    );
    expect(_painted<HolidayDecorationPainter>(), findsOneWidget);
    expect(_painted<HolidayRailPainter>(), findsOneWidget);
    expect(_painted<HolidayFieldPainter>(), findsNothing);
    expect(container.read(holidayClockProvider).isRunning, isFalse);
    expect(find.text('Amount'), findsNothing);
  });

  testWidgets('switching animation off stops it at once and is saved', (
    tester,
  ) async {
    const moving = HolidaySettings(
      choice: HolidayChoice.christmas,
      animated: true,
    );
    final container = await pump(tester, moving);
    expect(container.read(holidayClockProvider).isRunning, isTrue);
    await tester.tap(find.text('Animation'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_painted<HolidayFieldPainter>(), findsNothing);
    expect(container.read(holidayClockProvider).isRunning, isFalse);
    verify(() => preference.save(moving.copyWith(animated: false))).called(1);
  });

  testWidgets('with reduced motion the calendar only decorates, still', (
    tester,
  ) async {
    final container = await pump(
      tester,
      const HolidaySettings(animated: true),
      today: DateTime(2026, 12, 24),
      reduceMotion: true,
    );
    expect(_painted<HolidayDecorationPainter>(), findsOneWidget);
    expect(_painted<HolidayFieldPainter>(), findsNothing);
    expect(container.read(holidayClockProvider).isRunning, isFalse);
    expect(find.textContaining('less motion'), findsOneWidget);
  });

  testWidgets('with reduced motion a holiday picked by hand still moves', (
    tester,
  ) async {
    await pump(
      tester,
      const HolidaySettings(choice: HolidayChoice.christmas, animated: true),
      reduceMotion: true,
    );
    expect(_painted<HolidayFieldPainter>(), findsOneWidget);
  });

  testWidgets('picking Off in settings clears the effects and is saved', (
    tester,
  ) async {
    final container = await pump(
      tester,
      const HolidaySettings(choice: HolidayChoice.halloween, animated: true),
    );
    await tester.tap(find.text('Halloween'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Off').last);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_painted<HolidayFieldPainter>(), findsNothing);
    expect(container.read(holidayClockProvider).isRunning, isFalse);
    verify(
      () => preference.save(
        const HolidaySettings(choice: HolidayChoice.off, animated: true),
      ),
    ).called(1);
  });
}
