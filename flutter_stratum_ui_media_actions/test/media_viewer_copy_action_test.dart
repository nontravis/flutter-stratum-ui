import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_copy_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_error_report.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:flutter_test/flutter_test.dart';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Uint8List> pictures;
  late List<String> strings;
  Exception? error;

  setUp(() {
    pictures = [];
    strings = [];
    error = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            strings.add((call.arguments as Map)['text'] as String);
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

  test('a picture with a good header and a broken body reaches no '
      'clipboard', () async {
    // The first 24 bytes of a 1x1 PNG.
    final broken = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAAB');
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {};
    addTearDown(() => FlutterError.onError = onError);
    expect(canDecodeMediaPicture(broken), isTrue);

    for (final action in [
      copy(platform: TargetPlatform.android),
      copy(platform: TargetPlatform.iOS),
      copy(),
      copy(platform: TargetPlatform.windows),
      copy(isWeb: true),
    ]) {
      expect(
        await run(action, _item('a.png', broken), broken),
        const MediaViewerActionOutcome.unsupported(),
      );
    }

    expect(pictures, isEmpty);
  });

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

  test('Copy hides for other kinds and on Linux', () {
    final image = _item('a.png', _gif);
    final text = _item('a.md', _gif);

    for (final name in ['a.pdf', 'a.mp4', 'a.mp3', 'a.zip']) {
      expect(copy().canRun(_item(name, _gif)), isFalse, reason: name);
    }
    for (final item in [image, text]) {
      expect(copy().canRun(item), isTrue);
      expect(copy(platform: TargetPlatform.linux).canRun(item), isFalse);
      expect(
        copy(platform: TargetPlatform.linux, isWeb: true).canRun(item),
        isTrue,
      );
    }
  });

  test('Copy hides for a text whose known size is over the cap', () {
    const androidCap = 256 * 1024;
    MediaViewerItem declared(int byteSize, {String name = 'a.txt'}) =>
        MediaViewerItem.file(
          MediaViewerFile.load(
            (_) async => Uint8List(0),
            name: name,
            byteSize: byteSize,
          ),
        );
    final android = copy(platform: TargetPlatform.android);

    expect(android.canRun(declared(androidCap)), isTrue);
    expect(android.canRun(declared(androidCap + 1)), isFalse);
    expect(copy().canRun(declared(androidCap + 1)), isTrue);
    // Bytes in memory have a size of their own, whatever is declared.
    expect(android.canRun(_item('a.txt', Uint8List(androidCap + 1))), isFalse);
    // A picture has no byte limit.
    expect(android.canRun(declared(androidCap + 1, name: 'a.png')), isTrue);
  });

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

  test('a refused clipboard fails the copy, and a text that is no UTF-8 does '
      'not fit it', () async {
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
      const MediaViewerActionOutcome.unsupported(),
    );
    expect(strings, isEmpty);
    expect(reported, [same(error), isA<MediaViewerRefusal>()]);
  });

  test('a picture that is no picture, or over the decode budget, reaches no '
      'clipboard', () async {
    final reported = <Object>[];
    final onError = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    addTearDown(() => FlutterError.onError = onError);
    // A PNG header declaring 20000 x 20000 pixels, and bytes of no picture.
    final huge = base64Decode('iVBORw0KGgoAAAANSUhEUgAATiAAAE4g');
    final noPicture = utf8.encode('not a picture');

    for (final action in [
      copy(platform: TargetPlatform.android),
      copy(platform: TargetPlatform.iOS),
      copy(),
      copy(platform: TargetPlatform.windows),
      copy(isWeb: true),
    ]) {
      for (final bytes in [huge, noPicture]) {
        expect(
          await run(action, _item('a.png', bytes), bytes),
          const MediaViewerActionOutcome.unsupported(),
          reason:
              '${action.platform.targetPlatform.name} '
              'web ${action.platform.isWeb}',
        );
      }
    }

    expect(pictures, isEmpty);
    expect(reported, hasLength(10));
  });

  test('a text over the byte cap does not fit, and one whose size is known '
      'is never read', () async {
    const androidCap = 256 * 1024;
    const otherCap = 8 * 1024 * 1024;
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {};
    addTearDown(() => FlutterError.onError = onError);

    for (final (platform, isWeb, cap) in [
      (TargetPlatform.android, false, androidCap),
      (TargetPlatform.iOS, false, otherCap),
      // A browser on Android is no Android app.
      (TargetPlatform.android, true, otherCap),
    ]) {
      final action = copy(platform: platform, isWeb: isWeb);
      final fits = Uint8List(cap)..fillRange(0, cap, 0x61);
      final over = Uint8List(cap + 1)..fillRange(0, cap + 1, 0x61);

      expect(
        await run(action, _item('a.txt', fits), fits),
        const MediaViewerActionOutcome.done(),
      );
      expect(
        await run(action, _item('a.txt', over), over),
        const MediaViewerActionOutcome.unsupported(),
      );
      var isRead = false;
      final outcome = await action.run(
        MediaViewerActionRun(
          context: _UnreadContext(),
          item: MediaViewerItem.file(
            MediaViewerFile.bytes(
              Uint8List(0),
              name: 'a.txt',
              byteSize: cap + 1,
            ),
          ),
          file: () async {
            isRead = true;
            return fits;
          },
          anchor: Rect.zero,
        ),
      );
      expect(outcome, const MediaViewerActionOutcome.unsupported());
      expect(isRead, isFalse);
      expect(strings.map((text) => text.length), [cap]);
      strings.clear();
    }
  });

  test('a file this package refuses is reported as silent, a plugin failure '
      "aloud, and the loader's own not at all", () async {
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);
    final latin1Bytes = Uint8List.fromList([0xE9, 0x20]);
    final longText = Uint8List(256 * 1024 + 1);
    final noPicture = utf8.encode('not a picture');
    final broken = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAAB');
    final android = copy(platform: TargetPlatform.android);

    for (final (name, bytes) in [
      ('a.txt', latin1Bytes),
      ('a.txt', longText),
      ('a.png', noPicture),
      ('a.png', broken),
    ]) {
      await run(android, _item(name, bytes), bytes);
    }
    for (final action in [android, copy(isWeb: true)]) {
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
