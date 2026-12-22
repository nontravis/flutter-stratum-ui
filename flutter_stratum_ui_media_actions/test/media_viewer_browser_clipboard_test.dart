@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_clipboard_web.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

final Uint8List _png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);

void main() {
  late List<List<int>> written;
  late bool isRefused;

  /// Stands in for the browser's `clipboard.write`, which a test run may not
  /// call: it has no press behind it.
  Future<JSAny?> take(JSArray<web.ClipboardItem> items) async {
    final blob = await items.toDart.single.getType('image/png').toDart;
    final buffer = await blob.arrayBuffer().toDart;
    written.add(buffer.toDart.asUint8List());
    if (isRefused) throw StateError('NotAllowedError');
    return null;
  }

  setUp(() {
    written = [];
    isRefused = false;
    web.window.navigator.clipboard.setProperty(
      'write'.toJS,
      ((JSArray<web.ClipboardItem> items) => take(items).toJS).toJS,
    );
  });

  tearDown(() => web.window.navigator.clipboard.delete('write'.toJS));

  test('the picture reaches the browser clipboard as PNG', () async {
    await writePictureToBrowserClipboard(Future.syncValue(_png));

    expect(written, [_png]);
  });

  test('a refusal by the browser fails the write', () async {
    isRefused = true;

    await expectLater(
      writePictureToBrowserClipboard(Future.syncValue(_png)),
      throwsA(anything),
    );
  });

  test('a picture that cannot be read fails with its own error', () async {
    final unread = StateError('unread');

    await expectLater(
      writePictureToBrowserClipboard(Future.error(unread)),
      throwsA(same(unread)),
    );
    expect(written, isEmpty);
  });
}
