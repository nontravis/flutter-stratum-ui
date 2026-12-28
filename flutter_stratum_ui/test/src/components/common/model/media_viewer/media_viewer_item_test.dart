import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_clip_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_test/flutter_test.dart';

class _UnusedFactory implements MediaPlaybackFactory {
  const new();

  @override
  VideoPlaybackController createVideo(MediaSource source) =>
      throw UnimplementedError();

  @override
  MediaPlaybackController createAudio(MediaSource source) =>
      throw UnimplementedError();
}

void main() {
  const picture = AssetImage('picture.png');
  const preview = AssetImage('preview.png');

  test('an image item keeps its picture and optional parts', () {
    const item = MediaViewerItem.image(
      picture,
      preview: preview,
      caption: 'Caption',
      semanticLabel: 'Label',
      tag: 'tag',
    );

    expect(item.isVideo, isFalse);
    expect(item.picture, same(picture));
    expect(item.preview, same(preview));
    expect(item.caption, 'Caption');
    expect(item.semanticLabel, 'Label');
    expect(item.tag, 'tag');
  });

  test('a video item reads its poster as the picture', () {
    const item = MediaViewerItem.video(picture);

    expect(item.isVideo, isTrue);
    expect(item.picture, same(picture));
    expect(item.preview, isNull);
    expect(item.caption, isNull);
    expect(item.semanticLabel, isNull);
    expect(item.tag, isNull);
  });

  test('a file item carries its file and no picture without a cover', () {
    const file = MediaViewerFile.path('/files/a.pdf', name: 'a.pdf');
    const item = MediaViewerItem.file(file, title: 'Report', tag: 'tag');
    const covered = MediaViewerItem.file(file, cover: picture);

    expect(item.file, same(file));
    expect(item.isVideo, isFalse);
    expect(item.picture, isNull);
    expect(item.title, 'Report');
    expect(item.tag, 'tag');
    expect(covered.picture, same(picture));
  });

  test('an image item with a file keeps its picture and file', () {
    const file = MediaViewerFile.path('/files/a.png', name: 'a.png');
    const image = MediaViewerItem.image(picture, file: file);
    const video = MediaViewerItem.video(picture, file: file);

    expect(image.picture, same(picture));
    expect(image.file, same(file));
    expect(video.picture, same(picture));
    expect(video.isVideo, isTrue);
    expect(video.file, same(file));
  });

  test('an item with no file reports none', () {
    expect(const MediaViewerItem.image(picture).file, isNull);
    expect(const MediaViewerItem.video(picture).file, isNull);
  });

  test('carries a tag and a picture size on both kinds', () {
    const size = Size(640, 480);
    const image = MediaViewerItem.image(picture, tag: 'tag', pictureSize: size);
    const video = MediaViewerItem.video(picture, tag: 'tag', pictureSize: size);

    expect(image.tag, 'tag');
    expect(image.pictureSize, size);
    expect(video.tag, 'tag');
    expect(video.pictureSize, size);
    expect(const MediaViewerItem.image(picture).pictureSize, isNull);
    expect(const MediaViewerItem.video(picture).pictureSize, isNull);
  });

  test('an image item carries its title and subtitle', () {
    const item = MediaViewerItem.image(
      picture,
      title: 'Mali',
      subtitle: 'Today, 9:41',
    );

    expect(item.title, 'Mali');
    expect(item.subtitle, 'Today, 9:41');
    expect(const MediaViewerItem.image(picture).title, isNull);
    expect(const MediaViewerItem.image(picture).subtitle, isNull);
  });

  test('a video item carries its title and subtitle', () {
    const item = MediaViewerItem.video(
      picture,
      title: 'Mali',
      subtitle: 'Today, 9:41',
    );

    expect(item.title, 'Mali');
    expect(item.subtitle, 'Today, 9:41');
    expect(const MediaViewerItem.video(picture).title, isNull);
    expect(const MediaViewerItem.video(picture).subtitle, isNull);
  });

  test(
    'two items equal by value only when their titles and subtitles match',
    () {
      const item = MediaViewerItem.image(picture, title: 'a', subtitle: 'b');

      expect(
        item,
        const MediaViewerItem.image(picture, title: 'a', subtitle: 'b'),
      );
      expect(
        item,
        isNot(const MediaViewerItem.image(picture, title: 'x', subtitle: 'b')),
      );
      expect(
        item,
        isNot(const MediaViewerItem.image(picture, title: 'a', subtitle: 'x')),
      );
    },
  );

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

  test('a video item and a file item carry a source and caption tracks', () {
    const source = MediaSource.file('/clips/a.mp4');
    const track = MediaCaptionTrack(
      label: 'English',
      language: Locale('en'),
      cues: [],
    );
    const file = MediaViewerFile.path('/files/a.mp4', name: 'a.mp4');
    const video = MediaViewerItem.video(
      picture,
      source: source,
      captionTracks: [track],
      initialCaptionTrack: track,
    );
    const fileItem = MediaViewerItem.file(
      file,
      source: source,
      captionTracks: [track],
      initialCaptionTrack: track,
    );

    for (final item in [video, fileItem]) {
      expect(item.source, source);
      expect(item.captionTracks, [track]);
      expect(item.initialCaptionTrack, track);
    }
    expect(const MediaViewerItem.video(picture).source, isNull);
    expect(const MediaViewerItem.video(picture).captionTracks, isEmpty);
    expect(const MediaViewerItem.video(picture).initialCaptionTrack, isNull);
  });

  group('what plays', () {
    const factory = _UnusedFactory();
    const source = MediaSource.file('/clips/a.mp4');
    const clip = MediaViewerFile.path('/files/a.mp4', name: 'a.mp4');
    const sound = MediaViewerFile.path('/files/a.mp3', name: 'a.mp3');

    test('a clip plays by its source, else by its file, and not with '
        'neither', () {
      for (final (item, plays) in const [
        (MediaViewerItem.video(picture, source: source), true),
        (MediaViewerItem.video(picture, file: clip), true),
        (MediaViewerItem.video(picture), false),
        (MediaViewerItem.file(sound), true),
      ]) {
        expect(item.canPlayWith(factory), plays, reason: '$item');
      }
    });

    test('with no factory nothing plays', () {
      expect(
        const MediaViewerItem.video(picture, source: source).canPlayWith(null),
        isFalse,
      );
    });

    test('a picture, a text, and a PDF are no clip', () {
      for (final item in const [
        MediaViewerItem.image(picture, file: clip),
        MediaViewerItem.file(
          MediaViewerFile.path('/files/a.txt', name: 'a.txt'),
          source: source,
        ),
        MediaViewerItem.file(
          MediaViewerFile.path('/files/a.pdf', name: 'a.pdf'),
          source: source,
        ),
      ]) {
        expect(item.clipKind, isNull, reason: '$item');
        expect(item.canPlayWith(factory), isFalse, reason: '$item');
      }
    });

    test('a video and an audio file each name their kind', () {
      expect(
        const MediaViewerItem.video(picture).clipKind,
        MediaClipKind.video,
      );
      expect(const MediaViewerItem.file(clip).clipKind, MediaClipKind.video);
      expect(const MediaViewerItem.file(sound).clipKind, MediaClipKind.audio);
    });
  });

  test('an image item carries no source and no caption track', () {
    const item = MediaViewerItem.image(picture);

    expect(item.source, isNull);
    expect(item.captionTracks, isEmpty);
    expect(item.initialCaptionTrack, isNull);
  });

  test('two items that differ in source are not equal', () {
    const item = MediaViewerItem.video(
      picture,
      source: MediaSource.file('/clips/a.mp4'),
    );

    expect(
      item,
      const MediaViewerItem.video(
        picture,
        source: MediaSource.file('/clips/a.mp4'),
      ),
    );
    expect(
      item,
      isNot(
        const MediaViewerItem.video(
          picture,
          source: MediaSource.file('/clips/b.mp4'),
        ),
      ),
    );
  });

  test(
    'an action keeps its icon and label and hands its item to onPressed',
    () {
      const item = MediaViewerItem.image(picture);
      MediaViewerItem? received;
      final action = MediaViewerAppAction(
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
