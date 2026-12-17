import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const picture = AssetImage('picture.png');
  const preview = AssetImage('preview.png');

  test('an image item keeps its picture and optional parts', () {
    const item = MediaViewerItem.image(
      picture,
      preview: preview,
      caption: 'Caption',
      semanticLabel: 'Label',
      heroTag: 'tag',
    );

    expect(item.isVideo, isFalse);
    expect(item.picture, same(picture));
    expect(item.preview, same(preview));
    expect(item.caption, 'Caption');
    expect(item.semanticLabel, 'Label');
    expect(item.heroTag, 'tag');
  });

  test('a video item reads its poster as the picture', () {
    const item = MediaViewerItem.video(picture);

    expect(item.isVideo, isTrue);
    expect(item.picture, same(picture));
    expect(item.preview, isNull);
    expect(item.caption, isNull);
    expect(item.semanticLabel, isNull);
    expect(item.heroTag, isNull);
  });

  test(
    'two items with equal fields are equal, and the kind tells them apart',
    () {
      expect(
        const MediaViewerItem.image(picture, caption: 'a'),
        const MediaViewerItem.image(picture, caption: 'a'),
      );
      expect(
        const MediaViewerItem.image(picture, caption: 'a').hashCode,
        const MediaViewerItem.image(picture, caption: 'a').hashCode,
      );
      expect(
        const MediaViewerItem.image(picture, caption: 'a'),
        isNot(const MediaViewerItem.image(picture, caption: 'b')),
      );
      expect(
        const MediaViewerItem.image(picture),
        isNot(const MediaViewerItem.video(picture)),
      );
    },
  );

  test(
    'an action keeps its icon and label and hands its item to onPressed',
    () {
      const item = MediaViewerItem.image(picture);
      MediaViewerItem? received;
      final action = MediaViewerAction(
        icon: const IconData(0xe000),
        label: 'Share',
        onPressed: (item) => received = item,
      );

      action.onPressed(item);

      expect(action.label, 'Share');
      expect(action.icon, const IconData(0xe000));
      expect(received, item);
    },
  );
}
