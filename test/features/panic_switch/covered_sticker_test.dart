import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:work_nexus/features/panic_switch/data/repositories/asset_panic_sticker_source.dart';
import 'package:work_nexus/features/panic_switch/domain/panic_switch_constants.dart';
import 'package:work_nexus/features/panic_switch/domain/value_objects/panic_trigger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('both triggers send a sticker that chats cover', () {
    for (final trigger in PanicTrigger.values) {
      expect(
        PanicSwitchConstants.coveredStickerNames,
        contains(trigger.stickerFileName),
      );
    }
  });

  test('the picture shown on a click is bundled, and is not the one '
      'uploaded', () async {
    final shown = await rootBundle.load(
      PanicSwitchConstants.coveredStickerPicture,
    );
    final sent = (await AssetPanicStickerSource(
      rootBundle,
    ).bytes()).valueOrNull;

    expect(sent, isNotNull);
    expect(shown.buffer.asUint8List(), isNot(sent));
  });

  test('that picture is in no sticker set', () {
    expect(
      PanicSwitchConstants.coveredStickerPicture,
      isNot(startsWith('assets/stickers/')),
    );
  });
}
