import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_test/flutter_test.dart';

MediaViewerFile _file(String name, [String? mimeType]) =>
    MediaViewerFile.bytes(Uint8List(0), name: name, mimeType: mimeType);

void main() {
  const byExtension = <String, MediaViewerPreviewKind>{
    'a.jpg': MediaViewerPreviewKind.image,
    'a.jpeg': MediaViewerPreviewKind.image,
    'a.png': MediaViewerPreviewKind.image,
    'a.gif': MediaViewerPreviewKind.image,
    'a.webp': MediaViewerPreviewKind.image,
    'a.heic': MediaViewerPreviewKind.image,
    'a.pdf': MediaViewerPreviewKind.pdf,
    'a.txt': MediaViewerPreviewKind.text,
    'a.md': MediaViewerPreviewKind.text,
    'a.csv': MediaViewerPreviewKind.text,
    'a.json': MediaViewerPreviewKind.text,
    'a.log': MediaViewerPreviewKind.text,
    'a.dart': MediaViewerPreviewKind.text,
    'a.js': MediaViewerPreviewKind.text,
    'a.ts': MediaViewerPreviewKind.text,
    'a.css': MediaViewerPreviewKind.text,
    'a.py': MediaViewerPreviewKind.text,
    'a.java': MediaViewerPreviewKind.text,
    'a.c': MediaViewerPreviewKind.text,
    'a.cpp': MediaViewerPreviewKind.text,
    'a.kt': MediaViewerPreviewKind.text,
    'a.swift': MediaViewerPreviewKind.text,
    'a.yaml': MediaViewerPreviewKind.text,
    'a.xml': MediaViewerPreviewKind.text,
    'a.mp4': MediaViewerPreviewKind.video,
    'a.mov': MediaViewerPreviewKind.video,
    'a.m4v': MediaViewerPreviewKind.video,
    'a.webm': MediaViewerPreviewKind.video,
    'a.mkv': MediaViewerPreviewKind.video,
    'a.avi': MediaViewerPreviewKind.video,
    'a.mp3': MediaViewerPreviewKind.audio,
    'a.m4a': MediaViewerPreviewKind.audio,
    'a.aac': MediaViewerPreviewKind.audio,
    'a.wav': MediaViewerPreviewKind.audio,
    'a.ogg': MediaViewerPreviewKind.audio,
    'a.opus': MediaViewerPreviewKind.audio,
    'a.flac': MediaViewerPreviewKind.audio,
    'a.html': MediaViewerPreviewKind.none,
    'a.eps': MediaViewerPreviewKind.none,
    'a.zip': MediaViewerPreviewKind.none,
    'README': MediaViewerPreviewKind.none,
  };

  for (final entry in byExtension.entries) {
    test('${entry.key} with no MIME type is ${entry.value.name}', () {
      expect(previewKindOf(_file(entry.key)), entry.value);
    });
  }

  const byMime = <String, MediaViewerPreviewKind>{
    'image/jpeg': MediaViewerPreviewKind.image,
    'image/png': MediaViewerPreviewKind.image,
    'image/gif': MediaViewerPreviewKind.image,
    'image/webp': MediaViewerPreviewKind.image,
    'image/heic': MediaViewerPreviewKind.image,
    'image/heif': MediaViewerPreviewKind.image,
    'application/pdf': MediaViewerPreviewKind.pdf,
    'text/plain': MediaViewerPreviewKind.text,
    'text/markdown': MediaViewerPreviewKind.text,
    'text/x-markdown': MediaViewerPreviewKind.text,
    'text/csv': MediaViewerPreviewKind.text,
    'application/json': MediaViewerPreviewKind.text,
    'application/xml': MediaViewerPreviewKind.text,
    'text/xml': MediaViewerPreviewKind.text,
    'text/yaml': MediaViewerPreviewKind.text,
    'text/x-yaml': MediaViewerPreviewKind.text,
    'application/yaml': MediaViewerPreviewKind.text,
    'application/x-yaml': MediaViewerPreviewKind.text,
    'text/css': MediaViewerPreviewKind.text,
    'text/javascript': MediaViewerPreviewKind.text,
    'application/javascript': MediaViewerPreviewKind.text,
    'text/typescript': MediaViewerPreviewKind.text,
    'application/typescript': MediaViewerPreviewKind.text,
    'text/x-dart': MediaViewerPreviewKind.text,
    'application/dart': MediaViewerPreviewKind.text,
    'text/x-python': MediaViewerPreviewKind.text,
    'text/x-java': MediaViewerPreviewKind.text,
    'text/x-java-source': MediaViewerPreviewKind.text,
    'text/x-c': MediaViewerPreviewKind.text,
    'text/x-csrc': MediaViewerPreviewKind.text,
    'text/x-c++src': MediaViewerPreviewKind.text,
    'text/x-kotlin': MediaViewerPreviewKind.text,
    'text/x-swift': MediaViewerPreviewKind.text,
    'video/mp4': MediaViewerPreviewKind.video,
    'video/x-unlisted': MediaViewerPreviewKind.video,
    'audio/mpeg': MediaViewerPreviewKind.audio,
    'audio/x-unlisted': MediaViewerPreviewKind.audio,
    'text/html': MediaViewerPreviewKind.none,
    'image/tiff': MediaViewerPreviewKind.none,
    'application/zip': MediaViewerPreviewKind.none,
  };

  for (final entry in byMime.entries) {
    test('${entry.key} is ${entry.value.name}', () {
      expect(previewKindOf(_file('file', entry.key)), entry.value);
    });
  }

  test('the MIME type wins over the extension', () {
    expect(
      previewKindOf(_file('photo.txt', 'image/png')),
      MediaViewerPreviewKind.image,
    );
    expect(
      previewKindOf(_file('page.png', 'text/html')),
      MediaViewerPreviewKind.none,
    );
  });

  test('a generic or empty MIME type falls through to the extension', () {
    expect(
      previewKindOf(_file('a.pdf', 'application/octet-stream')),
      MediaViewerPreviewKind.pdf,
    );
    expect(previewKindOf(_file('a.mp3', '')), MediaViewerPreviewKind.audio);
    expect(
      previewKindOf(_file('a.png', 'binary/octet-stream')),
      MediaViewerPreviewKind.image,
    );
  });

  test('an svg extension with no MIME type is none', () {
    expect(previewKindOf(_file('logo.svg')), MediaViewerPreviewKind.none);
  });

  test('an svg extension with a generic MIME type is none', () {
    expect(
      previewKindOf(_file('logo.svg', 'application/octet-stream')),
      MediaViewerPreviewKind.none,
    );
  });

  test('image/svg+xml is none', () {
    expect(
      previewKindOf(_file('logo', 'image/svg+xml')),
      MediaViewerPreviewKind.none,
    );
  });

  test('a svg name with a text MIME type is text', () {
    expect(
      previewKindOf(_file('logo.svg', 'text/xml')),
      MediaViewerPreviewKind.text,
    );
  });

  test('a svg name with a MIME type of another kind keeps that kind', () {
    expect(
      previewKindOf(_file('logo.svg', 'application/pdf')),
      MediaViewerPreviewKind.pdf,
    );
  });

  test('an unlisted kind is none', () {
    expect(
      previewKindOf(_file('a.bin', 'application/x-thing')),
      MediaViewerPreviewKind.none,
    );
    expect(previewKindOf(_file('a.bin')), MediaViewerPreviewKind.none);
  });

  test('an upper-case extension or MIME type still matches', () {
    expect(previewKindOf(_file('A.PNG')), MediaViewerPreviewKind.image);
    expect(
      previewKindOf(_file('a', 'Application/JSON; charset=utf-8')),
      MediaViewerPreviewKind.text,
    );
  });

  test('hidden characters and spaces after the extension change no kind, as '
      'they change no file mark', () {
    for (final name in ['a.png ', 'a.png\u200B', 'a.p\u202Eng']) {
      expect(
        previewKindOf(_file(name)),
        MediaViewerPreviewKind.image,
        reason: name,
      );
    }
  });
}
