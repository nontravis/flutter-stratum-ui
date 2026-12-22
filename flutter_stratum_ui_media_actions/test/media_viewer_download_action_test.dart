import 'dart:async';
import 'dart:io';

import 'package:file_saver/file_saver.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_download_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what the action asks of the plugin.
class _FakeSaver extends Fake implements FileSaver {
  final List<String> calls = [];

  /// The path the save dialog answers; null is a cancel.
  String? dialogPath = '/saved';

  /// Thrown by every route when set.
  Exception? error;

  /// Holds every route open until completed.
  Completer<void>? gate;

  Future<String> _record(
    String route,
    String name,
    String extension,
    String? mimeType,
  ) async {
    calls.add('$route $name $extension $mimeType');
    await gate?.future;
    if (error case final error?) throw error;
    return '/saved';
  }

  @override
  Future<String> saveFile({
    required String name,
    Uint8List? bytes,
    Object? file,
    String? filePath,
    LinkDetails? link,
    String fileExtension = '',
    bool includeExtension = true,
    MimeType mimeType = MimeType.other,
    String? customMimeType,
    Object? httpClient,
  }) => _record('browser', name, fileExtension, customMimeType);

  @override
  Future<String?> saveAs({
    required String name,
    Uint8List? bytes,
    Object? file,
    String? filePath,
    LinkDetails? link,
    String fileExtension = '',
    bool includeExtension = true,
    required MimeType mimeType,
    String? customMimeType,
    String? initialDirectory,
    String? dialogTitle,
    Object? httpClient,
  }) async {
    await _record('dialog', name, fileExtension, customMimeType);
    return dialogPath;
  }

  @override
  Future<String?> saveToGallery({
    required String name,
    Uint8List? bytes,
    Object? file,
    String? filePath,
    LinkDetails? link,
    String fileExtension = '',
    bool includeExtension = true,
    required MimeType mimeType,
    String? customMimeType,
    String? album,
    Object? httpClient,
  }) => _record('gallery', name, fileExtension, customMimeType);

  @override
  Future<String?> saveToDownloads({
    required String name,
    Uint8List? bytes,
    Object? file,
    String? filePath,
    LinkDetails? link,
    String fileExtension = '',
    bool includeExtension = true,
    MimeType mimeType = MimeType.other,
    String? customMimeType,
    String? subfolder,
    Object? httpClient,
  }) => _record('downloads', name, fileExtension, customMimeType);
}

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

MediaViewerItem _item(String name, {String? mimeType}) => MediaViewerItem.file(
  MediaViewerFile.bytes(_bytes, name: name, mimeType: mimeType),
);

void main() {
  late _FakeSaver saver;

  setUp(() => saver = _FakeSaver());

  Future<MediaViewerActionOutcome> save(
    TargetPlatform platform,
    MediaViewerItem item, {
    bool isWeb = false,
  }) {
    final action = MediaViewerDownloadAction(
      saver: saver,
      platform: MediaViewerPlatform(isWeb: isWeb, targetPlatform: platform),
    );
    return action.run(
      MediaViewerActionRun(
        context: _UnreadContext(),
        item: item,
        file: () async => _bytes,
        anchor: Rect.zero,
      ),
    );
  }

  group("Download saves by each platform's route", () {
    const done = MediaViewerActionOutcome.done();

    test('Android sends a picture and a video to the gallery', () async {
      expect(await save(TargetPlatform.android, _item('a.png')), done);
      expect(
        await save(
          TargetPlatform.android,
          _item('b.mov', mimeType: 'application/octet-stream'),
        ),
        done,
      );

      expect(saver.calls, [
        'gallery a png image/png',
        'gallery b mov video/quicktime',
      ]);
    });

    test('Android sends any other file to Downloads', () async {
      await save(
        TargetPlatform.android,
        _item('a.pdf', mimeType: 'application/pdf'),
      );

      expect(saver.calls, ['downloads a pdf application/pdf']);
    });

    test(
      'iOS sends a picture to Photos and another file to the picker',
      () async {
        await save(TargetPlatform.iOS, _item('a.jpg'));
        await save(TargetPlatform.iOS, _item('b.zip'));

        expect(saver.calls, [
          'gallery a jpg image/jpeg',
          'dialog b zip application/octet-stream',
        ]);
      },
    );

    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      test('${platform.name} asks where to save', () async {
        expect(await save(platform, _item('a.png')), done);

        expect(saver.calls, ['dialog a png image/png']);
      });
    }

    test('the web downloads through the browser, whatever its host', () async {
      await save(TargetPlatform.android, _item('a.png'), isWeb: true);

      expect(saver.calls, ['browser a png image/png']);
    });
  });

  test("a stranger's file name keeps only its last segment", () async {
    for (final name in ['../../x.png', 'a/b\\c\u0000.txt', '', '..']) {
      await save(TargetPlatform.macOS, _item(name));
    }

    expect(saver.calls, [
      'dialog x png image/png',
      'dialog c txt application/octet-stream',
      'dialog file  application/octet-stream',
      'dialog file  application/octet-stream',
    ]);
  });

  test('a cancelled picker shows nothing', () async {
    saver.dialogPath = null;

    expect(
      await save(TargetPlatform.macOS, _item('a.png')),
      const MediaViewerActionOutcome.cancelled(),
    );
  });

  test('a refused permission fails the save', () async {
    final error = PlatformException(code: 'PermissionDenied');
    saver.error = error;

    expect(
      await save(TargetPlatform.android, _item('a.png')),
      MediaViewerActionOutcome.failed(error),
    );
  });

  /// Opens the real viewer on one picture file with Download listed.
  Future<void> pressDownload(WidgetTester tester) async {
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
          MediaViewerAction.ready(
            MediaViewerDownloadAction(
              saver: saver,
              platform: const MediaViewerPlatform(
                targetPlatform: TargetPlatform.macOS,
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Download'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('Download shows busy, then its saved Toast', (tester) async {
    final semantics = tester.ensureSemantics();
    saver.gate = Completer<void>();

    await pressDownload(tester);

    final busyButton = find.ancestor(
      of: find.byType(StratumSpinnerIndeterminate),
      matching: find.byType(StratumIconButton),
    );
    final label = tester.getSemantics(busyButton).getSemanticsData().label;
    expect(label, contains('Download'));
    expect(label, contains('Loading'));
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    expect(find.text('Saved'), findsNothing);

    saver.gate!.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Saved'), findsOneWidget);
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    semantics.dispose();
  });

  testWidgets('a refused permission shows the error Toast', (tester) async {
    saver.error = PlatformException(code: 'PermissionDenied');

    await pressDownload(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text("Couldn't Download. Try again."), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  test('download() lists the ready action, with the given label', () {
    final action = MediaViewerActions.download(label: 'Keep');

    expect(
      action,
      isA<MediaViewerReadyEntry>().having(
        (entry) => entry.action.label,
        'label',
        'Keep',
      ),
    );
  });
}
