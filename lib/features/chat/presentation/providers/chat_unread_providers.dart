import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/usecases/count_unread_chats.dart';
import '../../domain/usecases/find_first_unread.dart';
import 'chat_providers.dart';

/// How many of the listed chats have something unread, for the account the
/// list shows.
final chatUnreadChatsProvider = Provider.autoDispose<int>((ref) {
  final accountId = ref.watch(selectedChatAccountIdProvider);
  if (accountId == null) return 0;
  return const CountUnreadChats()(
    ref.watch(chatConversationsProvider(accountId)).asData?.value ?? const [],
  );
});

/// The first message that was unread when the chat opened (its gid), over
/// which the list draws "New messages"; null when there was none. Looked for
/// once and kept while the chat stays open.
class ChatFirstUnreadController extends Notifier<String?> {
  ChatFirstUnreadController(this.thread);

  final ChatThreadKey thread;

  @override
  String? build() => null;

  /// Finds where the [unread] messages start, once the newest page is stored.
  /// Read from the store: what the list shows may not have caught up yet.
  Future<void> find(int unread) async {
    if (unread <= 0) return;
    final messages = await ref
        .read(chatRepositoryProvider)
        .watchMessages(
          thread.accountId,
          thread.chatGid,
          reactions: ref.read(chatReactionsOnProvider),
        )
        .first;
    if (ref.mounted) state = const FindFirstUnread()(messages, unread);
  }
}

final chatFirstUnreadProvider = NotifierProvider.autoDispose
    .family<ChatFirstUnreadController, String?, ChatThreadKey>(
      ChatFirstUnreadController.new,
    );
