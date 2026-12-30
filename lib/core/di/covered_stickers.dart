import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The file names (lower case, without the sticker mark) of the stickers a
/// chat shows covered until they are clicked. The app wires them in from the
/// feature that owns them, so chat does not import it. Empty when nothing is
/// wired in (tests).
final coveredStickerNamesProvider = Provider<Set<String>>((ref) => const {});

/// The bundled picture a covered sticker shows once it is uncovered, in place
/// of the one it was sent with; null shows the sent one.
final coveredStickerPictureProvider = Provider<String?>((ref) => null);
