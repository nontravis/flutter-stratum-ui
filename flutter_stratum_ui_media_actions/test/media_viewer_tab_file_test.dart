import 'dart:convert';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_tab_file.dart';
import 'package:flutter_test/flutter_test.dart';

const List<int> _png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0];
const List<int> _jpeg = [0xFF, 0xD8, 0xFF, 0xE0];
final List<int> _gif87 = ascii.encode('GIF87a;');
final List<int> _gif89 = ascii.encode('GIF89a;');
final List<int> _webp = [
  ...ascii.encode('RIFF'),
  0, 0, 0, 0, //
  ...ascii.encode('WEBPVP8 '),
];
final List<int> _pdf = ascii.encode('%PDF-1.7');
final List<int> _html = ascii.encode('<script>alert(1)</script>');

MediaViewerFile _file(String name, {String? mimeType}) =>
    MediaViewerFile.bytes(Uint8List(0), name: name, mimeType: mimeType);

String? _typeOf(String name, List<int> bytes, {String? mimeType}) =>
    tabMimeTypeOf(_file(name, mimeType: mimeType), Uint8List.fromList(bytes));

void main() {
  test('a tab shows a picture, a PDF, a clip, a sound, and every text kind, '
      'and nothing that can run a script as a page', () {
    for (final name in [
      'a.png',
      'a.jpg',
      'a.gif',
      'a.webp',
      'a.pdf',
      'a.mp4',
      'a.mp3',
      'a.txt',
      'a.xml',
      'a.json',
      'a.js',
      'a.py',
    ]) {
      expect(
        canShowInTab(_file(name), canPlay: (_) => true),
        isTrue,
        reason: name,
      );
    }
    for (final file in [
      _file('a.html'),
      _file('a.svg'),
      _file('a', mimeType: 'text/html'),
      _file('a.png', mimeType: 'image/svg+xml'),
      _file('a.txt', mimeType: 'application/xhtml+xml'),
      _file('a.zip'),
      _file('a.docx'),
      // No browser shows these, so the tab would download them.
      _file('a.heic'),
      _file('a', mimeType: 'image/heif'),
    ]) {
      expect(
        canShowInTab(file, canPlay: (_) => true),
        isFalse,
        reason: '${file.name} ${file.mimeType}',
      );
    }
  });

  test('a picture gets the type its first bytes are of, whatever it is '
      'called', () {
    expect(_typeOf('a.png', _png), 'image/png');
    expect(_typeOf('a.png', _jpeg), 'image/jpeg');
    expect(_typeOf('a.jpg', _gif87), 'image/gif');
    expect(_typeOf('a.jpg', _gif89), 'image/gif');
    expect(_typeOf('a', _webp, mimeType: 'image/png'), 'image/webp');
  });

  test('a picture or a PDF that does not start as one gets no type', () {
    for (final bytes in [
      _html,
      <int>[],
      _png.sublist(0, 4),
      // A RIFF file that is no picture.
      [..._webp.sublist(0, 8), ...ascii.encode('WAVE')],
      _pdf,
    ]) {
      expect(_typeOf('a.png', bytes), isNull, reason: '$bytes');
    }
    expect(_typeOf('a.pdf', _pdf), 'application/pdf');
    expect(_typeOf('a.pdf', _html), isNull);
    expect(_typeOf('a.pdf', _png), isNull);
  });

  test('a clip and a sound get a type of their own family, never the '
      "sender's", () {
    expect(_typeOf('a.webm', _html), 'video/webm');
    expect(_typeOf('a.mov', _html), 'video/quicktime');
    expect(_typeOf('a.m4a', _html), 'audio/mp4');
    expect(_typeOf('a', _html, mimeType: 'video/x-evil+html'), 'video/mp4');
    expect(_typeOf('a.html', _html, mimeType: 'audio/x-evil'), 'audio/mpeg');
  });

  test('every text kind opens as plain text', () {
    for (final (name, mimeType) in [
      ('a.txt', null),
      ('a.xml', 'application/xml'),
      ('a.json', 'application/json'),
      ('a.js', 'text/javascript'),
      ('a.html', 'text/plain'),
    ]) {
      expect(
        _typeOf(name, _html, mimeType: mimeType),
        'text/plain; charset=utf-8',
        reason: name,
      );
    }
  });
}
