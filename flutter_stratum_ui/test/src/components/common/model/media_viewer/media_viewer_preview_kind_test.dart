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
    'a.svg': MediaViewerPreviewKind.svg,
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
    'image/heic': MediaViewerPreviewKind.image,
    'image/svg+xml': MediaViewerPreviewKind.svg,
    'application/pdf': MediaViewerPreviewKind.pdf,
    'text/plain': MediaViewerPreviewKind.text,
    'text/markdown': MediaViewerPreviewKind.text,
    'text/csv': MediaViewerPreviewKind.text,
    'application/json': MediaViewerPreviewKind.text,
    'application/xml': MediaViewerPreviewKind.text,
    'text/xml': MediaViewerPreviewKind.text,
    'text/x-dart': MediaViewerPreviewKind.text,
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
}
