@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_download_action.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

/// Fails the test on any read, so an action that touches it is caught.
class _UnreadContext extends Fake implements BuildContext;

final Uint8List _bytes = Uint8List.fromList([1, 2, 3]);

void main() {
  /// The name and the blob type of each download the browser was asked for.
  late List<String> downloads;

  setUp(() {
    downloads = [];
    var type = '';
    final url = globalContext['URL']! as JSObject;
    final create = url['createObjectURL']! as JSFunction;
    url['createObjectURL'] = (web.Blob blob) {
      type = blob.type;
      return create.callAsFunction(url, blob);
    }.toJS;
    // The click is noted in place of the browser's own, so no file lands on
    // the machine.
    final links = globalContext['HTMLAnchorElement']! as JSObject;
    final link = links['prototype']! as JSObject;
    link['click'] = (web.HTMLAnchorElement link) {
      downloads.add('${link.download} $type');
    }.toJSCaptureThis;
    addTearDown(() {
      url['createObjectURL'] = create;
      link.delete('click'.toJS);
    });
  });

  test('a Download hands the browser a listed type only', () async {
    for (final (name, mimeType) in [
      ('a.png', 'image/png'),
      ('a.pdf', 'application/pdf'),
      ('a.html', 'text/html'),
      ('a.svg', 'image/svg+xml'),
      ('a', 'image/é'),
      ('b', 'image/png,text/html'),
    ]) {
      final outcome = await const MediaViewerDownloadAction().run(
        MediaViewerActionRun(
          context: _UnreadContext(),
          item: MediaViewerItem.file(
            MediaViewerFile.bytes(_bytes, name: name, mimeType: mimeType),
          ),
          file: () async => _bytes,
          anchor: Rect.zero,
        ),
      );
      expect(outcome, const MediaViewerActionOutcome.done());
    }

    expect(downloads, [
      'a.png image/png',
      'a.pdf application/pdf',
      'a.html application/octet-stream',
      'a.svg application/octet-stream',
      'a application/octet-stream',
      'b application/octet-stream',
    ]);
  });
}
