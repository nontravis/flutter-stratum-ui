@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_share_action.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

/// Fails the test on any read, so an action that touches it is caught.
class _UnreadContext extends Fake implements BuildContext;

final Uint8List _bytes = Uint8List.fromList([1, 2, 3]);

MediaViewerItem _item(String name, {String? mimeType}) => MediaViewerItem.file(
  MediaViewerFile.load(
    (_) => throw StateError('asked for the file'),
    name: name,
    mimeType: mimeType,
  ),
);

void main() {
  const action = MediaViewerShareAction();
  final navigator = web.window.navigator;

  /// The name, type, and content of each file the browser's sheet was given.
  late List<(String, String, List<int>)> shared;

  /// The name of the error the browser refuses a share with, if any.
  String? refusal;

  /// Puts [value] over the browser's own property of that [name], which a test
  /// run may lack or may not call.
  void put(String name, JSAny? value) {
    globalContext.getProperty<JSObject>('Object'.toJS).callMethodVarArgs(
      'defineProperty'.toJS,
      [
        navigator,
        name.toJS,
        JSObject()
          ..setProperty('configurable'.toJS, true.toJS)
          ..setProperty('value'.toJS, value),
      ],
    );
    addTearDown(() => navigator.delete(name.toJS));
  }

  void pressIs({required bool fresh}) {
    put('userActivation', JSObject()..setProperty('isActive'.toJS, fresh.toJS));
  }

  Future<JSAny?> take(web.ShareData data) async {
    final file = data.files.toDart.single;
    final buffer = await file.arrayBuffer().toDart;
    shared.add((file.name, file.type, buffer.toDart.asUint8List()));
    return null;
  }

  setUp(() {
    shared = [];
    refusal = null;
    pressIs(fresh: true);
    // A browser that tells which types it shares. Chrome says yes to every
    // type and refuses at the press, which the last tests cover.
    put(
      'canShare',
      ((web.ShareData data) =>
              data.files.toDart.single.type != '' &&
              !data.files.toDart.single.name.endsWith('.exe'))
          .toJS,
    );
    put(
      'share',
      ((web.ShareData data) {
        if (refusal == null) return take(data).toJS;
        return JSPromise<JSAny?>(
          ((JSFunction resolve, JSFunction reject) {
            reject.callAsFunction(null, web.DOMException('refused', refusal!));
          }).toJS,
        );
      }).toJS,
    );
  });

  MediaViewerActionRun runOf(
    MediaViewerItem item, {
    Future<Uint8List> Function()? file,
  }) => MediaViewerActionRun(
    context: _UnreadContext(),
    item: item,
    file: file ?? () async => _bytes,
    anchor: Rect.zero,
  );

  /// Collects what the action reports instead of failing the test.
  List<FlutterErrorDetails> collectReports() {
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);
    return reported;
  }

  test('Share shows for a file the browser takes, without loading it', () {
    expect(action.canRun(_item('a.png')), isTrue);
    expect(action.canRun(_item('setup.exe')), isFalse);
  });

  test('Share hides in a browser that shares no files', () {
    put('canShare', null);

    expect(action.canRun(_item('a.png')), isFalse);
  });

  test("the browser's sheet gets the cleaned name, the type of the final "
      'extension, and only the bytes of the file', () async {
    final view = Uint8List.sublistView(
      Uint8List.fromList([9, 9, 1, 2, 3, 9]),
      2,
      5,
    );

    final outcome = await action.run(
      runOf(
        _item('../holiday.hta', mimeType: 'image/gif'),
        file: () async => view,
      ),
    );

    expect(outcome, const MediaViewerActionOutcome.done());
    expect(shared.single.$1, 'holiday.hta.gif');
    expect(shared.single.$2, 'image/gif');
    expect(shared.single.$3, _bytes);
  });

  test('a closed sheet ends as cancelled', () async {
    refusal = 'AbortError';

    expect(
      await action.run(runOf(_item('a.png'))),
      const MediaViewerActionOutcome.cancelled(),
    );
  });

  test('a press that ran out while the file loaded fails, and its Retry shares '
      'without loading the file again', () async {
    final reported = collectReports();
    var loads = 0;
    final run = runOf(
      _item('a.png'),
      file: () async {
        loads++;
        return _bytes;
      },
    );
    pressIs(fresh: false);
    refusal = 'NotAllowedError';

    expect(await action.run(run), isA<MediaViewerActionFailed>());
    expect(reported.single.silent, isTrue);

    pressIs(fresh: true);
    refusal = null;
    expect(await action.run(run), const MediaViewerActionOutcome.done());
    expect(shared, hasLength(1));
    expect(loads, 1);
  });

  test('a file the browser refuses on a fresh press does not fit, so no Retry '
      'is offered', () async {
    collectReports();
    refusal = 'NotAllowedError';

    expect(
      await action.run(runOf(_item('a.png'))),
      const MediaViewerActionOutcome.unsupported(),
    );
  });

  test('any other refusal, such as a sheet already open, fails', () async {
    collectReports();
    refusal = 'InvalidStateError';

    expect(
      await action.run(runOf(_item('a.png'))),
      isA<MediaViewerActionFailed>(),
    );
  });
}
