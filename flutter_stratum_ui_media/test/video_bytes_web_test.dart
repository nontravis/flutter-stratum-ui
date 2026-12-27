@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/src/video_bytes_web.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

import 'fake_video.dart';

Future<bool> _answers(String address) async {
  try {
    final response = await web.window.fetch(address.toJS).toDart;
    return response.ok;
  } on Object {
    return false;
  }
}

void main() {
  test(
    'bytes become a blob address of their type, revoked on request',
    () async {
      final address = await createVideoAddress(
        Uint8List.fromList([1, 2, 3]),
        'video/mp4',
      );

      expect(address, startsWith('blob:'));
      final response = await web.window.fetch(address.toJS).toDart;
      expect(response.headers.get('content-type'), 'video/mp4');

      await revokeVideoAddress(address);

      expect(await _answers(address), isFalse);
    },
  );

  testWidgets("a controller's blob address goes when it is disposed of", (
    tester,
  ) async {
    final engine = installVideoFakes().engine;
    final controller = makeVideo(
      source: MediaSource.bytes(Uint8List(3), mimeType: 'video/webm'),
      isWeb: true,
    );
    await controller.load();
    final address = engine.source.uri!;
    expect(address, startsWith('blob:'));
    expect(await tester.runAsync(() => _answers(address)), isTrue);

    await endVideo(tester, controller);

    expect(await tester.runAsync(() => _answers(address)), isFalse);
  });
}
