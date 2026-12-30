import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:work_nexus/core/database/database.dart';
import 'package:work_nexus/core/di/covered_stickers.dart';
import 'package:work_nexus/core/error/result.dart';
import 'package:work_nexus/core/theme/app_palette.dart';
import 'package:work_nexus/core/theme/app_theme.dart';
import 'package:work_nexus/features/chat/domain/entities/chat_message.dart';
import 'package:work_nexus/features/chat/domain/value_objects/message_content.dart';
import 'package:work_nexus/features/chat/presentation/providers/chat_providers.dart';
import 'package:work_nexus/features/chat/presentation/providers/chat_shared_attachments_providers.dart';
import 'package:work_nexus/features/chat/presentation/widgets/chat_image_body.dart';
import 'package:work_nexus/features/chat/presentation/widgets/chat_image_viewer.dart';
import 'package:work_nexus/features/chat/presentation/widgets/chat_labels.dart';
import 'package:work_nexus/features/chat/presentation/widgets/message_actions.dart';
import 'package:work_nexus/features/chat/presentation/widgets/pinned_message_content.dart';
import 'package:work_nexus/features/chat/presentation/widgets/reply_media_thumb.dart';
import 'package:work_nexus/l10n/app_localizations.dart';

import '../support/di_test_harness.dart';

// A 1×1 PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

const _name = 'secret.png';
const _asset = 'assets/hidden_stickers/thay_vo.png';
const ChatThreadKey _thread = (accountId: 'a', chatGid: 'c1');

ChatMessage _message(String name, {String gid = 'g1', bool mine = false}) =>
    ChatMessage(
      accountId: 'a',
      gid: gid,
      chatGid: 'c1',
      senderId: 1,
      sentAt: DateTime(2026, 12, 30),
      content: MessageContent.image(fileId: 7, name: name, size: 1000, time: 0),
      isMine: mine,
      serverId: 5,
    );

void main() {
  late AppDatabase db;
  late int loads;

  setUp(() async {
    db = await setUpTestLocator();
    loads = 0;
  });
  tearDown(() async => resetTestLocator(db));

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String? bundled = _asset,
    List<ChatMessage> messages = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          coveredStickerNamesProvider.overrideWithValue(const {_name}),
          coveredStickerPictureProvider.overrideWithValue(bundled),
          chatAttachmentProvider.overrideWith((ref, key) async {
            loads++;
            return Ok(_png);
          }),
          chatAttachmentCachedProvider.overrideWith((ref, key) async => true),
          chatSharedAttachmentsProvider.overrideWith(
            (ref, key) => const AsyncData([]),
          ),
          chatMessagesProvider(
            _thread,
          ).overrideWith((ref) => Stream.value(messages)),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: buildAppTheme(
            variant: AppThemeVariant.light,
            surface: SurfaceStyle.outline,
            density: AppDensity.comfortable,
          ),
          localizationsDelegates: AppL10n.localizationsDelegates,
          supportedLocales: AppL10n.supportedLocales,
          home: Scaffold(
            body: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Widget body(ChatMessage message) => ChatImageBody(
    accountId: 'a',
    message: message,
    image: message.content as ImageContent,
  );

  final hint = find.text('Click to view');
  final hiddenIcon = find.byIcon(LucideIcons.eyeOff300);

  group('in the chat', () {
    for (final mine in [false, true]) {
      testWidgets('${mine ? 'my own' : 'a received one'} is covered, with '
          'nothing loaded', (tester) async {
        await pump(tester, body(_message(_name, mine: mine)));

        expect(hint, findsOneWidget);
        expect(find.byType(Image), findsNothing);
        expect(tester.getSize(find.byType(ChatImageBody)).width, 128);
        expect(loads, 0);
      });
    }

    testWidgets('pointing at it does not show it', (tester) async {
      await pump(tester, body(_message(_name)));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(hint));
      await tester.pumpAndSettle();

      expect(hint, findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('a click shows the bundled picture at the same size, another '
        'covers it again', (tester) async {
      await pump(tester, body(_message(_name)));
      await tester.tap(find.byType(ChatImageBody));
      await tester.pumpAndSettle();

      expect(hint, findsNothing);
      final provider = tester.widget<Image>(find.byType(Image)).image;
      expect(
        ((provider as ResizeImage).imageProvider as AssetImage).assetName,
        _asset,
      );
      expect(tester.getSize(find.byType(Image)), const Size.square(128));
      expect(find.byType(ChatImageViewer), findsNothing);
      expect(loads, 0);

      await tester.tap(find.byType(ChatImageBody));
      await tester.pumpAndSettle();
      expect(hint, findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('without a bundled picture a click shows the one that was '
        'sent', (tester) async {
      await pump(tester, body(_message(_name)), bundled: null);
      expect(loads, 0);
      await tester.tap(find.byType(ChatImageBody));
      await tester.pumpAndSettle();

      expect(loads, 1);
      final provider = tester.widget<Image>(find.byType(Image)).image;
      expect((provider as ResizeImage).imageProvider, isA<MemoryImage>());
    });

    testWidgets('a click shows that message only', (tester) async {
      await pump(
        tester,
        Column(
          children: [
            body(_message(_name)),
            body(_message(_name, gid: 'g2')),
          ],
        ),
      );
      await tester.tap(find.byType(ChatImageBody).first);
      await tester.pumpAndSettle();

      expect(hint, findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('a screen reader hears that something is hidden, not what', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, body(_message(_name)));

      expect(find.bySemanticsLabel('Show hidden sticker'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('secret')), findsNothing);
      semantics.dispose();
    });

    testWidgets('any other image is not covered', (tester) async {
      await pump(tester, body(_message('photo.png')));

      expect(hint, findsNothing);
      expect(find.byType(Image), findsOneWidget);
    });
  });

  group('elsewhere', () {
    testWidgets('a quote shows a hidden mark, not the picture', (tester) async {
      await pump(
        tester,
        ReplyMediaThumb(accountId: 'a', content: _message(_name).content),
      );

      expect(hiddenIcon, findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(loads, 0);
    });

    testWidgets('a pin tells neither its name nor its size', (tester) async {
      await pump(
        tester,
        PinnedMessageContent(thread: _thread, message: _message(_name)),
      );

      expect(find.text('Image'), findsOneWidget);
      expect(hiddenIcon, findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);
      expect(find.textContaining('KB'), findsNothing);
      expect(find.textContaining(' B'), findsNothing);
    });

    testWidgets('chat list and notifications say "Image"', (tester) async {
      late String preview;
      await pump(
        tester,
        Builder(
          builder: (context) {
            preview = chatPreview(context, _message(_name));
            return const SizedBox();
          },
        ),
      );

      expect(preview, 'Image');
    });

    testWidgets('it cannot be saved, under a name that tells', (tester) async {
      Future<List<String>> actionsOf(String name) async {
        late List<String> tooltips;
        await pump(
          tester,
          Consumer(
            builder: (context, ref, _) {
              tooltips = [
                for (final a in messageActions(
                  context,
                  ref,
                  _message(name),
                  (_) {},
                ))
                  a.tooltip,
              ];
              return const SizedBox();
            },
          ),
        );
        return tooltips;
      }

      const save = ['Save as…', 'Save as sticker'];
      expect(await actionsOf('photo.png'), containsAll(save));
      final covered = await actionsOf(_name);
      // Lets the database streams the actions read close.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(covered, contains('Reply'));
      for (final action in save) {
        expect(covered, isNot(contains(action)));
      }
    });

    testWidgets('the viewer opened on a photo does not turn to it', (
      tester,
    ) async {
      final photo = _message('photo.png', gid: 'g2');
      await pump(
        tester,
        // The open chat keeps its messages loaded.
        Consumer(
          builder: (context, ref, _) {
            ref.watch(chatMessagesProvider(_thread));
            return body(photo);
          },
        ),
        messages: [_message(_name), photo],
      );
      await tester.tap(find.byType(ChatImageBody));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final viewer = tester.widget<ChatImageViewer>(
        find.byType(ChatImageViewer),
      );
      expect([for (final i in viewer.images) i.name], ['photo.png']);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
