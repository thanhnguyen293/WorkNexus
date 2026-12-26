import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/entities/account.dart';
import '../../core/domain/value_objects/provider_type.dart';
import '../../core/navigation/navigation_providers.dart';
import '../../core/theme/app_borders.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/tools/tool_registry_provider.dart';
import '../../features/app_update/presentation/widgets/update_rail_button.dart';
import '../../features/holiday_effects/presentation/widgets/holiday_rail_decoration.dart';
import '../../features/mini_apps/presentation/widgets/mini_app_rail_section.dart';
import '../../features/notifications/presentation/widgets/notifications_rail_button.dart';
import 'rail_account_button.dart';
import 'rail_chat_button.dart';
import 'rail_section_buttons.dart';
import 'rail_settings_button.dart';
import 'rail_workspace_button.dart';

/// The 76px left navigation rail for the unified workspace shell (design §8, specs S3).
/// Features workspace and chat buttons (the chat with its unread badge),
/// per-account buttons with duplicate handling, notifications, update, and
/// Settings at the foot (accounts are connected from its Integrations page),
/// and Ctrl/Cmd+1…9 shortcuts.
class AppNavRail extends ConsumerStatefulWidget {
  const AppNavRail({super.key});

  /// The rail's fixed width (76px).
  static double widthOf(BuildContext context) => context.sizes.railWidth;

  @override
  ConsumerState<AppNavRail> createState() => _AppNavRailState();
}

class _AppNavRailState extends ConsumerState<AppNavRail> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleGlobalKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
    super.dispose();
  }

  bool _handleGlobalKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final isMetaOrControl =
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isControlPressed;
    if (!isMetaOrControl) return false;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.digit1) {
      ref
          .read(appNavProvider.notifier)
          .selectWorkspaceSection(WorkspaceSection.overview);
      return true;
    }

    final digitIndex = switch (key) {
      LogicalKeyboardKey.digit2 => 0,
      LogicalKeyboardKey.digit3 => 1,
      LogicalKeyboardKey.digit4 => 2,
      LogicalKeyboardKey.digit5 => 3,
      LogicalKeyboardKey.digit6 => 4,
      LogicalKeyboardKey.digit7 => 5,
      LogicalKeyboardKey.digit8 => 6,
      LogicalKeyboardKey.digit9 => 7,
      _ => -1,
    };

    if (digitIndex < 0) return false;

    final sorted = _railAccounts(ref.read(sortedActiveAccountsProvider));

    if (digitIndex < sorted.length) {
      final account = sorted[digitIndex];
      final registry = ref.read(toolRegistryProvider);
      final module = registry[account.providerType];
      if (module != null) {
        ref
            .read(appNavProvider.notifier)
            .selectAccount(account.id, module: module);
        return true;
      }
    }

    return false;
  }

  /// The accounts that get a rail button of their own.
  List<Account> _railAccounts(List<Account> accounts) {
    final registry = ref.read(toolRegistryProvider);
    return [
      for (final a in accounts)
        if (registry[a.providerType]?.sectionsOnRail != true) a,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.spacing;
    final nav = ref.watch(appNavProvider);
    final registry = ref.watch(toolRegistryProvider);
    // A tool whose sections sit on the rail has no account buttons.
    final sorted = _railAccounts(ref.watch(sortedActiveAccountsProvider));
    final miniAppOnScreen = ref.watch(miniAppOnScreenProvider);

    final providerCounts = <ProviderType, int>{};
    for (final a in sorted) {
      providerCounts[a.providerType] =
          (providerCounts[a.providerType] ?? 0) + 1;
    }

    return Container(
      width: context.sizes.railWidth,
      decoration: BoxDecoration(
        color: c.titleBar,
        border: Border(right: context.hairlineSide),
      ),
      child: HolidayRailDecoration(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: s.md),
          child: LayoutBuilder(
            builder: (context, rail) => Column(
              children: [
                const RailWorkspaceButton(),
                const RailChatButton(),
                const RailSectionButtons(),
                Divider(
                  height: s.lg,
                  indent: s.md,
                  endIndent: s.md,
                  color: c.border,
                ),
                // The accounts take what they need (up to half the rail, then
                // they scroll); the mini apps fill the rest. Not two flex
                // children: a flex split gives each its share even when the
                // accounts need less.
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: rail.maxHeight / 2),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: sorted.length,
                    itemBuilder: (context, i) {
                      final account = sorted[i];
                      final isSelected =
                          !miniAppOnScreen &&
                          switch (nav.rail) {
                            AccountTarget(:final accountId) =>
                              accountId == account.id,
                            WorkspaceTarget() ||
                            ChatTarget() ||
                            SettingsTarget() => false,
                          };
                      final hasDuplicate =
                          (providerCounts[account.providerType] ?? 0) > 1;
                      final module = registry[account.providerType];

                      return RailAccountButton(
                        account: account,
                        isSelected: isSelected,
                        hasDuplicateProvider: hasDuplicate,
                        onTap: () {
                          if (module != null) {
                            ref
                                .read(appNavProvider.notifier)
                                .selectAccount(account.id, module: module);
                          }
                        },
                      );
                    },
                  ),
                ),
                Divider(
                  height: s.md,
                  indent: s.md,
                  endIndent: s.md,
                  color: c.border,
                ),
                const MiniAppRailSection(),
                Divider(
                  height: s.md,
                  indent: s.md,
                  endIndent: s.md,
                  color: c.border,
                ),
                const NotificationsRailButton(),
                const UpdateRailButton(),
                const RailSettingsButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
