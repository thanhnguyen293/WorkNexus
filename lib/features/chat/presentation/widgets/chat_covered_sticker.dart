import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/di/covered_stickers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/hover_surface.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/value_objects/message_content.dart';
import '../providers/covered_sticker_providers.dart';
import 'chat_media_frame.dart';
import 'chat_picture.dart';
import 'chat_privacy_mask.dart';

/// A sticker that stays covered until it is clicked; another click covers it
/// again. Pointing at it does not show it, unlike what the privacy mode hides,
/// and nothing is loaded or named before the click.
class ChatCoveredSticker extends ConsumerWidget {
  const ChatCoveredSticker({
    super.key,
    required this.accountId,
    required this.message,
    required this.image,
  });

  final String accountId;
  final ChatMessage message;
  final ImageContent image;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final stickers = uncoveredStickersProvider((
      accountId: accountId,
      chatGid: message.chatGid,
    ));
    final shown = ref.watch(stickers.select((s) => s.contains(message.gid)));
    final side = context.sizes.chatSticker;
    return HoverSurface(
      width: side,
      height: side,
      behavior: HitTestBehavior.opaque,
      color: shown ? null : chatPrivacyCoverColor(context),
      tintOnHover: !shown,
      borderRadius: ChatMediaFrame.radiusOf(context),
      semanticLabel: shown ? l.chatHiddenStickerHide : l.chatHiddenStickerShow,
      onTap: () => ref.read(stickers.notifier).toggle(message.gid),
      child: ExcludeSemantics(
        child: shown
            ? _Picture(accountId: accountId, image: image, side: side)
            : const _Cover(),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.textSecondary;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: context.spacing.sm,
      children: [
        Icon(LucideIcons.eyeOff300, color: color, size: context.sizes.iconLg),
        Text(
          AppL10n.of(context).chatHiddenStickerHint,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.typography.caption.copyWith(color: color),
        ),
      ],
    );
  }
}

class _Picture extends ConsumerWidget {
  const _Picture({
    required this.accountId,
    required this.image,
    required this.side,
  });

  final String accountId;
  final ImageContent image;
  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cacheWidth = (side * MediaQuery.devicePixelRatioOf(context)).round();
    final bundled = ref.watch(coveredStickerPictureProvider);
    return bundled == null
        ? ChatPicture(
            accountId: accountId,
            image: image,
            fit: BoxFit.contain,
            cacheWidth: cacheWidth,
          )
        : Image.asset(bundled, fit: BoxFit.contain, cacheWidth: cacheWidth);
  }
}
