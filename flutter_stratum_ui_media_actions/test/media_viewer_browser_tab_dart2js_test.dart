import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'media_viewer_browser_tab_probe_path.dart'
    if (dart.library.js_interop) 'media_viewer_browser_tab_probe.dart';

/// Chrome, where this machine has it.
String get _chrome =>
    Platform.environment['CHROME_EXECUTABLE'] ??
    (Platform.isMacOS
        ? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
        : '/usr/bin/google-chrome');

/// `flutter test --platform chrome` compiles with the debug compiler, which
/// keeps an object's hash where a release build does not. So this test compiles
/// the browser tab with dart2js, as a release build does.
void main() {
  test(
    'a release build opens a tab again after a tab has gone to its file, and '
    "releases a closed tab's address",
    () async {
      final folder = Directory.systemTemp.createTempSync('tab_probe');
      addTearDown(() {
        try {
          folder.deleteSync(recursive: true);
        } on FileSystemException catch (error) {
          // WORKAROUND: Chrome's helper processes write their profile after
          // Chrome exits; remove when killing Chrome ends them too.
          printOnFailure('$error');
        }
      });
      final compiled = await Process.run(
        '${Platform.environment['FLUTTER_ROOT']}/bin/dart',
        ['compile', 'js', '-O1', '-o', '${folder.path}/probe.js', probePath],
      );
      expect(compiled.exitCode, 0, reason: '${compiled.stdout}');

      final results = Completer<String>();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        final response = request.response;
        switch (request.uri.path) {
          case '/':
            response.headers.contentType = ContentType.html;
            response.write('<script src="probe.js"></script>');
          case '/probe.js':
            response.headers.contentType = ContentType(
              'text',
              'javascript',
              charset: 'utf-8',
            );
            await response.addStream(
              File('${folder.path}/probe.js').openRead(),
            );
          case '/result':
            results.complete(await utf8.decodeStream(request));
        }
        await response.close();
      });
      final chrome = await Process.start(_chrome, [
        '--headless=new',
        '--disable-gpu',
        '--disable-popup-blocking',
        '--no-first-run',
        '--no-default-browser-check',
        '--user-data-dir=${folder.path}/profile',
        'http://127.0.0.1:${server.port}/',
      ]);
      // Read, or Chrome stops once a pipe is full.
      unawaited(chrome.stdout.drain<void>());
      unawaited(chrome.stderr.drain<void>());
      addTearDown(() async {
        chrome.kill();
        await chrome.exitCode;
      });

      expect(
        (await results.future.timeout(const Duration(minutes: 1))).split('\n'),
        [
          'press 1 shown true navigated true',
          'press 2 shown true navigated true',
          'press 3 shown true navigated true',
          'press 4 shown true navigated true',
          'closed tab released true',
        ],
      );
    },
    skip: File(_chrome).existsSync() ? false : 'needs Chrome',
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
