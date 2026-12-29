import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/value_objects/provider_type.dart';
import 'navigation_providers.dart';

/// The account last opened for each tool, so a rail place of a tool whose
/// sections sit on the rail (`ToolModule.sectionsOnRail`) reopens it. Kept
/// for the session; the first account of the tool is the fallback.
class RailAccountMemory extends Notifier<Map<ProviderType, String>> {
  @override
  Map<ProviderType, String> build() {
    void remember() => state = _withShown(state);
    ref
      ..listen(appNavProvider.select((s) => s.rail), (_, _) => remember())
      // The app may start on an account, before the accounts are loaded.
      ..listen(sortedActiveAccountsProvider, (_, _) => remember());
    return _withShown(const {});
  }

  /// [memory] with the account on screen, if any, as its tool's last.
  Map<ProviderType, String> _withShown(Map<ProviderType, String> memory) {
    if (ref.read(appNavProvider).rail case AccountTarget(:final accountId)) {
      final account = ref
          .read(sortedActiveAccountsProvider)
          .where((a) => a.id == accountId)
          .firstOrNull;
      if (account != null && memory[account.providerType] != accountId) {
        return {...memory, account.providerType: accountId};
      }
    }
    return memory;
  }
}

final railAccountMemoryProvider =
    NotifierProvider<RailAccountMemory, Map<ProviderType, String>>(
      RailAccountMemory.new,
    );
