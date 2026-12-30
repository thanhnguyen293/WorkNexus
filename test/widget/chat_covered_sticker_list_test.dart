import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_nexus/core/di/covered_stickers.dart';
import 'package:work_nexus/core/error/result.dart';
import 'package:work_nexus/core/theme/app_palette.dart';
import 'package:work_nexus/core/theme/app_theme.dart';
import 'package:work_nexus/features/chat/domain/entities/chat_conversation.dart';
import 'package:work_nexus/features/chat/domain/entities/chat_message.dart';
import 'package:work_nexus/features/chat/domain/entities/chat_user.dart';
import 'package:work_nexus/features/chat/domain/entities/message_reaction.dart';
import 'package:work_nexus/features/chat/domain/repositories/chat_repository.dart';
import 'package:work_nexus/features/chat/domain/value_objects/chat_typing_signal.dart';
import 'package:work_nexus/features/chat/domain/value_objects/message_content.dart';
import 'package:work_nexus/features/chat/presentation/providers/chat_providers.dart';
import 'package:work_nexus/features/chat/presentation/widgets/chat_covered_sticker.dart';
import 'package:work_nexus/features/chat/presentation/widgets/message_list.dart';
import 'package:work_nexus/l10n/app_localizations.dart';

/// Serves one chat's messages from a stream the test pushes to.
class _Repo extends Fake implements ChatRepository {
  final messages = StreamController<List<ChatMessage>>.broadcast();

  @override
  Stream<List<ChatMessage>> watchMessages(
    String accountId,
    String chatGid, {
    int limit = 50,
    bool reactions = true,
  }) => messages.stream;

  @override
  Stream<List<ChatConversation>> watchConversations(String accountId) =>
      Stream.value(const []);

  @override
  Stream<List<ChatUser>> watchUsers(String accountId) => Stream.value([
    for (var id = 1; id <= 5; id++)
      ChatUser(accountId: 'acc', userId: id, account: 'u$id', realname: 'U$id'),
  ]);

  @override
  Stream<int?> watchSelfUserId(String a) => Stream.value(1);

  @override
  Stream<List<ChatMessage>> watchReplies(String a, String c) =>
      Stream.value(const []);

  @override
  Stream<Map<int, List<MessageReaction>>> watchReactions(String a, String c) =>
      Stream.value(const {});

  @override
  Stream<ChatTypingSignal> watchTyping(String accountId) =>
      const Stream.empty();

  @override
  Future<Result<int>> loadOlderMessages(
    String a,
    String chatGid, {
    int? beforeServerId,
    bool inWindow = false,
    int? pageSize,
  }) async => const Ok(0);

  @override
  Future<Result<int>> countOlderMessages(
    String a,
    String chatGid, {
    required DateTime before,
  }) async => const Ok(0);

  @override
  Future<Result<void>> markRead(String a, String chatGid) async =>
      const Ok(null);

  @override
  Future<Result<void>> fetchMessages(String a, String c, List<int> ids) async =>
      const Ok(null);
}

const _thread = (accountId: 'acc', chatGid: 'g1');

ChatMessage _message(int i, MessageContent content) => ChatMessage(
  accountId: 'acc',
  gid: 'm$i',
  serverId: i,
  chatGid: 'g1',
  senderId: 2,
  isMine: false,
  sentAt: DateTime(2026, 12, 30, 9, i),
  content: content,
);

/// A covered sticker in an open chat: shown until clicked again or until the
/// chat closes, not until it scrolls out of view.
void main() {
  testWidgets('stays shown when scrolled away and back; covered when the chat '
      'opens again', (tester) async {
    final repo = _Repo();
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final shown = [
      for (var i = 0; i < 49; i++)
        _message(i, MessageContent.text('Message number $i')),
      _message(
        49,
        const MessageContent.image(
          fileId: 7,
          name: 'secret.png',
          size: 1,
          time: 0,
        ),
      ),
    ];

    // Not pumpAndSettle: loading older messages keeps a spinner turning.
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> pump({required bool open}) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            chatRepositoryProvider.overrideWithValue(repo),
            chatReactionsOnProvider.overrideWithValue(false),
            coveredStickerNamesProvider.overrideWithValue(const {'secret.png'}),
            coveredStickerPictureProvider.overrideWithValue(
              'assets/hidden_stickers/thay_vo.png',
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppL10n.localizationsDelegates,
            supportedLocales: AppL10n.supportedLocales,
            theme: buildAppTheme(
              variant: AppThemeVariant.light,
              surface: SurfaceStyle.outline,
              density: AppDensity.comfortable,
            ),
            home: Scaffold(
              body: open
                  ? const MessageList(thread: _thread, showSenders: true)
                  : const SizedBox(),
            ),
          ),
        ),
      );
      if (open) repo.messages.add(shown);
      await settle();
    }

    final sticker = find.byType(ChatCoveredSticker);
    final hint = find.text('Click to view');
    await pump(open: true);
    expect(hint, findsOneWidget);
    await tester.tap(sticker);
    await settle();
    expect(sticker, findsOneWidget);
    expect(hint, findsNothing);

    final list = find.byType(Scrollable).first;
    await tester.drag(list, const Offset(0, 1500));
    await settle();
    expect(sticker, findsNothing);
    await tester.drag(list, const Offset(0, -3000));
    await settle();
    expect(sticker, findsOneWidget);
    expect(hint, findsNothing);

    await pump(open: false);
    await pump(open: true);
    expect(hint, findsOneWidget);
  });
}
