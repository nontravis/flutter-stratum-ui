import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_look.dart';
import 'package:flutter_test/flutter_test.dart';

import '../media/fake_picture.dart';

const _picture = BrokenPicture();

MediaViewerFile _bytes(String name, [List<int> bytes = const [0x61]]) =>
    MediaViewerFile.bytes(Uint8List.fromList(bytes), name: name);

void main() {
  test('an item draws the look its kind and its file give', () {
    final cases = <String, (MediaViewerItem, MediaPreviewLook)>{
      'an image': (
        const MediaViewerItem.image(_picture),
        MediaPreviewLook.image,
      ),
      'a video': (
        const MediaViewerItem.video(_picture),
        MediaPreviewLook.video,
      ),
      'a pdf with a cover': (
        MediaViewerItem.file(_bytes('report.pdf'), cover: _picture),
        MediaPreviewLook.image,
      ),
      'song.mp3': (
        MediaViewerItem.file(_bytes('song.mp3')),
        MediaPreviewLook.audio,
      ),
      'notes.txt as bytes': (
        MediaViewerItem.file(_bytes('notes.txt')),
        MediaPreviewLook.text,
      ),
      'report.pdf': (
        MediaViewerItem.file(_bytes('report.pdf')),
        MediaPreviewLook.file,
      ),
      'data.bin': (
        MediaViewerItem.file(_bytes('data.bin')),
        MediaPreviewLook.file,
      ),
      'clip.mp4': (
        MediaViewerItem.file(_bytes('clip.mp4')),
        MediaPreviewLook.file,
      ),
      'photo.png': (
        MediaViewerItem.file(_bytes('photo.png')),
        MediaPreviewLook.file,
      ),
    };

    for (final MapEntry(:key, value: (item, look)) in cases.entries) {
      expect(mediaPreviewContentOf(item).look, look, reason: key);
    }
  });

  test('a text look comes with its text', () {
    final content = mediaPreviewContentOf(
      MediaViewerItem.file(_bytes('notes.txt', utf8.encode('a\nb'))),
    );

    expect(content.text, 'a\nb');
  });

  test('a text file with no text to show draws the file look', () {
    final files = <String, MediaViewerFile>{
      'on a path': const MediaViewerFile.path('/gone/notes.txt', name: 'a.txt'),
      'behind a loader': MediaViewerFile.load(
        (_) async => Uint8List(0),
        name: 'notes.txt',
      ),
      'empty': _bytes('notes.txt', const []),
      'not text': _bytes('notes.txt', const [0xFF, 0xFE, 0x00]),
    };

    for (final MapEntry(:key, :value) in files.entries) {
      expect(
        mediaPreviewContentOf(MediaViewerItem.file(value)).look,
        MediaPreviewLook.file,
        reason: key,
      );
    }
  });

  test('a loader and a path are never read', () {
    final loader = MediaViewerFile.load(
      (_) => throw StateError('read'),
      name: 'notes.txt',
    );

    expect(mediaPreviewTextOf(loader), isNull);
    expect(
      mediaPreviewContentOf(MediaViewerItem.file(loader)).look,
      MediaPreviewLook.file,
    );
    expect(
      mediaPreviewTextOf(
        const MediaViewerFile.path('/gone/notes.txt', name: 'notes.txt'),
      ),
      isNull,
    );
  });

  test('mediaPreviewTextOf cuts at a whole character past 4096 bytes', () {
    final file = _bytes('notes.txt', utf8.encode('${'a' * 4095}ก'));

    expect(mediaPreviewTextOf(file), 'a' * 4095);
  });

  test('mediaPreviewTextOf turns CRLF into line feeds', () {
    final file = _bytes('notes.txt', utf8.encode('a\r\nb'));

    expect(mediaPreviewTextOf(file), 'a\nb');
  });
}
