import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_dropdown.dart';
import '../../../../core/widgets/app_snack.dart';
import '../../../../core/widgets/quick_settings_parts.dart';
import '../../../../core/widgets/quick_settings_segmented.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/holiday_settings.dart';
import '../providers/holiday_providers.dart';

/// "Holiday effects" in Quick Settings: follow the calendar, none, or one
/// holiday whatever the date, whether it moves, and how much of it.
class HolidayQuickSettings extends ConsumerWidget {
  const HolidayQuickSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final settings =
        ref.watch(holidaySettingsProvider).value ?? const HolidaySettings();
    final controller = ref.read(holidaySettingsProvider.notifier);

    Future<void> save(Future<Result<void>> saving) async {
      final failure = (await saving).failureOrNull;
      if (failure == null || !context.mounted) return;
      showAppSnack(context, l.actionFailed(failure.message), isError: true);
    }

    return QuickSettingsSection(
      title: l.holidayEffects,
      children: [
        QuickSettingsField(
          label: l.holidayEffectsHoliday,
          control: AppDropdown<HolidayChoice>(
            value: settings.choice,
            values: HolidayChoice.values,
            labelOf: (choice) => switch (choice) {
              HolidayChoice.auto => l.holidayEffectsAuto,
              HolidayChoice.off => l.holidayEffectsOff,
              HolidayChoice.christmas => l.holidayChristmas,
              HolidayChoice.newYear => l.holidayNewYear,
              HolidayChoice.tet => l.holidayTet,
              HolidayChoice.valentine => l.holidayValentine,
              HolidayChoice.midAutumn => l.holidayMidAutumn,
              HolidayChoice.halloween => l.holidayHalloween,
            },
            onChanged: (choice) => save(controller.setChoice(choice)),
          ),
        ),
        if (settings.choice != HolidayChoice.off)
          QuickSettingsSwitchField(
            label: l.holidayEffectsAnimation,
            hint: l.holidayEffectsAnimationHint,
            value: settings.animated,
            onChanged: (animated) => save(controller.setAnimated(animated)),
          ),
        if (settings.choice != HolidayChoice.off && settings.animated)
          QuickSettingsField(
            label: l.holidayEffectsAmount,
            control: QuickSettingsSegmented<bool>(
              value: settings.full,
              options: {
                false: l.holidayEffectsLight,
                true: l.holidayEffectsFull,
              },
              onChanged: (full) => save(controller.setFull(full)),
            ),
          ),
        if (settings.choice == HolidayChoice.auto &&
            settings.animated &&
            AppMotion.reduced(context))
          Padding(
            padding: EdgeInsets.all(context.spacing.xl),
            child: Text(
              l.holidayEffectsReducedMotion,
              style: context.typography.caption.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
