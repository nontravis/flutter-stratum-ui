@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_tab_web.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_open_with_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

final Uint8List _bytes = Uint8List.fromList([1, 2, 3]);

/// Fails the test on any read, so an action that touches it is caught.
class _UnreadContext extends Fake implements BuildContext;

/// Stands in for a tab, since a test run has no press that may open one.
class _Window {
  new() {
    object
      ..setProperty('closed'.toJS, false.toJS)
      ..setProperty('opener'.toJS, web.window)
      ..setProperty('close'.toJS, (() => isClosed = true).toJS)
      ..setProperty(
        'location'.toJS,
        JSObject()..setProperty(
          'replace'.toJS,
          ((JSString url) => addresses.add(url.toDart)).toJS,
        ),
      );
  }

  final JSObject object = JSObject();
  final List<String> addresses = [];

  set isClosed(bool value) => object.setProperty('closed'.toJS, value.toJS);

  bool get isClosed => (object['closed']! as JSBoolean).toDart;

  bool get hasOpener => object['opener'] != null;
}

void main() {
  test(
    'the action opens a real tab that goes to its file, three times',
    () async {
      final open = (web.window as JSObject)['open']! as JSFunction;
      final windows = <web.Window>[];
      web.window.setProperty(
        'open'.toJS,
        ((JSString url, JSString target) {
          final answer = open.callAsFunction(web.window, url, target);
          if (answer case final window?) windows.add(window as web.Window);
          return answer;
        }).toJS,
      );
      addTearDown(() {
        web.window.delete('open'.toJS);
        for (final window in windows) {
          window.close();
        }
      });
      const action = MediaViewerOpenWithAction(
        platform: MediaViewerPlatform(isWeb: true),
      );
      final text = Uint8List.fromList([104, 105]);

      for (var press = 1; press <= 3; press++) {
        final outcome = await action.run(
          MediaViewerActionRun(
            context: _UnreadContext(),
            item: MediaViewerItem.file(
              MediaViewerFile.bytes(text, name: 'a.txt'),
            ),
            file: () async => text,
            anchor: Rect.zero,
          ),
        );
        await Future<void>.delayed(const Duration(seconds: 1));

        expect(
          outcome,
          const MediaViewerActionOutcome.done(),
          reason: '$press',
        );
        expect(
          windows.last.location.href,
          startsWith('blob:'),
          reason: '$press',
        );
      }
    },
  );

  test('the browser is asked once per type whether it may play it', () {
    final element = globalContext['HTMLMediaElement']! as JSObject;
    final prototype = element['prototype']! as JSObject;
    final canPlayType = prototype['canPlayType']! as JSFunction;
    final asked = <String>[];
    prototype['canPlayType'] = (web.HTMLMediaElement media, JSString type) {
      asked.add(type.toDart);
      return canPlayType.callAsFunction(media, type);
    }.toJSCaptureThis;
    addTearDown(() => prototype['canPlayType'] = canPlayType);

    for (var i = 0; i < 2; i++) {
      expect(canPlayInBrowser('video/webm'), isTrue);
      expect(canPlayInBrowser('video/x-flv'), isFalse);
    }

    expect(asked, ['video/webm', 'video/x-flv']);
  });

  group('with a tab that stands in', _withStandIns);
}

void _withStandIns() {
  /// Each call to `window.open`, and what it answers.
  late List<String> opens;
  late List<_Window?> windows;

  /// The blob type of each address made, and each address released.
  late List<String> types;
  late List<String> released;

  setUp(() {
    opens = [];
    windows = [];
    types = [];
    released = [];
    var next = 0;
    web.window.setProperty(
      'open'.toJS,
      ((JSString url, JSString target) {
        opens.add('${url.toDart} ${target.toDart}');
        return windows[next++]?.object;
      }).toJS,
    );
    final url = globalContext['URL']! as JSObject;
    final create = url['createObjectURL']! as JSFunction;
    final revoke = url['revokeObjectURL']! as JSFunction;
    url['createObjectURL'] = (web.Blob blob) {
      types.add(blob.type);
      return create.callAsFunction(url, blob);
    }.toJS;
    url['revokeObjectURL'] = (JSString address) {
      released.add(address.toDart);
      revoke.callAsFunction(url, address);
    }.toJS;
    addTearDown(() {
      url['createObjectURL'] = create;
      url['revokeObjectURL'] = revoke;
      web.window.delete('open'.toJS);
    });
  });

  test('a blocked tab answers none', () {
    windows = [null];

    expect(openBrowserTab(), isNull);
  });

  test('a tab opens empty with no way back to the app, then shows the file at '
      'an address of its type', () {
    final window = _Window();
    windows = [window];

    final tab = openBrowserTab()!;
    expect(opens, [' _blank']);
    expect(window.hasOpener, isFalse);
    expect(window.addresses, isEmpty);

    expect(tab.show(_bytes, mimeType: 'application/pdf'), isTrue);
    expect(window.addresses.single, startsWith('blob:'));
    expect(types, ['application/pdf']);
  });

  test('a tab the reader closed is shown nothing', () {
    final window = _Window();
    windows = [window];
    final tab = openBrowserTab()!;
    window.isClosed = true;

    expect(tab.show(_bytes, mimeType: 'application/pdf'), isFalse);
    expect(window.addresses, isEmpty);
    expect(types, isEmpty);
  });

  test('close closes the tab', () {
    final window = _Window();
    windows = [window];

    openBrowserTab()!.close();

    expect(window.isClosed, isTrue);
  });

  test("a closed tab's address is released at the next open, and an open "
      "tab's stays", () {
    final first = _Window();
    final second = _Window();
    windows = [first, second, _Window()];
    openBrowserTab()!.show(_bytes, mimeType: 'video/mp4');
    openBrowserTab()!.show(_bytes, mimeType: 'video/mp4');
    released.clear();
    first.isClosed = true;

    openBrowserTab();

    expect(released, first.addresses);
  });
}
