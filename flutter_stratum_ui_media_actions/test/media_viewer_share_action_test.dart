import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cross_file_io/cross_file_io.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_share_action.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';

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

final Uint8List _bytes = Uint8List.fromList([1, 2, 3]);

/// A 1x1 GIF.
final Uint8List _gif = base64Decode(
  'R0lGODlhAQABAIAAAP///wAAACH5BAEAAAAALAAAAAABAAEAAAICRAEAOw==',
);

/// The header of a 60,000 by 60,000 pixel GIF.
final Uint8List _hugeGif = Uint8List.fromList([
  ...ascii.encode('GIF89a'),
  ...[0x60, 0xEA, 0x60, 0xEA, 0, 0, 0],
  ...[0x2C, 0, 0, 0, 0, 0x60, 0xEA, 0x60, 0xEA, 0],
]);

const List<TargetPlatform> _sheetPlatforms = [
  TargetPlatform.android,
  TargetPlatform.iOS,
  TargetPlatform.macOS,
  TargetPlatform.windows,
];

MediaViewerItem _item(String name, {String? mimeType}) => MediaViewerItem.file(
  MediaViewerFile.bytes(_bytes, name: name, mimeType: mimeType),
);

/// A file that can only be read in parts; a read of the whole fails the test.
class _StreamedFile extends Fake implements File {
  new(this._real);

  final File _real;

  @override
  Stream<List<int>> openRead([int? start, int? end]) =>
      _real.openRead(start, end);

  // The stream opens the file by its path, so it gets this one again.
  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) =>
      _real.open(mode: mode);
}

String _nameOf(String path) => path.split(Platform.pathSeparator).last;

void main() {
  const done = MediaViewerActionOutcome.done();
  const cancelled = MediaViewerActionOutcome.cancelled();

  /// What each open sheet was given, and what its file held.
  late List<ShareParams> sheets;
  late List<List<int>> contents;

  /// The names of the files marked as come from the internet.
  late List<String> marked;

  /// Answers the sheet.
  late Future<ShareResultStatus> Function() onSheet;

  /// Thrown by the marking when set.
  Exception? markError;

  // The app's own registration, which a test run does not do.
  setUpAll(CrossFileIO.registerWith);

  useOwnTempFolder();

  setUp(() {
    sheets = [];
    contents = [];
    marked = [];
    onSheet = () async => ShareResultStatus.success;
    markError = null;
  });

  String pathOf(ShareParams sheet) =>
      (sheet.files!.single as dynamic).path as String;

  MediaViewerShareAction actionOn(TargetPlatform platform) =>
      MediaViewerShareAction(
        share: (sheet) async {
          sheets.add(sheet);
          contents.add(File(pathOf(sheet)).readAsBytesSync());
          return ShareResult('', await onSheet());
        },
        markDownloaded: (path) async {
          marked.add(_nameOf(path));
          if (markError case final error?) throw error;
        },
        platform: MediaViewerPlatform(isWeb: false, targetPlatform: platform),
      );

  Future<MediaViewerActionOutcome> share(
    TargetPlatform platform,
    MediaViewerItem item, {
    Future<Uint8List> Function()? file,
  }) => actionOn(platform).run(
    MediaViewerActionRun(
      context: _UnreadContext(),
      item: item,
      file: file ?? () async => _bytes,
      anchor: const Rect.fromLTWH(10, 20, 44, 44),
    ),
  );

  /// Collects what the action reports instead of failing the test.
  List<FlutterErrorDetails> collectReports() {
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);
    return reported;
  }

  test('the sheet opens with the file and its name, anchored at the press, and '
      'never falls back to a download or an email', () async {
    for (final platform in _sheetPlatforms) {
      expect(await share(platform, _item('a.pdf')), done);
    }

    expect(contents, everyElement(_bytes));
    for (final sheet in sheets) {
      expect(sheet.sharePositionOrigin, const Rect.fromLTWH(10, 20, 44, 44));
      expect(_nameOf(pathOf(sheet)), 'a.pdf');
      expect(sheet.title, 'a.pdf', reason: 'Windows opens no sheet untitled');
      expect(sheet.downloadFallbackEnabled, isFalse);
      expect(sheet.mailToFallbackEnabled, isFalse);
    }
  });

  test('Share hides on Linux and shows elsewhere for every file, one that '
      'would run or has no extension too', () {
    for (final name in ['a.pdf', 'setup.exe', 'run.sh', 'app.apk', 'invoice']) {
      for (final platform in _sheetPlatforms) {
        expect(actionOn(platform).canRun(_item(name)), isTrue, reason: name);
      }
      expect(actionOn(TargetPlatform.linux).canRun(_item(name)), isFalse);
    }
  });

  test('the shared file has the cleaned name and the type of its final '
      'extension, never the declared type', () async {
    const declared = 'application/vnd.android.package-archive';
    for (final item in [
      _item('../../b\u202E.txt', mimeType: declared),
      _item('holiday.hta', mimeType: 'image/gif'),
      // The plugin's own table names the type of the first; the second is
      // code, which that table takes for a video.
      _item('a.docx', mimeType: declared),
      _item('main.ts', mimeType: 'text/plain'),
      // Neither has an extension, whatever its name spells.
      _item('png'),
      _item('.png'),
    ]) {
      await share(TargetPlatform.android, item);
    }

    expect(sheets.map((sheet) => _nameOf(pathOf(sheet))), [
      'b.txt',
      'holiday.hta.gif',
      'a.docx',
      'main.ts',
      'png',
      '.png',
    ]);
    expect(sheets.map((sheet) => sheet.mimeTypeOverrides!.single), [
      'text/plain',
      'image/gif',
      null,
      'application/octet-stream',
      'application/octet-stream',
      'application/octet-stream',
    ]);
  });

  test(
    'iOS draws a preview of a picture only when it is safe to decode',
    () async {
      for (final bytes in [_gif, _hugeGif, _bytes]) {
        await share(
          TargetPlatform.iOS,
          _item('a.gif'),
          file: () async => bytes,
        );
      }

      expect(sheets.map((sheet) => sheet.mimeTypeOverrides!.single), [
        'image/gif',
        'application/octet-stream',
        'application/octet-stream',
      ]);
    },
  );

  test('iOS draws no preview of a picture that names a smaller size than it '
      'holds', () async {
    for (final side in [100, 9000]) {
      final hidden = hiddenPicture(side);
      expect(canDecodeMediaPicture(hidden), isTrue);
      await share(TargetPlatform.iOS, _item('a.png'), file: () async => hidden);
    }

    expect(sheets.map((sheet) => sheet.mimeTypeOverrides!.single), [
      'image/png',
      'application/octet-stream',
    ]);
  }, testOn: 'mac-os');

  test('a closed sheet ends as cancelled, and a system that does not tell as '
      'done', () async {
    onSheet = () async => ShareResultStatus.dismissed;
    expect(await share(TargetPlatform.iOS, _item('a.pdf')), cancelled);

    onSheet = () async => ShareResultStatus.unavailable;
    expect(await share(TargetPlatform.windows, _item('a.pdf')), done);
  });

  test('a system whose sheet takes no files, as Windows before 10 1809, ends '
      'as unsupported, since a Retry cannot help', () async {
    final reported = collectReports();
    onSheet = () async => throw UnimplementedError('no file sheet');

    expect(
      await share(TargetPlatform.windows, _item('a.pdf')),
      const MediaViewerActionOutcome.unsupported(),
    );
    expect(File(pathOf(sheets.single)).parent.existsSync(), isFalse);
    expect(reported.single.silent, isTrue);
  });

  test('Windows and macOS hold the file as come from the internet, and one '
      'that takes no mark is still shared', () async {
    final reported = collectReports();
    for (final platform in _sheetPlatforms) {
      await share(platform, _item('${platform.name}.pdf'));
    }
    expect(marked, ['macOS.pdf', 'windows.pdf']);

    markError = const FileSystemException('no streams on this drive');
    expect(await share(TargetPlatform.windows, _item('a.pdf')), done);
    expect(reported.single.silent, isTrue);
  });

  group('the shared copy', () {
    bool isLeft(ShareParams sheet) => File(pathOf(sheet)).parent.existsSync();

    test('stays while the receiving app may still read it, and goes when '
        'nothing can', () async {
      final kept = <String>[];
      for (final status in [
        ShareResultStatus.success,
        ShareResultStatus.dismissed,
        ShareResultStatus.unavailable,
      ]) {
        onSheet = () async => status;
        for (final platform in _sheetPlatforms) {
          await share(platform, _item('a.pdf'));
          if (isLeft(sheets.last)) kept.add('${platform.name} ${status.name}');
        }
      }

      // Android's plugin shares a copy of its own. iOS can tell of a closed
      // app while its sheet is still open, and Windows only ever answers that
      // it cannot tell.
      expect(kept, [
        ...['iOS success', 'macOS success', 'windows success'],
        ...['iOS dismissed', 'windows dismissed'],
        ...['iOS unavailable', 'macOS unavailable', 'windows unavailable'],
      ]);
    });

    test(
      'outlives the next Share and Open with, and goes a day later',
      () async {
        await share(TargetPlatform.macOS, _item('a.pdf'));
        final first = sheets.single;

        await share(TargetPlatform.macOS, _item('b.pdf'));
        await openPrivateCopy(
          name: 'c.pdf',
          path: null,
          bytes: _bytes,
          open: (_) async => true,
        );
        expect(isLeft(first), isTrue);

        await sharePrivateCopy(
          name: 'd.pdf',
          path: null,
          bytes: _bytes,
          share: (_) async => true,
          isKept: (_) => false,
          now: DateTime.now().add(const Duration(days: 2)),
        );
        expect(isLeft(first), isFalse);
      },
    );

    test('goes when the app asks, except one whose sheet is open', () async {
      await share(TargetPlatform.macOS, _item('a.pdf'));
      final gate = Completer<ShareResultStatus>();
      final isOpen = Completer<void>();
      onSheet = () {
        isOpen.complete();
        return gate.future;
      };
      final running = share(TargetPlatform.macOS, _item('b.pdf'));
      await isOpen.future;

      await MediaViewerActions.removeOpenedCopies();
      expect(sheets.map(isLeft), [false, true]);

      gate.complete(ShareResultStatus.success);
      expect(await running, done);
      await MediaViewerActions.removeOpenedCopies();
      expect(sheets.map(isLeft), [false, false]);
    });

    test('that the system will not delete is reported as the Share it came '
        'from', () async {
      final reported = collectReports();
      await share(TargetPlatform.macOS, _item('a.pdf'));
      final folder = File(pathOf(sheets.single)).parent;
      Process.runSync('chmod', ['500', folder.path]);
      addTearDown(() => Process.runSync('chmod', ['700', folder.path]));

      await MediaViewerActions.removeOpenedCopies();

      expect('${reported.single.context}', 'while running the Share action');
    }, skip: Platform.isWindows ? 'Windows has no mode bits' : false);

    test('of the Android plugin goes when the app asks, unless a sheet is '
        'open', () async {
      final cache = Directory.systemTemp.createTempSync('cache');
      final messenger =
          TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      messenger.setMockMethodCallHandler(channel, (_) async => cache.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final own = File('${cache.path}/own.txt')..writeAsBytesSync(_bytes);
      final copy = File('${cache.path}/share_plus/a.pdf')
        ..createSync(recursive: true);

      final gate = Completer<ShareResultStatus>();
      final isOpen = Completer<void>();
      onSheet = () {
        isOpen.complete();
        return gate.future;
      };
      final running = share(TargetPlatform.android, _item('a.pdf'));
      await isOpen.future;
      await removeOpenedCopies(isAndroid: true);
      expect(copy.existsSync(), isTrue);

      gate.complete(ShareResultStatus.success);
      await running;
      await removeOpenedCopies(isAndroid: true);
      expect(copy.parent.existsSync(), isFalse);
      expect(own.existsSync(), isTrue);

      // With no copy left there is nothing to remove or to report.
      await removeOpenedCopies(isAndroid: true);
    });

    test('of a path file is made without holding the file in memory', () async {
      final folder = Directory.systemTemp.createTempSync('origin');
      addTearDown(() => folder.deleteSync(recursive: true));
      final origin = File('${folder.path}/own.txt')..writeAsBytesSync(_bytes);
      var reads = 0;

      final temp = Directory.systemTemp;
      File realFile(String path) => Zone.root.run(() => File(path));

      final outcome = await IOOverrides.runZoned(
        () => share(
          TargetPlatform.macOS,
          MediaViewerItem.file(
            MediaViewerFile.path(origin.path, name: 'a.txt'),
          ),
          file: () async {
            reads++;
            return _bytes;
          },
        ),
        createFile: (path) => path == origin.path
            ? _StreamedFile(realFile(path))
            : realFile(path),
        getSystemTempDirectory: () => temp,
      );

      expect(outcome, done);
      expect(pathOf(sheets.single), isNot(origin.path));
      expect(contents.single, _bytes);
      expect(reads, 0);
    });
  });

  test('a failed sheet removes the copy and is reported by its error code, '
      'with no path or file name', () async {
    final reported = collectReports();
    onSheet = () async => throw PlatformException(
      code: 'Share failed',
      message: '/data/user/0/app/code_cache/secret.pdf',
      details: 'secret.pdf',
    );

    final outcome = await share(TargetPlatform.android, _item('secret.pdf'));

    expect(outcome, isA<MediaViewerActionFailed>());
    expect(File(pathOf(sheets.single)).parent.existsSync(), isFalse);
    final error = reported.single.exception as PlatformException;
    expect(
      (error.code, error.message, error.details),
      ('Share failed', null, null),
    );
  });

  test('a file error is reported by its type and system code, with no path or '
      'file name', () async {
    final reported = collectReports();
    final missing = '${Directory.systemTemp.path}/secret.pdf';

    final outcome = await share(
      TargetPlatform.iOS,
      MediaViewerItem.file(MediaViewerFile.path(missing, name: 'secret.pdf')),
    );
    expect(outcome, isA<MediaViewerActionFailed>());

    // A mark that fails is a silent report, which a crash service may keep.
    for (final error in [
      FileSystemException('no mark on $missing', missing, const OSError('', 5)),
      ProcessException('xattr', [missing], 'no mark on $missing', 7),
    ]) {
      markError = error;
      await share(TargetPlatform.macOS, _item('secret.pdf'));
    }

    expect(reported.map((report) => report.exceptionAsString()), [
      'PathNotFoundException: system error 2',
      'FileSystemException: system error 5',
      'ProcessException: system error 7',
    ]);
    expect('$reported', isNot(contains('secret')));
  });

  test('a loader that fails opens no sheet, and its report is left to the '
      'viewer', () async {
    final reported = collectReports();

    final outcome = await share(
      TargetPlatform.iOS,
      _item('a.pdf'),
      file: () async => throw StateError('offline'),
    );

    expect(outcome, isA<MediaViewerActionFailed>());
    expect(sheets, isEmpty);
    expect(reported, isEmpty);
  });

  void expectNoToast() {
    for (final text in ['Share failed. Try again.', 'Retry', 'Saved']) {
      expect(find.text(text), findsNothing);
    }
  }

  /// Opens the real viewer on one file, with [before] ahead of Share.
  Future<void> openViewer(
    WidgetTester tester, {
    List<MediaViewerAction> before = const [],
  }) async {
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
        items: [_item('a.zip')],
        actions: [
          ...before,
          MediaViewerAction.ready(actionOn(TargetPlatform.iOS)),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Lets the file system answer, which it does only outside the test's fake
  /// time, until a sheet opened and [until] shows.
  Future<void> waitForSheet(WidgetTester tester, {Finder? until}) async {
    bool hasEnded() =>
        sheets.isNotEmpty && (until == null || until.evaluate().isNotEmpty);
    for (var i = 0; i < 500 && !hasEnded(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('on the bar the sheet opens at the Share button, and a shared '
      'file shows no Toast', (tester) async {
    await openViewer(tester);
    final button = find.byType(StratumIconButton).last;
    final center = tester.getCenter(button);

    await tester.tap(button);
    await waitForSheet(tester);

    final anchor = sheets.single.sharePositionOrigin!;
    expect(anchor.center, offsetMoreOrLessEquals(center, epsilon: 1));
    expectNoToast();
  });

  testWidgets('in the menu the sheet opens at the More button', (tester) async {
    await openViewer(
      tester,
      before: [
        for (final label in ['One', 'Two'])
          MediaViewerAction(
            icon: PhosphorIconsRegular.star,
            label: label,
            onPressed: (_) {},
          ),
      ],
    );
    final more = find.byType(StratumIconButton).last;
    final center = tester.getCenter(more);

    await tester.tap(more);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await waitForSheet(tester);

    final anchor = sheets.single.sharePositionOrigin!;
    expect(anchor.center, offsetMoreOrLessEquals(center, epsilon: 1));
    await tester.pumpAndSettle();
  });

  testWidgets('a closed sheet shows no Toast', (tester) async {
    onSheet = () async => ShareResultStatus.dismissed;
    await openViewer(tester);

    await tester.tap(find.byType(StratumIconButton).last);
    await waitForSheet(tester);

    expect(sheets, hasLength(1));
    expectNoToast();
  });

  testWidgets('a failed sheet offers a Retry that opens it again', (
    tester,
  ) async {
    onSheet = () async => throw PlatformException(code: 'error');
    await openViewer(tester);
    await tester.tap(find.byType(StratumIconButton).last);
    await waitForSheet(tester, until: find.text('Share failed. Try again.'));
    expect(tester.takeException(), isA<PlatformException>());
    expect(find.text('Share failed. Try again.'), findsOneWidget);

    sheets.clear();
    onSheet = () async => ShareResultStatus.success;
    // The Toast slides in first.
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Retry'));
    await waitForSheet(tester);

    expect(sheets, hasLength(1));
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  test('share() lists the ready action, with the given label', () {
    expect(
      MediaViewerActions.share(label: 'Send'),
      isA<MediaViewerReadyEntry>()
          .having((entry) => entry.action.label, 'label', 'Send')
          .having(
            (entry) => entry.action.role,
            'role',
            MediaViewerReadyRole.share,
          ),
    );
  });
}
