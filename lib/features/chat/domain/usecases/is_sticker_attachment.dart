import '../entities/chat_sticker.dart';
import '../value_objects/message_content.dart';
import '../value_objects/sticker_file_name.dart';

/// Whether an attachment is a sticker sent in the chat rather than a shared
/// photo, so "Photos & videos" leaves stickers out. A sticker travels as an
/// ordinary image, so it is known by its file name alone — never by its size
/// or looks, which a real photo can share:
/// - the mark new stickers are sent under ([StickerFileName]);
/// - a name WorkNexus reserves for images it sends itself (`worknexus-…`,
///   the panic switch's sticker);
/// - `001.webp`…: how the bundled Pepe sets and every imported Telegram set
///   name their stickers, on any computer;
/// - the name of a bundled sticker (`cam_on.png`), whatever its size: the
///   sets were redrawn, so older sends differ; also of one since taken out of
///   its set, which older apps still send.
///
/// The user's own stickers keep the name of the image they came from
/// (`IMG_3403.JPG`), which a photo can share: only their marked sends count.
class IsStickerAttachment {
  /// Without the bundled sets' names (when the library cannot be read).
  const IsStickerAttachment() : _bundledNames = const {};

  IsStickerAttachment.forLibrary(List<ChatSticker> library)
    : _bundledNames = {
        for (final sticker in library)
          if (!sticker.custom) sticker.name,
      };

  final Set<String> _bundledNames;

  /// Bundled stickers no longer in their set.
  static const _retiredNames = {'thay_vo.png'};
  static const _reservedPrefix = 'worknexus-';
  static final _numbered = RegExp(r'^\d{3}\.webp$', caseSensitive: false);

  bool call(MessageContent content) => switch (content) {
    ImageContent(:final name) =>
      StickerFileName.isMarked(name) ||
          name.toLowerCase().startsWith(_reservedPrefix) ||
          _numbered.hasMatch(name) ||
          _retiredNames.contains(name) ||
          _bundledNames.contains(name),
    _ => false,
  };
}
