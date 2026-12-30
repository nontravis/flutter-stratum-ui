// The program that media_viewer_browser_tab_dart2js_test compiles and runs in
// Chrome. It opens real tabs, lets each navigate to its file, and posts what
// happened to the test.
//
// It links dart:html as an app does that has a plugin built on it: dart2js then
// hashes a Window by a value kept on the window, which a tab that goes to its
// file loses. With no dart:html every JavaScript object hashes to 0.
// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_tab_web.dart';
import 'package:web/web.dart' as web;

Future<void> main() async {
  // Used, or dart2js leaves the library out.
  html.document.title = html.window.name ?? '';
  final windows = <web.Window>[];
  final released = <String>[];
  final open = (web.window as JSObject)['open']! as JSFunction;
  web.window.setProperty(
    'open'.toJS,
    ((JSString url, JSString target) {
      final answer = open.callAsFunction(web.window, url, target);
      if (answer case final window?) windows.add(window as web.Window);
      return answer;
    }).toJS,
  );
  final url = globalContext['URL']! as JSObject;
  final revoke = url['revokeObjectURL']! as JSFunction;
  url['revokeObjectURL'] = (JSString address) {
    released.add(address.toDart);
    revoke.callAsFunction(url, address);
  }.toJS;

  final results = <String>[];
  final addresses = <String>[];
  Future<void> press(int number) async {
    try {
      final isShown = openBrowserTab()!.show(
        Uint8List.fromList([104, 105]),
        mimeType: 'text/plain',
      );
      await Future<void>.delayed(const Duration(seconds: 1));
      addresses.add(windows.last.location.href);
      final isThere = addresses.last.startsWith('blob:');
      results.add('press $number shown $isShown navigated $isThere');
    } on Object catch (error) {
      results.add('press $number failed: $error');
    }
  }

  await press(1);
  await press(2);
  await press(3);
  windows.first.close();
  await press(4);
  results.add(
    'closed tab released '
    '${released.length == 1 && released.single == addresses.first}',
  );
  for (final window in windows) {
    window.close();
  }
  await web.window
      .fetch(
        'result'.toJS,
        web.RequestInit(method: 'POST', body: results.join('\n').toJS),
      )
      .toDart;
}
