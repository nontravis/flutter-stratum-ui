import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_copy_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_file_name.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:flutter_test/flutter_test.dart';

import 'hidden_picture.dart';
import 'own_temp_folder.dart';

/// Fails the test on any read, so an action that touches it is caught.
class _UnreadContext extends Fake implements BuildContext;

/// The main package's default theme, which the viewer reads.
final StratumThemeSet _themes = StratumThemeSet.fromConfig(
  StratumThemeConfig.parse(
    base: StratumThemeSource(
      id: 'stratum-default',
      folder: 'packages/flutter_stratum_ui/assets/themes/default',
      yaml: File('../flutter_stratum_ui/assets/themes/default/theme.yaml')
          .readAsStringSync(),
    ),
  ),
);

/// A 1x1 GIF, a picture that is not already a PNG.
final Uint8List _gif = base64Decode(
  'R0lGODlhAQABAIAAAP///wAAACH5BAEAAAAALAAAAAABAAEAAAICRAEAOw==',
);

const List<int> _pngSignature = [0x89, 0x50, 0x4E, 0x47];

/// A one-color PNG of the given size.
Future<Uint8List> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(const Color(0xFF336699), BlendMode.src);
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// A GIF of the given screen with two 1x1 frames, under 100 bytes.
Uint8List _animatedGif(int width, int height) {
  const frame = [0x2C, 0, 0, 0, 0, 1, 0, 1, 0, 0, 2, 2, 0x44, 0x01, 0];
  return Uint8List.fromList([
    ...ascii.encode('GIF89a'),
    width & 0xFF,
    width >> 8,
    height & 0xFF,
    height >> 8,
    ...[0x80, 0, 0, 0xFF, 0xFF, 0xFF, 0, 0, 0],
    ...frame,
    ...frame,
    0x3B,
  ]);
}

/// The width and height a PNG's header declares.
(int, int) _sizeOf(Uint8List png) {
  final header = ByteData.sublistView(png, 16, 24);
  return (header.getUint32(0), header.getUint32(4));
}

MediaViewerItem _item(String name, Uint8List bytes) =>
    MediaViewerItem.file(MediaViewerFile.bytes(bytes, name: name));

String _nameOf(String path) => path.split(Platform.pathSeparator).last;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Uint8List> pictures;
  late List<String> strings;
  Exception? error;

  /// The path of each file put on the clipboard, and what the file held.
  late List<String> files;
  late List<List<int>> contents;

  /// The name of each file marked as come from the internet.
  late List<String> marked;

  /// What the plugin answers when it is asked to take a file.
  late Future<bool> Function() onWriteFiles;

  /// The paths the clipboard reads back, which [onReadFiles] may change.
  late List<String> held;
  List<String> Function(List<String> held)? onReadFiles;

  /// Each call that reaches the clipboard, in order.
  late List<String> calls;

  useOwnTempFolder();

  setUp(() {
    pictures = [];
    strings = [];
    error = null;
    files = [];
    contents = [];
    marked = [];
    onWriteFiles = () async => true;
    held = [];
    onReadFiles = null;
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            strings.add((call.arguments as Map)['text'] as String);
            calls.add('text');
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  MediaViewerCopyAction copy({
    TargetPlatform platform = TargetPlatform.macOS,
    bool isWeb = false,
  }) => MediaViewerCopyAction(
    writeImage: (bytes) async {
      if (error case final error?) throw error;
      pictures.add(bytes);
    },
    writeWebImage: (png) async {
      pictures.add(await png);
      if (error case final error?) throw error;
    },
    writeFiles: (paths) {
      final path = paths.single;
      files.add(path);
      final onDisk = platform == TargetPlatform.linux
          ? Uri.parse('file://$path').toFilePath()
          : path;
      contents.add(File(onDisk).readAsBytesSync());
      calls.add('write');
      held = [onDisk];
      return onWriteFiles();
    },
    readFiles: () async {
      calls.add('read');
      return onReadFiles?.call(held) ?? held;
    },
    markDownloaded: (path) async => marked.add(_nameOf(path)),
    platform: MediaViewerPlatform(isWeb: isWeb, targetPlatform: platform),
  );

  Future<MediaViewerActionOutcome> run(
    MediaViewerCopyAction action,
    MediaViewerItem item,
    Uint8List bytes,
  ) => action.run(
    MediaViewerActionRun(
      context: _UnreadContext(),
      item: item,
      file: () async => bytes,
      anchor: Rect.zero,
    ),
  );

  test('Copy writes a picture file to the clipboard as a picture and a text '
      'file as a string', () async {
    const done = MediaViewerActionOutcome.done();
    final text = utf8.encode('สวัสดี');

    expect(await run(copy(), _item('a.gif', _gif), _gif), done);
    expect(await run(copy(), _item('a.txt', text), text), done);

    expect(pictures.single.take(4), _pngSignature);
    expect(strings, ['สวัสดี']);
  });

  test('every platform gets a picture as PNG', () async {
    final actions = [
      copy(platform: TargetPlatform.android),
      copy(platform: TargetPlatform.iOS),
      copy(),
      copy(platform: TargetPlatform.windows),
      copy(isWeb: true),
    ];

    for (final action in actions) {
      expect(
        await run(action, _item('a.webp', _gif), _gif),
        const MediaViewerActionOutcome.done(),
      );
    }

    expect(pictures, hasLength(actions.length));
    for (final picture in pictures) {
      expect(picture.take(4), _pngSignature);
    }
  });

  test('a picture with a good header and a broken body is copied as the file, '
      'and on the web reaches no clipboard', () async {
    // The first 24 bytes of a 1x1 PNG.
    final broken = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAAB');
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {};
    addTearDown(() => FlutterError.onError = onError);
    expect(canDecodeMediaPicture(broken), isTrue);

    for (final action in [
      copy(platform: TargetPlatform.iOS),
      copy(),
      copy(platform: TargetPlatform.windows),
    ]) {
      expect(
        await run(action, _item('a.png', broken), broken),
        const MediaViewerActionOutcome.done(),
      );
    }
    expect(
      await run(copy(isWeb: true), _item('a.png', broken), broken),
      const MediaViewerActionOutcome.unsupported(),
    );

    expect(pictures, isEmpty);
    expect(contents, [broken, broken, broken]);
  });

  test('a picture that names a smaller size than it holds is copied as the '
      'file, never decoded past the budget', () async {
    final hidden = hiddenPicture(9000);
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {};
    addTearDown(() => FlutterError.onError = onError);
    expect(canDecodeMediaPicture(hidden), isTrue);

    expect(
      await run(copy(), _item('a.png', hidden), hidden),
      const MediaViewerActionOutcome.done(),
    );

    expect(pictures, isEmpty);
    expect(contents, [hidden]);
  }, testOn: 'mac-os');

  test('a phone copies a large photo smaller, at no more than 16 megapixels, '
      'and a desktop copies it whole', () async {
    final photo = await _png(5000, 4000);

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      await run(copy(platform: platform), _item('a.png', photo), photo);
    }

    for (final phonePicture in pictures.take(2)) {
      final (width, height) = _sizeOf(phonePicture);
      expect(width * height, lessThanOrEqualTo(16 * 1000 * 1000));
      expect(width * height, greaterThan(15 * 1000 * 1000));
      expect(width / height, closeTo(1.25, 0.01));
    }
    expect(_sizeOf(pictures.last), (5000, 4000));
    // Encoding 20 megapixels twice is slow on a busy machine.
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the web starts the write before the file arrives, and a refusal fails '
      'the copy', () async {
    final file = Completer<Uint8List>();
    final written = <Future<Uint8List>>[];
    final refused = Exception('NotAllowedError');
    final reported = <Object>[];
    final onError = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    addTearDown(() => FlutterError.onError = onError);

    final outcome =
        MediaViewerCopyAction(
          writeWebImage: (png) {
            written.add(png..ignore());
            return Future.error(refused);
          },
          platform: const MediaViewerPlatform(
            isWeb: true,
            targetPlatform: TargetPlatform.macOS,
          ),
        ).run(
          MediaViewerActionRun(
            context: _UnreadContext(),
            item: _item('a.png', _gif),
            file: () => file.future,
            anchor: Rect.zero,
          ),
        );

    // No time has passed, so the browser still counts the press.
    expect(written, hasLength(1));
    expect(await outcome, MediaViewerActionOutcome.failed(refused));
    expect(reported, [same(refused)]);
  });

  test('Copy shows for every file in an app, and on the web for a picture or '
      'a text only', () {
    final names = [
      'a.png',
      'a.md',
      'a.pdf',
      'a.mp4',
      'a.mp3',
      'a.zip',
      'a.exe',
    ];

    for (final platform in TargetPlatform.values) {
      for (final name in names) {
        expect(
          copy(platform: platform).canRun(_item(name, _gif)),
          isTrue,
          reason: '${platform.name} $name',
        );
      }
      expect(
        names.where(
          (name) =>
              copy(platform: platform, isWeb: true).canRun(_item(name, _gif)),
        ),
        ['a.png', 'a.md'],
        reason: platform.name,
      );
    }
  });

  test(
    'on the web, Copy hides for a text whose known size is over the cap',
    () {
      const cap = 8 * 1024 * 1024;
      MediaViewerItem declared(int byteSize, {String name = 'a.txt'}) =>
          MediaViewerItem.file(
            MediaViewerFile.load(
              (_) async => Uint8List(0),
              name: name,
              byteSize: byteSize,
            ),
          );
      final web = copy(isWeb: true);

      expect(web.canRun(declared(cap)), isTrue);
      expect(web.canRun(declared(cap + 1)), isFalse);
      // Bytes in memory have a size of their own, whatever is declared.
      expect(web.canRun(_item('a.txt', Uint8List(cap + 1))), isFalse);
      // A picture has no byte limit.
      expect(web.canRun(declared(cap + 1, name: 'a.png')), isTrue);
    },
  );

  test('Copy leaves its success text to the viewer', () async {
    final labels = await StratumLabels.delegate.load(const Locale('en'));
    expect(copy().successText(labels), isNull);
  });

  testWidgets("a copied file shows the app's own copied text", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: _themes,
          themeMode: ThemeMode.light,
          child: StratumToastHost(child: child!),
        ),
        home: const SizedBox.expand(),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byType(SizedBox).first),
        items: [_item('a.txt', utf8.encode('hello'))],
        actions: [MediaViewerAction.ready(copy())],
        copiedLabel: 'Taken',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Copy'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(strings, ['hello']);
    expect(find.text('Taken'), findsOneWidget);
    expect(find.text('Copied'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  test('a refused clipboard fails the copy, and a text that is no UTF-8 is '
      'copied as the file', () async {
    error = Exception('refused');
    final latin1Bytes = Uint8List.fromList([0xE9, 0x20]);
    final reported = <Object>[];
    final onError = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    addTearDown(() => FlutterError.onError = onError);

    expect(
      await run(copy(), _item('a.png', _gif), _gif),
      MediaViewerActionOutcome.failed(error!),
    );
    expect(
      await run(copy(), _item('a.txt', latin1Bytes), latin1Bytes),
      const MediaViewerActionOutcome.done(),
    );
    expect(
      await run(copy(isWeb: true), _item('a.txt', latin1Bytes), latin1Bytes),
      const MediaViewerActionOutcome.unsupported(),
    );
    expect(strings, isEmpty);
    expect(files.map(_nameOf), ['a.txt']);
    expect(contents, [latin1Bytes]);
    expect(reported, [same(error), isA<MediaViewerRefusal>()]);
  });

  test('a picture that is no picture, or over the decode budget, is copied as '
      'the file, and on the web reaches no clipboard', () async {
    final reported = <Object>[];
    final onError = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    addTearDown(() => FlutterError.onError = onError);
    // A PNG header declaring 20000 x 20000 pixels, and bytes of no picture.
    final huge = base64Decode('iVBORw0KGgoAAAANSUhEUgAATiAAAE4g');
    final noPicture = utf8.encode('not a picture');

    // An Android app's copy goes to its cache folder, tested on its own.
    for (final action in [
      copy(platform: TargetPlatform.iOS),
      copy(),
      copy(platform: TargetPlatform.windows),
      copy(isWeb: true),
    ]) {
      for (final bytes in [huge, noPicture]) {
        contents.clear();
        expect(
          await run(action, _item('a.png', bytes), bytes),
          action.platform.isWeb
              ? const MediaViewerActionOutcome.unsupported()
              : const MediaViewerActionOutcome.done(),
          reason:
              '${action.platform.targetPlatform.name} '
              'web ${action.platform.isWeb}',
        );
        expect(contents, action.platform.isWeb ? isEmpty : [bytes]);
      }
    }

    expect(pictures, isEmpty);
    expect(reported, hasLength(2));
  });

  test('a text over the byte cap is copied as the file, and on the web does '
      'not fit and is not read when its size is known', () async {
    const otherCap = 8 * 1024 * 1024;
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {};
    addTearDown(() => FlutterError.onError = onError);

    for (final (platform, isWeb) in [
      (TargetPlatform.iOS, false),
      // A browser on Android is no Android app.
      (TargetPlatform.android, true),
    ]) {
      final action = copy(platform: platform, isWeb: isWeb);
      final fits = Uint8List(otherCap)..fillRange(0, otherCap, 0x61);
      final over = Uint8List(otherCap + 1)..fillRange(0, otherCap + 1, 0x61);
      files.clear();
      strings.clear();

      expect(
        await run(action, _item('a.txt', fits), fits),
        const MediaViewerActionOutcome.done(),
      );
      expect(
        await run(action, _item('a.txt', over), over),
        isWeb
            ? const MediaViewerActionOutcome.unsupported()
            : const MediaViewerActionOutcome.done(),
      );

      expect(strings.map((text) => text.length), [otherCap]);
      expect(files.map(_nameOf), isWeb ? isEmpty : ['a.txt']);
    }

    var isRead = false;
    final outcome = await copy(isWeb: true).run(
      MediaViewerActionRun(
        context: _UnreadContext(),
        item: MediaViewerItem.file(
          MediaViewerFile.bytes(
            Uint8List(0),
            name: 'a.txt',
            byteSize: otherCap + 1,
          ),
        ),
        file: () async {
          isRead = true;
          return Uint8List(0);
        },
        anchor: Rect.zero,
      ),
    );
    expect(outcome, const MediaViewerActionOutcome.unsupported());
    expect(isRead, isFalse);
  });

  test('a file this package refuses is reported as silent, a plugin failure '
      "aloud, and the loader's own not at all", () async {
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);
    final latin1Bytes = Uint8List.fromList([0xE9, 0x20]);
    final longText = Uint8List(8 * 1024 * 1024 + 1);
    final noPicture = utf8.encode('not a picture');
    final broken = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAAB');
    final android = copy(platform: TargetPlatform.android);
    final web = copy(isWeb: true);

    for (final (name, bytes) in [
      ('a.txt', latin1Bytes),
      ('a.txt', longText),
      ('a.png', noPicture),
      ('a.png', broken),
    ]) {
      await run(web, _item(name, bytes), bytes);
    }
    for (final action in [android, web]) {
      final offline = Exception('offline');
      expect(
        await action.run(
          MediaViewerActionRun(
            context: _UnreadContext(),
            item: _item('a.png', _gif),
            file: () async => throw offline,
            anchor: Rect.zero,
          ),
        ),
        MediaViewerActionOutcome.failed(offline),
      );
    }
    error = Exception('no file provider');
    await run(android, _item('a.gif', _gif), _gif);

    expect(reported.map((details) => details.silent), [
      true,
      true,
      true,
      true,
      false,
    ]);
  });

  test('a phone copies a large animated picture smaller too', () async {
    final animated = _animatedGif(5000, 4000);
    expect(animated.length, lessThan(100));

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      pictures.clear();

      expect(
        await run(copy(platform: platform), _item('a.gif', animated), animated),
        const MediaViewerActionOutcome.done(),
      );

      final (width, height) = _sizeOf(pictures.single);
      expect(width * height, lessThanOrEqualTo(16 * 1000 * 1000));
      expect(width * height, greaterThan(15 * 1000 * 1000));
      expect(width / height, closeTo(1.25, 0.01));
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('off the web no side of a copied picture passes 8192 pixels, and the '
      'shape is kept', () async {
    final long = await _png(100, 9000);
    final animated = _animatedGif(9000, 100);

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.windows,
    ]) {
      final action = copy(platform: platform);
      pictures.clear();

      await run(action, _item('a.png', long), long);
      await run(action, _item('a.gif', animated), animated);

      expect(pictures.map(_sizeOf), [
        (91, 8192),
        (8192, 91),
      ], reason: platform.name);
    }

    pictures.clear();
    await run(copy(isWeb: true), _item('a.png', long), long);

    expect(_sizeOf(pictures.single), (100, 9000));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('an empty text file is copied as the file, and on the web reaches no '
      'clipboard', () async {
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {};
    addTearDown(() => FlutterError.onError = onError);
    // A file of a byte order mark alone holds no text either.
    for (final bytes in [
      Uint8List(0),
      Uint8List.fromList([0xEF, 0xBB, 0xBF]),
    ]) {
      files.clear();

      expect(
        await run(copy(), _item('a.txt', bytes), bytes),
        const MediaViewerActionOutcome.done(),
      );
      expect(files.map(_nameOf), ['a.txt']);
      expect(
        await run(copy(isWeb: true), _item('a.txt', bytes), bytes),
        const MediaViewerActionOutcome.unsupported(),
      );
    }

    expect(strings, isEmpty);
  });

  group('the file itself', () {
    const done = MediaViewerActionOutcome.done();

    List<FlutterErrorDetails> collectReports() {
      final reported = <FlutterErrorDetails>[];
      final onError = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = onError);
      return reported;
    }

    test('is put on the clipboard as a private copy under the cleaned name, '
        'for a PDF, a clip, and a program alike', () async {
      for (final name in ['../a.pdf', 'b\u202E.mp4', 'setup.exe']) {
        expect(await run(copy(), _item(name, _gif), _gif), done);
      }

      expect(files.map(_nameOf), ['a.pdf', 'b.mp4', 'setup.exe']);
      expect(contents, everyElement(_gif));
      expect(strings, isEmpty);
      expect(pictures, isEmpty);
    });

    test('is what a picture is on Linux, where its address is encoded, so a '
        'space and a Thai name pass', () async {
      expect(
        await run(
          copy(platform: TargetPlatform.linux),
          _item('รูป a#1.png', _gif),
          _gif,
        ),
        done,
      );

      expect(pictures, isEmpty);
      expect(files.single, isNot(contains(' ')));
      expect(files.single, isNot(contains('#')));
      expect(
        _nameOf(Uri.parse('file://${files.single}').toFilePath()),
        'รูป a#1.png',
      );
    });

    test('carries the internet mark on Windows and macOS only', () async {
      for (final platform in [
        TargetPlatform.windows,
        TargetPlatform.macOS,
        TargetPlatform.iOS,
        TargetPlatform.linux,
      ]) {
        await run(
          copy(platform: platform),
          _item('${platform.name}.exe', _gif),
          _gif,
        );
      }

      expect(marked, ['windows.exe', 'macOS.exe']);
    });

    test('is still copied when its drive takes no mark, and the failure is '
        'reported', () async {
      final reported = collectReports();
      final action = MediaViewerCopyAction(
        writeFiles: (paths) async {
          files.addAll(paths);
          return true;
        },
        readFiles: () async => files,
        markDownloaded: (_) async => throw const FileSystemException('no'),
        platform: const MediaViewerPlatform(
          targetPlatform: TargetPlatform.windows,
        ),
      );

      expect(await run(action, _item('a.zip', _gif), _gif), done);

      expect(files, hasLength(1));
      expect(reported.single.silent, isTrue);
    });

    test('of a path file is made without holding the file in memory', () async {
      final folder = Directory.systemTemp.createTempSync('origin');
      addTearDown(() => folder.deleteSync(recursive: true));
      final origin = File('${folder.path}/a.zip')..writeAsBytesSync(_gif);
      var reads = 0;

      final outcome = await copy().run(
        MediaViewerActionRun(
          context: _UnreadContext(),
          item: MediaViewerItem.file(
            MediaViewerFile.path(origin.path, name: 'a.zip'),
          ),
          file: () async {
            reads++;
            return _gif;
          },
          anchor: Rect.zero,
        ),
      );

      expect(outcome, done);
      expect(files.single, isNot(origin.path));
      expect(contents.single, _gif);
      expect(reads, 0);
    });

    test('that the clipboard does not take fails the copy, leaves no copy '
        'behind, and keeps the one before', () async {
      final reported = collectReports();
      await run(copy(), _item('a.zip', _gif), _gif);
      onWriteFiles = () async => false;

      final outcome = await run(copy(), _item('b.zip', _gif), _gif);

      expect(outcome, isA<MediaViewerActionFailed>());
      expect(File(files.first).existsSync(), isTrue);
      expect(File(files.last).parent.existsSync(), isFalse);
      expect('${reported.single.exception}', isNot(contains('b.zip')));
      expect(reported.single.silent, isFalse);
    });

    test('is put on an emptied clipboard on Windows, whose plugin keeps what '
        'the clipboard held, and only once the copy is made', () async {
      await run(
        copy(platform: TargetPlatform.windows),
        _item('a.zip', _gif),
        _gif,
      );

      expect(calls, ['text', 'write', 'read']);
      expect(strings, ['']);

      calls.clear();
      final reported = collectReports();
      final outcome = await copy(platform: TargetPlatform.windows).run(
        MediaViewerActionRun(
          context: _UnreadContext(),
          item: const MediaViewerItem.file(
            MediaViewerFile.path('/no/such/a.zip', name: 'a.zip'),
          ),
          file: () async => _gif,
          anchor: Rect.zero,
        ),
      );

      expect(outcome, isA<MediaViewerActionFailed>());
      expect(calls, isEmpty, reason: 'the old clipboard is kept');
      expect(reported, hasLength(1));
    });

    test('fails the copy on Windows and Linux when the clipboard does not '
        'read it back', () async {
      collectReports();
      for (final answer in [
        <String>[],
        ['/another/file'],
      ]) {
        onReadFiles = (_) => answer;
        for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
          expect(
            await run(copy(platform: platform), _item('a.zip', _gif), _gif),
            isA<MediaViewerActionFailed>(),
            reason: '${platform.name} $answer',
          );
          expect(File(held.single).parent.existsSync(), isFalse);
        }
      }
    });

    test('stays, and reads as copied, when the clipboard can never be asked '
        'for it', () async {
      final reported = collectReports();
      onReadFiles = (_) => throw PlatformException(code: '0');

      expect(
        await run(
          copy(platform: TargetPlatform.windows),
          _item('a.zip', _gif),
          _gif,
        ),
        done,
      );

      expect(File(files.single).existsSync(), isTrue);
      expect(reported.single.silent, isTrue);
    });

    test('is not read back where the plugin names its own failure, or cannot '
        'be asked', () async {
      onReadFiles = (_) => [];
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        calls.clear();

        expect(
          await run(copy(platform: platform), _item('a.zip', _gif), _gif),
          done,
        );
        expect(calls, ['write'], reason: platform.name);
      }
    });

    test('goes at the next copy of a file, and stays through a copy of text '
        'or a picture', () async {
      await run(copy(), _item('a.zip', _gif), _gif);
      final first = File(files.single);

      final text = utf8.encode('hi');
      await run(copy(), _item('a.txt', text), text);
      await run(copy(), _item('a.gif', _gif), _gif);
      expect(first.existsSync(), isTrue);

      await run(copy(), _item('b.zip', _gif), _gif);
      expect(first.parent.existsSync(), isFalse);
      expect(File(files.last).existsSync(), isTrue);
    });

    test('stays when a copy that started earlier ends later', () async {
      final gates = [Completer<bool>(), Completer<bool>()];
      var asked = 0;
      onWriteFiles = () => gates[asked++].future;
      Future<void> askedFor(int count) async {
        while (files.length < count) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      }

      final first = run(copy(), _item('a.zip', _gif), _gif);
      await askedFor(1);
      final second = run(copy(), _item('b.zip', _gif), _gif);
      await askedFor(2);
      // The later write answers first, while the earlier still runs.
      gates[1].complete(true);
      await second;
      expect(File(files[0]).existsSync(), isTrue);
      gates[0].complete(true);
      await first;

      expect(File(files[1]).existsSync(), isTrue);
    });

    test('that is gone once the clipboard has it fails the copy', () async {
      collectReports();
      onWriteFiles = () async {
        File(files.last).parent.deleteSync(recursive: true);
        return true;
      };

      expect(
        await run(copy(), _item('a.zip', _gif), _gif),
        isA<MediaViewerActionFailed>(),
      );
    });

    test('of another process stays while it is young, since it may still be '
        'filled, and goes at a later copy', () async {
      await run(copy(), _item('a.zip', _gif), _gif);
      final other = Directory('${File(files.single).parent.path}other')
        ..createSync();

      await run(copy(), _item('b.zip', _gif), _gif);
      expect(other.existsSync(), isTrue);

      await clipPrivateCopy(
        name: 'c.zip',
        path: null,
        bytes: _gif,
        put: (_) async {},
        now: DateTime.now().add(const Duration(minutes: 10)),
      );
      expect(other.existsSync(), isFalse);
    });

    test("has its name cut on Windows to what its folder's path leaves, mark "
        'and all, with the extension kept', () async {
      final long = '${'a' * 240}.pdf';

      await run(
        copy(platform: TargetPlatform.windows),
        _item(long, _gif),
        _gif,
      );
      await run(copy(), _item(long, _gif), _gif);

      expect('${files.first}:Zone.Identifier'.length, 259);
      expect(_nameOf(files.first), matches(RegExp(r'^a+\.pdf$')));
      expect(_nameOf(files.last), long);
      // 259 less the folder, the separator, the mark, and the extension leaves
      // 9 units, which hold four faces of two units each.
      expect(
        fitWindowsPath('${'😀' * 40}.pdf', folderPath: 'c' * 229),
        '${'😀' * 4}.pdf',
      );
      expect(fitWindowsPath('a.pdf', folderPath: 'c' * 229), 'a.pdf');
    });

    test('goes when the app asks for its copies to be removed', () async {
      await run(copy(), _item('a.zip', _gif), _gif);

      await MediaViewerActions.removeOpenedCopies();

      expect(File(files.single).parent.existsSync(), isFalse);
    });

    test('goes a day later when Download saves a file by its path', () async {
      await run(copy(), _item('a.zip', _gif), _gif);
      final copied = File(files.single);
      final folder = Directory.systemTemp.createTempSync('own');
      final own = File('${folder.path}/a.txt')..writeAsBytesSync(_gif);
      Future<void> saveAfter(Duration age) =>
          withPrivateCopy(own.path, (_) async {}, now: DateTime.now().add(age));

      await saveAfter(const Duration(hours: 23));
      expect(copied.existsSync(), isTrue);
      await saveAfter(const Duration(days: 2));
      expect(copied.parent.existsSync(), isFalse);
    });

    test("sits in an Android app's cache folder, which the clipboard's file "
        'provider maps, and goes from there too', () async {
      final cache = Directory.systemTemp.createTempSync('cache');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      messenger.setMockMethodCallHandler(channel, (_) async => cache.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final android = copy(platform: TargetPlatform.android);

      await run(android, _item('a.zip', _gif), _gif);
      expect(File(files.single).parent.parent.path, cache.path);

      await run(android, _item('b.zip', _gif), _gif);
      expect(File(files.first).parent.existsSync(), isFalse);

      await removeOpenedCopies(isAndroid: true);
      expect(File(files.last).parent.existsSync(), isFalse);

      await run(android, _item('c.zip', _gif), _gif);
      await sharePrivateCopy(
        name: 'a.txt',
        path: null,
        bytes: _gif,
        share: (_) async => false,
        isKept: (isKept) => isKept,
        isAndroid: true,
        now: DateTime.now().add(const Duration(days: 2)),
      );
      expect(File(files.last).parent.existsSync(), isFalse);
    });
  });

  test('copy() lists the ready action, with the given label', () {
    expect(
      MediaViewerActions.copy(label: 'Take'),
      isA<MediaViewerReadyEntry>().having(
        (entry) => entry.action.label,
        'label',
        'Take',
      ),
    );
  });
}
