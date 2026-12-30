import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/covered_stickers.dart';
import '../../domain/usecases/is_covered_sticker.dart';
import 'chat_providers.dart';

/// Tells the stickers that stay covered until they are clicked.
final coveredStickerTestProvider = Provider<IsCoveredSticker>(
  (ref) => IsCoveredSticker(ref.watch(coveredStickerNamesProvider)),
);

/// The covered stickers of a chat the user has uncovered, by message gid.
/// Kept while the chat is open (its message list listens), not per widget:
/// scrolling away would cover them again. Reopening the chat covers them all.
class UncoveredStickers extends Notifier<Set<String>> {
  UncoveredStickers(this.thread);

  final ChatThreadKey thread;

  @override
  Set<String> build() => const {};

  void toggle(String gid) => state = state.contains(gid)
      ? {
          for (final other in state)
            if (other != gid) other,
        }
      : {...state, gid};
}

final uncoveredStickersProvider = NotifierProvider.autoDispose
    .family<UncoveredStickers, Set<String>, ChatThreadKey>(
      UncoveredStickers.new,
    );
