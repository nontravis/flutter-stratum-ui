import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_clipboard_file.dart';
import 'package:flutter_test/flutter_test.dart';

const String _path = '/tmp/copy/a.zip';

final PlatformException _busy = PlatformException(
  code: '0',
  message: 'open clipboard failed',
);

void main() {
  /// Each call that reached the clipboard, in order.
  late List<String> calls;

  /// The answers in turn to each write, each read, and each emptying; the last
  /// one repeats. A read of null cannot ask the clipboard.
  late List<bool> writes;
  late List<List<String>?> reads;
  late List<bool> emptyings;

  late List<FlutterErrorDetails> reported;

  setUp(() {
    calls = [];
    writes = [true];
    reads = [
      [_path],
    ];
    emptyings = [true];
    reported = [];
  });

  T next<T>(List<T> answers) =>
      answers.length > 1 ? answers.removeAt(0) : answers.first;

  /// Puts the file on the clipboard under the test's own clock, and answers
  /// what was thrown once half a second has passed.
  Future<Object?> put(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.windows,
    String path = _path,
  }) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method != 'Clipboard.setData') return null;
        calls.add('empty');
        if (!next(emptyings)) throw _busy;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;

    Object? thrown;
    var isDone = false;
    unawaited(
      putFileOnClipboard(
        path,
        platform: platform,
        write: (_) async {
          calls.add('write');
          return next(writes);
        },
        read: () async {
          calls.add('read');
          return next(reads) ?? (throw _busy);
        },
      ).then(
        (_) => isDone = true,
        onError: (Object error) {
          thrown = error;
          return isDone = true;
        },
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    FlutterError.onError = onError;

    expect(isDone, isTrue, reason: 'the press waits half a second at most');
    return thrown;
  }

  testWidgets('a read back that cannot ask once is asked again, with no second '
      'write', (tester) async {
    reads = [
      null,
      [_path],
    ];

    expect(await put(tester), isNull);

    expect(calls, ['empty', 'write', 'read', 'read']);
    expect(reported, isEmpty);
  });

  testWidgets('a clipboard that can never be asked keeps the copy, and is '
      'reported silently', (tester) async {
    reads = [null];

    expect(await put(tester), isNull);

    expect(calls, ['empty', 'write', for (var i = 0; i < 5; i++) 'read']);
    expect(reported.single.silent, isTrue);
  });

  testWidgets('a clipboard that answers without the file is written again, and '
      'then fails', (tester) async {
    reads = [<String>[]];

    expect(await put(tester), isStateError);

    expect(calls, [
      for (var i = 0; i < 5; i++) ...['empty', 'write', 'read'],
    ]);
  });

  testWidgets('a write that answers false once is tried again on the emptied '
      'clipboard', (tester) async {
    writes = [false, true];

    expect(await put(tester), isNull);

    expect(calls, ['empty', 'write', 'write', 'read']);
  });

  testWidgets('a write that never goes through fails, whether or not the '
      'clipboard can be asked', (tester) async {
    writes = [false];
    reads = [null];

    expect(await put(tester), isStateError);

    expect(calls, ['empty', for (var i = 0; i < 5; i++) 'write']);
    expect(reported, isEmpty);
  });

  testWidgets(
    'an error that stopped every write is the one the press ends in',
    (tester) async {
      emptyings = [false];

      // The channel makes the error anew from its code and message.
      expect(
        await put(tester),
        isA<PlatformException>().having(
          (error) => error.message,
          'message',
          _busy.message,
        ),
      );

      expect(calls, [for (var i = 0; i < 5; i++) 'empty']);
    },
  );

  testWidgets('a clipboard too busy to be emptied once is emptied again', (
    tester,
  ) async {
    emptyings = [false, true];

    expect(await put(tester), isNull);

    expect(calls, ['empty', 'empty', 'write', 'read']);
  });

  testWidgets('a Linux path with idle slashes or a parent segment is found '
      'under the spelling the clipboard gives back', (tester) async {
    for (final path in ['/tmp//copy/./a.zip', '/tmp/other/../copy/a.zip']) {
      calls.clear();

      expect(
        await put(tester, platform: TargetPlatform.linux, path: path),
        isNull,
        reason: path,
      );

      expect(calls, ['write', 'read'], reason: path);
    }
  });

  testWidgets('macOS, which answers for itself, is written once', (
    tester,
  ) async {
    writes = [false];

    expect(await put(tester, platform: TargetPlatform.macOS), isStateError);

    expect(calls, ['write']);
  });
}
