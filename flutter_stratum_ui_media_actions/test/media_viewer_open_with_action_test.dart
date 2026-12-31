import 'dart:async';
import 'dart:convert' show ascii;
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_browser_tab.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_local_files.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_open_with_action.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_filex/open_filex.dart';

import 'cost_ratio.dart';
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

MediaViewerItem _item(String name, {String? mimeType}) => MediaViewerItem.file(
  MediaViewerFile.bytes(_bytes, name: name, mimeType: mimeType),
);

/// Short, so a test that runs into it stays quick.
const Duration _answerLimit = Duration(milliseconds: 100);

String _nameOf(String path) => path.split(Platform.pathSeparator).last;

/// Notes what a browser tab is asked to do.
class _Tab implements MediaViewerBrowserTab {
  final List<String> calls = [];

  /// False once the reader closed the tab.
  bool isOpen = true;

  @override
  bool show(Uint8List bytes, {required String mimeType}) {
    calls.add('show $mimeType ${bytes.length}');
    return isOpen;
  }

  @override
  void close() => calls.add('close');
}

void main() {
  const done = MediaViewerActionOutcome.done();
  const noApp = MediaViewerActionOutcome.noApp();

  /// Each step in order: a mark, then the route that opened the file.
  late List<String> steps;

  /// The path each open got, and what the file there held.
  late List<String> paths;
  late List<List<int>> contents;

  /// The type each open on a phone named.
  late List<String?> types;

  /// What the phone's plugin answers.
  late ResultType phoneAnswer;

  /// Answers the desktop's launch.
  late Future<bool> Function() onLaunch;

  /// Thrown by the marking when set.
  Exception? markError;

  /// Holds the phone's plugin from answering until completed.
  Completer<void>? phoneGate;

  useOwnTempFolder();

  setUp(() {
    steps = [];
    paths = [];
    contents = [];
    types = [];
    phoneAnswer = ResultType.done;
    onLaunch = () async => true;
    markError = null;
    phoneGate = null;
  });

  tearDown(() {
    for (final path in paths) {
      final folder = File(path).parent;
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    }
  });

  void note(String route, String path) {
    steps.add('$route ${_nameOf(path)}');
    paths.add(path);
    contents.add(File(path).readAsBytesSync());
  }

  MediaViewerOpenWithAction actionOn(
    TargetPlatform platform, {
    bool isWeb = false,
  }) => MediaViewerOpenWithAction(
    openOnPhone: (path, {type}) async {
      types.add(type);
      note('phone', path);
      await phoneGate?.future;
      return OpenResult(type: phoneAnswer, message: 'answer');
    },
    launch: (uri) {
      note('default app', uri.toFilePath());
      return onLaunch();
    },
    markDownloaded: (path) async {
      steps.add('mark ${_nameOf(path)}');
      if (markError case final error?) throw error;
    },
    iosAnswerLimit: _answerLimit,
    canPlay: (_) => true,
    platform: MediaViewerPlatform(isWeb: isWeb, targetPlatform: platform),
  );

  Future<MediaViewerActionOutcome> openWith(
    TargetPlatform platform,
    MediaViewerItem item, {
    Future<Uint8List> Function()? file,
  }) => actionOn(platform).run(
    MediaViewerActionRun(
      context: _UnreadContext(),
      item: item,
      file: file ?? () async => _bytes,
      anchor: Rect.zero,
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

  test(
    'Open with uses the phone plugin on mobile and the default app on desktop',
    () async {
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      ]) {
        expect(await openWith(platform, _item('a.pdf')), done);
      }

      expect(steps, [
        'phone a.pdf',
        'phone a.pdf',
        'mark a.pdf',
        'default app a.pdf',
        'mark a.pdf',
        'default app a.pdf',
        'default app a.pdf',
      ]);
      expect(contents, everyElement(_bytes));
    },
  );

  test('a phone gets the type of the final extension where the plugin knows '
      'none, never the declared type', () async {
    final names = {
      'a.WEBP': 'image/webp',
      'a.mkv': 'video/x-matroska',
      'a.md': 'text/markdown',
      // The plugin knows the first, and nothing here knows the second.
      'a.pdf': null,
      'a.xyz': null,
    };
    for (final name in names.keys) {
      await openWith(
        TargetPlatform.android,
        _item(name, mimeType: 'application/vnd.android.package-archive'),
      );
    }

    expect(types, names.values);
  });

  group('on the web', () {
    final pdf = Uint8List.fromList(ascii.encode('%PDF-1.7'));
    late _Tab? tab;
    late int opened;

    MediaViewerOpenWithAction web({String? label}) => MediaViewerOpenWithAction(
      label: label,
      canPlay: (_) => true,
      openTab: () {
        opened++;
        return tab;
      },
      platform: const MediaViewerPlatform(
        isWeb: true,
        targetPlatform: TargetPlatform.macOS,
      ),
    );

    setUp(() {
      tab = _Tab();
      opened = 0;
    });

    Future<MediaViewerActionOutcome> openInTab(
      String name,
      Future<Uint8List> Function() file,
    ) => web().run(
      MediaViewerActionRun(
        context: _UnreadContext(),
        item: _item(name),
        file: file,
        anchor: Rect.zero,
      ),
    );

    test('Open with shows for what a tab may show only, and the programs an '
        'app refuses are plain text there', () {
      for (final platform in TargetPlatform.values) {
        final action = actionOn(platform, isWeb: true);
        for (final name in ['a.pdf', 'a.png', 'a.mp4', 'a.js', 'a.py']) {
          expect(action.canRun(_item(name)), isTrue, reason: name);
        }
        for (final name in ['a.html', 'a.svg', 'a.zip', 'a']) {
          expect(action.canRun(_item(name)), isFalse, reason: name);
        }
      }
    });

    test('Open with hides for a clip or a sound of a type the browser cannot '
        'play, asked by the type the tab would get', () {
      final asked = <String>[];
      final action = MediaViewerOpenWithAction(
        canPlay: (mimeType) {
          asked.add(mimeType);
          return mimeType == 'video/mp4';
        },
        platform: const MediaViewerPlatform(isWeb: true),
      );

      expect(
        [
          'a.mp4',
          'a.mov',
          'a.opus',
          'a.pdf',
          'a.png',
          'a.txt',
          'a.zip',
        ].where((name) => action.canRun(_item(name))),
        ['a.mp4', 'a.pdf', 'a.png', 'a.txt'],
      );
      expect(asked, ['video/mp4', 'video/quicktime', 'audio/opus']);
    });

    test('the tab opens before the file is read, then shows it', () async {
      final file = Completer<Uint8List>();

      final outcome = openInTab('a.pdf', () => file.future);

      // No time has passed, so the browser still counts the press.
      expect(opened, 1);
      expect(tab!.calls, isEmpty);
      file.complete(pdf);
      expect(await outcome, done);
      expect(tab!.calls, ['show application/pdf 8']);
    });

    test('a tab the reader closed ends the run as cancelled', () async {
      tab!.isOpen = false;

      expect(
        await openInTab('a.pdf', () async => pdf),
        const MediaViewerActionOutcome.cancelled(),
      );
    });

    test('a file that does not start as its kind closes the tab, and ends as '
        'unsupported', () async {
      final reported = collectReports();

      expect(
        await openInTab('a.pdf', () async => _bytes),
        const MediaViewerActionOutcome.unsupported(),
      );

      expect(tab!.calls, ['close']);
      expect(reported.single.silent, isTrue);
    });

    test('a file that fails to load closes the tab, and its report is left to '
        'the viewer', () async {
      final reported = collectReports();
      final offline = Exception('offline');

      expect(
        await openInTab('a.pdf', () async => throw offline),
        MediaViewerActionOutcome.failed(offline),
      );

      expect(tab!.calls, ['close']);
      expect(reported, isEmpty);
    });

    test('a blocked tab fails the run without reading the file', () async {
      final reported = collectReports();
      tab = null;
      var reads = 0;

      final outcome = await openInTab('a.pdf', () async {
        reads++;
        return pdf;
      });

      expect(outcome, isA<MediaViewerActionFailed>());
      expect(reads, 0);
      expect(reported.single.silent, isTrue);
      expect('${reported.single.exception}', isNot(contains('a.pdf')));
    });

    test('the action reads Open in new tab, and Open with in an app', () async {
      final labels = await StratumLabels.delegate.load(const Locale('en'));

      expect(web().builtInLabel(labels), 'Open in new tab');
      expect(actionOn(TargetPlatform.macOS).builtInLabel(labels), 'Open with');
    });

    for (final (ownLabel, viewerLabel, shown) in [
      (null, null, 'Open in new tab'),
      (null, 'Look', 'Look'),
      ('Peek', 'Look', 'Peek'),
    ]) {
      testWidgets('screen reader: the bar and the file card read $shown', (
        tester,
      ) async {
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
            items: [_item('a.mp4')],
            actions: [MediaViewerAction.ready(web(label: ownLabel))],
            openWithLabel: viewerLabel,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel(shown), findsNWidgets(2));
        final card = find.widgetWithText(StratumButton, shown);
        expect(card, findsOneWidget);
        await tester.tap(card);
        await tester.pump();

        expect(opened, 1);
        await tester.pumpAndSettle(const Duration(seconds: 10));
      });
    }

    testWidgets('text scale: the longer web label fits its More row and the '
        "file card's button at twice the text size", (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: StratumThemeApplication(
              themes: _themes,
              themeMode: ThemeMode.light,
              child: StratumToastHost(child: child!),
            ),
          ),
          home: const SizedBox.expand(),
        ),
      );
      MediaViewerAction appAction(String label) => MediaViewerAction(
        icon: PhosphorIconsRegular.star,
        label: label,
        onPressed: (_) {},
      );
      unawaited(
        showMediaViewer(
          tester.element(find.byType(SizedBox).first),
          items: [_item('a.mp4')],
          // The bar draws the first two, so the web action sits in More.
          actions: [
            appAction('Star'),
            appAction('Pin'),
            MediaViewerAction.ready(web()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      /// Fails unless each text of the label shows all of it on the screen.
      void expectWhole(int count) {
        final texts = find.text('Open in new tab');
        expect(texts, findsNWidgets(count));
        for (var i = 0; i < count; i++) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: texts.at(i), matching: find.byType(RichText)),
          );
          expect(paragraph.didExceedMaxLines, isFalse);
          final rect = tester.getRect(texts.at(i));
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(360));
        }
      }

      /// Draws the label in [at] with the theme's own face, of [weight]: the
      /// test font is twice as wide.
      Future<void> drawInInter(int at, String weight) async {
        final label = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text('Open in new tab').at(at),
            matching: find.byType(RichText),
          ),
        );
        final inter = File(
          '../apps/test_perf/assets/google_fonts/inter/Inter-$weight.ttf',
        ).readAsBytesSync();
        // Made inside, or its futures would wait on the test's fake time.
        await tester.runAsync(
          () => (FontLoader(
            label.text.style!.fontFamily!,
          )..addFont(Future.syncValue(ByteData.sublistView(inter)))).load(),
        );
        await tester.pumpAndSettle();
      }

      // The card's button, then its More row too.
      await drawInInter(0, 'SemiBold');
      expectWhole(1);
      await tester.tap(find.bySemanticsLabel('More'));
      await tester.pumpAndSettle();
      await drawInInter(1, 'Regular');
      expectWhole(2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a blocked tab shows the error Toast with Retry', (
      tester,
    ) async {
      collectReports();
      tab = null;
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
          items: [_item('a.pdf')],
          actions: [MediaViewerAction.ready(web())],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Open in new tab').last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Open in new tab failed. Try again.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });
  });

  test('whether Open with shows for a name of 100,000 dots costs no cleaning '
      'past its end', () async {
    final action = actionOn(TargetPlatform.android);
    void Function() ask(int dots) {
      final item = _item('${'.' * dots}a');
      return () {
        for (var i = 0; i < 20; i++) {
          action.canRun(item);
        }
      };
    }

    // Finding the folder signs reads the whole name, about 5 times the cost;
    // cleaning all of it costs about 40 times.
    expect(await costRatio(ask(100000), baseline: ask(2000)), lessThan(15));
  });

  test('the opened file has the cleaned name', () async {
    await openWith(TargetPlatform.macOS, _item('../../b\u202E.txt'));
    await openWith(
      TargetPlatform.macOS,
      _item('holiday.hta', mimeType: 'image/gif'),
    );

    expect(paths.map(_nameOf), ['b.txt', 'holiday.hta.gif']);
  });

  group('a program or a script never opens', () {
    final programs = {
      'Windows': [
        ...['exe', 'bat', 'cmd', 'com', 'msi', 'ps1', 'vbs', 'js', 'lnk'],
        ...['ppkg', 'msh', 'shb', 'shs', 'ins', 'vsix', 'accde', 'xnk'],
        ...['scr', 'hta', 'url', 'reg', 'iso', 'py', 'diagpkg', 'iqy', 'job'],
        ...['mdb', 'accdb', 'maw', 'mdz', 'vbscript', 'manifest', 'grp', 'slk'],
      ],
      'macOS': [
        ...['app', 'command', 'terminal', 'scpt', 'pkg', 'dmg', 'fileloc'],
        ...['smi', 'toast', 'cdr', 'dmgpart', 'xip', 'osax', 'service'],
        ...['configprofile', 'atloc', 'dylib'],
      ],
      'Linux': ['sh', 'desktop', 'appimage', 'run', 'deb', 'jar'],
      'phone': ['apk', 'xapk', 'ipa', 'mobileconfig'],
    };
    for (final MapEntry(key: family, value: extensions) in programs.entries) {
      test('of the $family family, on any platform', () {
        for (final extension in extensions) {
          for (final platform in TargetPlatform.values) {
            expect(
              actionOn(platform).canRun(_item('setup.$extension')),
              isFalse,
              reason: '$extension on ${platform.name}',
            );
          }
        }
      });
    }

    test('however its name hides it', () {
      for (final name in [
        'setup.EXE',
        'photo.jpg.exe',
        'setup.exe. ',
        'setup.e\u200Bxe',
        r'C:\docs\setup.exe',
      ]) {
        expect(
          actionOn(TargetPlatform.windows)
              .canRun(_item(name, mimeType: 'text/plain')),
          isFalse,
          reason: name,
        );
      }
      // Windows reads this whole name as an extension.
      expect(actionOn(TargetPlatform.windows).canRun(_item('.exe')), isFalse);
    });

    test('while a document whose own name holds such an ending does', () {
      final action = actionOn(TargetPlatform.windows);

      expect(action.canRun(_item('setup.exe.pdf')), isTrue);
      expect(
        action.canRun(_item('clip.exe', mimeType: 'video/mp4')),
        isTrue,
        reason: 'it opens as clip.exe.mp4',
      );
    });
  });

  test('a file whose final name has no extension never opens, whatever its '
      'type', () {
    for (final platform in TargetPlatform.values) {
      for (final item in [
        _item('invoice'),
        _item('invoice', mimeType: 'application/x-msdownload'),
        _item('invoice.'),
        _item(''),
        _item('.profile'),
      ]) {
        expect(actionOn(platform).canRun(item), isFalse);
      }
      // The type gives this one an extension.
      expect(
        actionOn(platform).canRun(_item('invoice', mimeType: 'image/png')),
        isTrue,
      );
    }
  });

  test('Linux opens only documents and media it knows by extension', () {
    final linux = actionOn(TargetPlatform.linux);

    for (final name in [
      ...['invoice.xyz', 'invoice.pdf.xyz', 'a.zip', 'a.html', 'a.svg'],
      // Linux knows no type for .weba, so it would judge the content.
      ...['a.docm', 'a.xml', 'a.weba'],
    ]) {
      expect(linux.canRun(_item(name)), isFalse, reason: name);
    }
    for (final name in [
      ...['a.pdf', 'a.docx', 'a.ODT', 'a.txt', 'a.csv'],
      ...['a.png', 'a.mp4', 'a.ogg'],
    ]) {
      expect(linux.canRun(_item(name)), isTrue, reason: name);
    }
    expect(
      actionOn(TargetPlatform.windows).canRun(_item('invoice.xyz')),
      isTrue,
    );
  });

  test('Linux never opens a Windows program under the name of a picture, '
      'which it could judge by content', () async {
    collectReports();
    final program = ascii.encode('MZ and the rest');

    final outcome = await openWith(
      TargetPlatform.linux,
      _item('a.png'),
      file: () async => program,
    );

    expect(outcome, const MediaViewerActionOutcome.unsupported());
    expect(steps, isEmpty);
    expect(
      await openWith(
        TargetPlatform.linux,
        _item('a.txt'),
        file: () async => ascii.encode('M'),
      ),
      done,
    );
  });

  group('the opened copy', () {
    test('stays after the open, alone in a folder that the next open '
        'removes', () async {
      await openWith(TargetPlatform.linux, _item('a.txt'));
      final first = File(paths.single);
      expect(first.parent.listSync(), hasLength(1));

      await openWith(TargetPlatform.linux, _item('b.txt'));

      expect(first.parent.existsSync(), isFalse);
      expect(File(paths.last).existsSync(), isTrue);
    });

    test('stays while its own open still runs, and goes at the next open after '
        'that', () async {
      final gate = phoneGate = Completer<void>();
      final running = openWith(TargetPlatform.android, _item('a.txt'));
      while (paths.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      final first = File(paths.single);

      await openWith(TargetPlatform.linux, _item('b.txt'));
      expect(first.existsSync(), isTrue);

      gate.complete();
      expect(await running, done);
      await openWith(TargetPlatform.linux, _item('c.txt'));
      expect(first.parent.existsSync(), isFalse);
    });

    test('goes when the app asks, except one whose open still runs', () async {
      await openWith(TargetPlatform.linux, _item('a.txt'));
      final opened = File(paths.single);
      final gate = phoneGate = Completer<void>();
      final running = openWith(TargetPlatform.android, _item('b.txt'));
      while (paths.length < 2) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      // The second open removes the first copy, so another stands in for it.
      final left = Directory('${opened.parent.path}left')..createSync();
      File('${left.path}/a.txt').writeAsBytesSync(_bytes);

      await MediaViewerActions.removeOpenedCopies();

      expect(left.existsSync(), isFalse);
      expect(File(paths.last).existsSync(), isTrue);

      gate.complete();
      expect(await running, done);
      await MediaViewerActions.removeOpenedCopies();
      expect(File(paths.last).parent.existsSync(), isFalse);
    });

    test('goes a day later when Download saves a file by its path', () async {
      await openWith(TargetPlatform.linux, _item('a.txt'));
      final opened = File(paths.single);
      final folder = Directory.systemTemp.createTempSync('own');
      addTearDown(() => folder.deleteSync(recursive: true));
      final own = File('${folder.path}/a.txt')..writeAsBytesSync(_bytes);

      Future<void> saveAfter(Duration age) =>
          withPrivateCopy(own.path, (_) async {}, now: DateTime.now().add(age));

      await saveAfter(const Duration(hours: 23));
      expect(opened.existsSync(), isTrue);
      await saveAfter(const Duration(days: 2));
      expect(opened.parent.existsSync(), isFalse);
    });

    test('leaves the folder of another app alone', () async {
      final other = Directory.systemTemp.createTempSync(
        'media_viewer_open_with_another-app_',
      );
      addTearDown(() => other.deleteSync(recursive: true));

      await openWith(TargetPlatform.linux, _item('a.txt'));
      await MediaViewerActions.removeOpenedCopies();

      expect(other.existsSync(), isTrue);
    });

    test('sits in a folder only this user reads', () async {
      await openWith(TargetPlatform.linux, _item('a.txt'));

      final mode = File(paths.single).parent.statSync().mode;
      expect(mode & 0x3F, 0, reason: 'no group or other bits');
    }, skip: Platform.isWindows ? 'Windows has no mode bits' : false);

    test(
      "is a copy of a path file, without the original's right to run",
      () async {
        final folder = Directory.systemTemp.createTempSync('origin');
        addTearDown(() => folder.deleteSync(recursive: true));
        final origin = File('${folder.path}/tool.txt')
          ..writeAsBytesSync(_bytes);
        Process.runSync('chmod', ['755', origin.path]);
        var reads = 0;

        final outcome = await openWith(
          TargetPlatform.macOS,
          MediaViewerItem.file(
            MediaViewerFile.path(origin.path, name: 'tool.txt'),
          ),
          file: () async {
            reads++;
            return _bytes;
          },
        );

        expect(outcome, done);
        expect(paths.single, isNot(origin.path));
        expect(contents.single, _bytes);
        expect(File(paths.single).statSync().mode & 0x49, 0);
        expect(reads, 0, reason: 'a big file is not held in memory');
      },
      skip: Platform.isWindows ? 'Windows has no mode bits' : false,
    );
  });

  test('iOS ends as done when the plugin never answers, keeps the copy, and '
      'ignores a late answer', () async {
    final reported = collectReports();
    for (final late in [ResultType.noAppToOpen, ResultType.error]) {
      final gate = phoneGate = Completer<void>();
      phoneAnswer = late;

      final outcome = await openWith(TargetPlatform.iOS, _item('a.pdf'));
      expect(outcome, done);

      gate.complete();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(File(paths.last).existsSync(), isTrue, reason: late.name);
    }
    expect(reported, isEmpty);
  });

  test('Android waits for an answer past the iOS limit', () async {
    final gate = phoneGate = Completer<void>();
    phoneAnswer = ResultType.noAppToOpen;
    Timer(_answerLimit * 3, gate.complete);

    expect(await openWith(TargetPlatform.android, _item('a.xyz')), noApp);
  });

  test('no app, on a phone or a desktop, ends as no app and removes the '
      'copy', () async {
    phoneAnswer = ResultType.noAppToOpen;
    onLaunch = () async => false;

    expect(await openWith(TargetPlatform.android, _item('a.xyz')), noApp);
    expect(File(paths.last).parent.existsSync(), isFalse);
    for (final platform in [TargetPlatform.macOS, TargetPlatform.windows]) {
      expect(await openWith(platform, _item('a.xyz')), noApp);
      expect(File(paths.last).parent.existsSync(), isFalse);
    }
  });

  test('Linux, which names no reason for a refused launch, ends as no app and '
      'reports it silently', () async {
    final reported = collectReports();
    onLaunch = () async => throw PlatformException(code: 'Launch Error');

    expect(await openWith(TargetPlatform.linux, _item('a.xyz')), noApp);

    expect(reported.single.exception, isA<PlatformException>());
    expect(reported.single.silent, isTrue);
  });

  test('a failed launch is reported by its error code, with no path or file '
      'name', () async {
    final reported = collectReports();
    phoneAnswer = ResultType.error;
    onLaunch = () async => throw PlatformException(
      code: 'open_error',
      message: 'Failed to open file:///C:/Users/jane/secret.pdf',
      details: 'secret.pdf',
    );

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      await openWith(platform, _item('secret.pdf'));
    }

    expect(
      reported.map((report) {
        final error = report.exception as PlatformException;
        return (error.code, error.message, error.details);
      }),
      [
        ('error', null, null),
        ('open_error', null, null),
        ('open_error', null, null),
      ],
    );
  });

  test('a failed open is reported and removes the copy', () async {
    final reported = collectReports();
    phoneAnswer = ResultType.error;
    onLaunch = () async => throw PlatformException(code: 'open_error');

    for (final platform in [TargetPlatform.iOS, TargetPlatform.windows]) {
      expect(
        await openWith(platform, _item('a.pdf')),
        isA<MediaViewerActionFailed>(),
      );
      expect(File(paths.last).parent.existsSync(), isFalse);
    }

    expect(reported, hasLength(2));
    expect(reported.map((report) => report.silent), everyElement(isFalse));
  });

  test('a loader that fails opens nothing, and its report is left to the '
      'viewer', () async {
    final reported = collectReports();

    final outcome = await openWith(
      TargetPlatform.macOS,
      _item('a.pdf'),
      file: () async => throw StateError('offline'),
    );

    expect(outcome, isA<MediaViewerActionFailed>());
    expect(steps, isEmpty);
    expect(reported, isEmpty);
  });

  test('a file that cannot be marked does not open on Windows, and opens on '
      'macOS', () async {
    final reported = collectReports();
    markError = const FileSystemException('no streams on this drive');

    expect(
      await openWith(TargetPlatform.windows, _item('a.pdf')),
      isA<MediaViewerActionFailed>(),
    );
    expect(paths, isEmpty);

    expect(await openWith(TargetPlatform.macOS, _item('a.pdf')), done);
    expect(reported, hasLength(2));
  });

  test('macOS holds the opened file as come from the internet', () async {
    late String mark;
    final action = MediaViewerOpenWithAction(
      launch: (uri) async {
        paths.add(uri.toFilePath());
        final read = Process.runSync('/usr/bin/xattr', [
          '-p',
          'com.apple.quarantine',
          uri.toFilePath(),
        ]);
        mark = read.stdout as String;
        return true;
      },
      platform: const MediaViewerPlatform(targetPlatform: TargetPlatform.macOS),
    );

    await action.run(
      MediaViewerActionRun(
        context: _UnreadContext(),
        item: _item('a b.pdf'),
        file: () async => _bytes,
        anchor: Rect.zero,
      ),
    );

    expect(mark, startsWith('0081;'));
  }, skip: Platform.isMacOS ? false : 'needs the macOS xattr tool');

  /// Opens the real viewer on one file and presses Open with on the bar.
  Future<void> pressOpenWith(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
    Finder? until,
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
        actions: [MediaViewerAction.ready(actionOn(platform))],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(StratumIconButton).last);
    // The file system answers only outside the test's fake time.
    bool hasEnded() =>
        steps.isNotEmpty && (until == null || until.evaluate().isNotEmpty);
    for (var i = 0; i < 500 && !hasEnded(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    // Lets the copy's removal end.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('no app shows the no-app Toast with no Retry', (tester) async {
    phoneAnswer = ResultType.noAppToOpen;

    await pressOpenWith(tester, until: find.text('No app opens this file'));

    expect(steps, ['phone a.zip']);
    expect(find.text('No app opens this file'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  testWidgets('on iOS a plugin that never answers leaves the button busy only '
      'to the limit, with no Toast', (tester) async {
    phoneGate = Completer<void>();

    await pressOpenWith(tester, platform: TargetPlatform.iOS);
    await tester.pumpAndSettle();

    expect(steps, ['phone a.zip']);
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
    expect(find.text('No app opens this file'), findsNothing);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('an opened file shows no Toast', (tester) async {
    await pressOpenWith(tester);

    expect(steps, ['phone a.zip']);
    expect(find.text('No app opens this file'), findsNothing);
    expect(find.text('Saved'), findsNothing);
    expect(find.text('Retry'), findsNothing);
  });

  test('openWith() lists the ready action, with the given label', () {
    final action = MediaViewerActions.openWith(label: 'Hand over');

    expect(
      action,
      isA<MediaViewerReadyEntry>()
          .having((entry) => entry.action.label, 'label', 'Hand over')
          .having(
            (entry) => entry.action.role,
            'role',
            MediaViewerReadyRole.openWith,
          ),
    );
  });
}
