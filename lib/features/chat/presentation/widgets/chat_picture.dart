import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/error/result.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/value_objects/message_content.dart';
import '../providers/chat_providers.dart';

/// An image of the chat as sent: the server's thumbnail when there is one, a
/// skeleton while it loads, a broken-image icon when it cannot be read. Fills
/// the box it is given.
class ChatPicture extends ConsumerWidget {
  const ChatPicture({
    super.key,
    required this.accountId,
    required this.image,
    required this.fit,
    required this.cacheWidth,
  });

  final String accountId;
  final ImageContent image;
  final BoxFit fit;

  /// The width it is decoded at: full-size decodes of every image passing by
  /// make fast scrolling stutter.
  final int cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final bytes = ref.watch(
      chatAttachmentProvider((
        accountId: accountId,
        content: image,
        thumbnail: true,
      )),
    );
    return switch (bytes) {
      AsyncData(value: Ok(:final value)) => Image.memory(
        value,
        fit: fit,
        gaplessPlayback: true,
        cacheWidth: cacheWidth,
      ),
      AsyncData(value: Err()) || AsyncError() => ColoredBox(
        color: c.surface,
        child: Center(
          child: Icon(LucideIcons.imageOff300, color: c.textTertiary),
        ),
      ),
      _ => ColoredBox(color: c.skeleton),
    };
  }
}
