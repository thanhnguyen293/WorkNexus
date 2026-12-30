import '../value_objects/message_content.dart';
import '../value_objects/sticker_file_name.dart';

/// Whether [content] is a sticker that stays covered until it is clicked:
/// one sent under one of [names] (lower case), marked as a sticker or not.
/// The picture says nothing about it, so the name is all there is to go by.
class IsCoveredSticker {
  const IsCoveredSticker(this.names);

  final Set<String> names;

  bool call(MessageContent content) => switch (content) {
    ImageContent(:final name) => names.contains(
      StickerFileName.shown(name).toLowerCase(),
    ),
    _ => false,
  };
}
