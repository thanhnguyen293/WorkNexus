import 'package:flutter_test/flutter_test.dart';
import 'package:work_nexus/features/chat/domain/usecases/is_covered_sticker.dart';
import 'package:work_nexus/features/chat/domain/value_objects/message_content.dart';

MessageContent _image(String name) =>
    MessageContent.image(fileId: 1, name: name, size: 1, time: 1);

void main() {
  const covered = IsCoveredSticker({'secret.png'});

  test('goes by the name, in any case, marked as a sticker or not', () {
    expect(covered(_image('secret.png')), isTrue);
    expect(covered(_image('Secret.PNG')), isTrue);
    expect(covered(_image('wn-sticker_secret.png')), isTrue);
  });

  test('leaves other stickers, photos, files and text alone', () {
    expect(covered(_image('wn-sticker_cam_on.png')), isFalse);
    expect(covered(_image('my secret.png')), isFalse);
    expect(
      covered(
        const MessageContent.file(
          fileId: 1,
          name: 'secret.png',
          size: 1,
          time: 1,
        ),
      ),
      isFalse,
    );
    expect(covered(const MessageContent.text('secret.png')), isFalse);
  });

  test('covers nothing when no names are wired in', () {
    expect(const IsCoveredSticker({})(_image('secret.png')), isFalse);
  });
}
