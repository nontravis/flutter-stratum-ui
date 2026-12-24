@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_clipboard_web.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_copy_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

final Uint8List _png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);

/// Fails the test on any read, so an action that touches it is caught.
class _UnreadContext extends Fake implements BuildContext;

/// A 1x1 GIF.
final Uint8List _gif = base64Decode(
  'R0lGODlhAQABAIAAAP///wAAACH5BAEAAAAALAAAAAABAAEAAAICRAEAOw==',
);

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

  test(
    "the reader's refusal of the permission is reported as silent",
    () async {
      web.window.navigator.clipboard.setProperty(
        'write'.toJS,
        ((JSArray<web.ClipboardItem> items) => JSPromise<JSAny?>(
          ((JSFunction resolve, JSFunction reject) {
            reject.callAsFunction(
              null,
              web.DOMException('denied', 'NotAllowedError'),
            );
          }).toJS,
        )).toJS,
      );
      final reported = <FlutterErrorDetails>[];
      final onError = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = onError);

      final outcome =
          await const MediaViewerCopyAction(
            platform: MediaViewerPlatform(isWeb: true),
          ).run(
            MediaViewerActionRun(
              context: _UnreadContext(),
              item: MediaViewerItem.file(
                MediaViewerFile.bytes(_gif, name: 'a.gif'),
              ),
              file: () async => _gif,
              anchor: Rect.zero,
            ),
          );

      expect(outcome, isA<MediaViewerActionFailed>());
      expect(reported.single.silent, isTrue);
    },
  );

  test('a picture that cannot be read fails with its own error', () async {
    final unread = StateError('unread');

    await expectLater(
      writePictureToBrowserClipboard(Future.error(unread)),
      throwsA(same(unread)),
    );
    expect(written, isEmpty);
  });

  test('Copy hides on a page with no clipboard, as one served over plain http '
      'has', () {
    const copy = MediaViewerCopyAction(
      platform: MediaViewerPlatform(isWeb: true),
    );
    final files = [
      MediaViewerFile.bytes(_gif, name: 'a.gif'),
      MediaViewerFile.bytes(utf8.encode('hello'), name: 'a.txt'),
    ];
    Iterable<bool> shown() =>
        files.map((file) => copy.canRun(MediaViewerItem.file(file)));
    expect(shown(), [true, true]);

    // The own property hides the one every browser puts on the prototype.
    final navigator = web.window.navigator;
    globalContext.getProperty<JSObject>('Object'.toJS).callMethodVarArgs(
      'defineProperty'.toJS,
      [
        navigator,
        'clipboard'.toJS,
        JSObject()..setProperty('configurable'.toJS, true.toJS),
      ],
    );
    addTearDown(() => navigator.delete('clipboard'.toJS));

    expect(shown(), [false, false]);
  });
}
