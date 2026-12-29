import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/providers.dart';
import '../../core/navigation/navigation_providers.dart';
import '../../core/navigation/saved_place.dart';
import '../../core/settings/app_settings.dart';
import '../../features/chat/presentation/providers/chat_providers.dart';

/// Where the user is now, as [SavedPlace] keeps it.
final _placeProvider = Provider<String>((ref) {
  final chatAccount = ref.watch(selectedChatAccountIdProvider);
  return SavedPlace(
    nav: ref.watch(appNavProvider),
    workspaceId: ref.watch(activeWorkspaceIdProvider),
    chatAccountId: chatAccount,
    chatGid: chatAccount == null
        ? null
        : ref.watch(selectedChatGidProvider(chatAccount)),
  ).encode();
});

/// Keeps where the user is on every move, rather than as the app closes: a
/// crash or a forced quit gives no time to.
final placeKeeperProvider = Provider<void>((ref) {
  // Until the accounts load the chat has none, which would write over the
  // one kept.
  ref.listen(_placeProvider, (_, place) {
    if (!ref.read(accountsProvider).hasValue) return;
    ref
        .read(appSettingsProvider.notifier)
        .setViewMode(SavedPlace.settingsKey, place);
  });
});

/// Keeps [placeKeeperProvider] alive from a part of the shell that is always
/// mounted.
class PlaceKeeper extends ConsumerStatefulWidget {
  const PlaceKeeper({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PlaceKeeper> createState() => _PlaceKeeperState();
}

class _PlaceKeeperState extends ConsumerState<PlaceKeeper> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(placeKeeperProvider, (_, _) {});
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
