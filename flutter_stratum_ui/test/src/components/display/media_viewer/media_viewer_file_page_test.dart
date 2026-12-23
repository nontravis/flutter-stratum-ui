import 'dart:async';
import 'dart:typed_data' show ByteData, Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show ValueChanged, debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_svg/flutter_svg.dart' show SvgPicture;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'fake_open_with_action.dart';
import 'guarded_picture_fixtures.dart';
import 'load_reports.dart';

const Size _phone = Size(390, 844);
final GlobalKey _openerKey = GlobalKey();

/// The card's one line for a file whose load failed.
const String _loadFailed = "Couldn't load the file. Try again.";

/// Bytes of a text file that loads and then shows the card, not being UTF-8.
Uint8List _notText(int length) => Uint8List(length)..[0] = 0xFF;

/// The mark of the cannot-preview card, apart from the strip's mark tiles.
Finder cardMark() => find.descendant(
  of: find.byType(MediaViewerCannotPreview),
  matching: find.byType(FileMark),
);

/// Moves the viewer past several items without a rest.
typedef _PassBy = Future<void> Function(WidgetTester tester);

void main() {
  late ReadyPicture picture;
  late MediaViewerFile bytes;

  setUp(() {
    bytes = MediaViewerFile.bytes(
      Uint8List(2048),
      name: 'report.pdf',
      mimeType: 'application/pdf',
      byteSize: 2048,
    );
  });

  /// A file whose loader waits on the returned completer, reporting progress
  /// through the captured callback.
  (MediaViewerFile, Completer<Uint8List>, List<ValueChanged<double>>) pending({
    String name = 'slide.txt',
    List<int>? calls,
  }) {
    final completer = Completer<Uint8List>();
    final reports = <ValueChanged<double>>[];
    final file = MediaViewerFile.load((onProgress) {
      calls?.add(calls.length);
      reports.add(onProgress);
      return completer.future;
    }, name: name);
    return (file, completer, reports);
  }

  /// A file whose loader hands [data] and counts its runs in [calls].
  MediaViewerFile counted(
    List<int> calls,
    Uint8List Function() data, {
    String name = 'slide.txt',
    String? mimeType,
  }) => MediaViewerFile.load(
    (_) async {
      calls.add(calls.length);
      return data();
    },
    name: name,
    mimeType: mimeType,
  );

  /// Opens the viewer on an image followed by [files] as file items.
  Future<void> open(
    WidgetTester tester,
    List<MediaViewerFile> files, {
    MediaViewerItem? first,
    List<MediaViewerItem> rest = const [],
    Size window = _phone,
    double devicePixelRatio = 1,
    double textScale = 1,
    bool disableAnimations = false,
    String? cannotPreviewLabel,
    String? retryLabel,
    String? loadFailedLabel,
    String? openWithLabel,
    FakeOpenWithAction? openWith,
    TargetPlatform platform = TargetPlatform.macOS,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = devicePixelRatio;
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      tester.view.reset();
    });
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: const [Locale('en'), Locale('th')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
          ),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: openWith == null ? child! : StratumToastHost(child: child!),
          ),
        ),
        home: SizedBox(key: _openerKey),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: [
          first ?? MediaViewerItem.image(picture),
          for (final file in files) MediaViewerItem.file(file),
          ...rest,
        ],
        cannotPreviewLabel: cannotPreviewLabel,
        retryLabel: retryLabel,
        loadFailedLabel: loadFailedLabel,
        openWithLabel: openWithLabel,
        actions: [if (openWith != null) MediaViewerAction.ready(openWith)],
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Pages to the item at [index] and lets the page settle, without waiting
  /// on a spinner that never stops.
  Future<void> showItem(WidgetTester tester, int index) async {
    tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(index);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Finder retryButton() => find.byWidgetPredicate(
    (widget) => widget is StratumButton && widget.label == 'Retry',
  );

  /// The page's Open with button, apart from the one on the top bar.
  Finder openWithButton() => find.byType(MediaViewerOpenWithButton);

  Finder openWithOnBar(String label) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  MediaViewerFile failing() => MediaViewerFile.load(
    (_) async => throw StateError('no network'),
    name: 'slide.txt',
  );

  /// Pumps one page of [item] alone, as a page beside the current one.
  Future<void> pumpPage(
    WidgetTester tester,
    MediaViewerItem item,
    MediaViewerFileCache cache, {
    bool isScrubbing = false,
  }) => tester.pumpWidget(
    MaterialApp(
      home: StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.dark,
        child: MediaViewerPage(
          item: item,
          position: 1,
          count: 1,
          files: cache,
          isScrubbing: isScrubbing,
        ),
      ),
    ),
  );

  group('load a file only when needed', () {
    testWidgets('a loader runs only when its page shows', (tester) async {
      final calls = <int>[];
      final (file, completer, _) = pending(calls: calls);
      await open(tester, [file]);
      expect(calls, isEmpty);

      await showItem(tester, 1);
      expect(calls, hasLength(1));
      completer.complete(_notText(1));
      await tester.pumpAndSettle();
    });

    Future<void> holdKey(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 35));
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    }

    for (final (name, isReduced, passBy) in <(String, bool, _PassBy)>[
      ('a held key', false, holdKey),
      ('reduced motion: a held key', true, holdKey),
      (
        'quick swipes',
        false,
        (tester) async {
          for (var i = 0; i < 5; i++) {
            await tester.fling(
              find.byType(MediaViewer),
              const Offset(-250, 0),
              2500,
            );
            await tester.pump(const Duration(milliseconds: 40));
          }
        },
      ),
    ]) {
      testWidgets('$name past five files loads only the one the pager rests '
          'on', (tester) async {
        final loaded = <int>[];
        await open(
          tester,
          [
            for (var i = 1; i <= 5; i++)
              MediaViewerFile.load((_) async {
                loaded.add(i);
                return _notText(1);
              }, name: '$i.txt'),
          ],
          platform: TargetPlatform.iOS,
          disableAnimations: isReduced,
        );

        await passBy(tester);
        expect(loaded, isEmpty);
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pumpAndSettle();

        expect(
          tester.state<MediaViewerState>(find.byType(MediaViewer)).index,
          5,
        );
        expect(loaded, [5]);
      });
    }

    testWidgets('a page a finger holds half in view loads after a short wait', (
      tester,
    ) async {
      final calls = <int>[];
      final (file, completer, _) = pending(calls: calls);
      await open(tester, [file], platform: TargetPlatform.iOS);

      final finger = await tester.startGesture(_phone.center(Offset.zero));
      for (var i = 0; i < 5; i++) {
        await finger.moveBy(const Offset(-30, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(calls, isEmpty);

      await tester.pump(const Duration(seconds: 1));
      expect(calls, hasLength(1));
      completer.complete(_notText(1));
      await finger.up();
      await tester.pumpAndSettle();
      expect(calls, hasLength(1));
    });

    for (final hasCover in [true, false]) {
      testWidgets('a page swiped into view shows the loading look before it '
          'loads, ${hasCover ? 'over its cover' : 'alone with no cover'}', (
        tester,
      ) async {
        final calls = <int>[];
        final (file, completer, _) = pending(calls: calls);
        final cover = ReadyPicture(
          await tester.runAsync(() => createTestImage(width: 8, height: 4)) ??
              (throw StateError('no image')),
        );
        await open(
          tester,
          [],
          rest: [MediaViewerItem.file(file, cover: hasCover ? cover : null)],
          platform: TargetPlatform.iOS,
        );
        Finder onPage(Type type) => find.descendant(
          of: find.byType(MediaViewerFilePage),
          matching: find.byType(type),
        );
        void expectLook() {
          expect(onPage(StratumSpinnerIndeterminate), findsOneWidget);
          expect(onPage(Image), hasCover ? findsOneWidget : findsNothing);
        }

        final finger = await tester.startGesture(_phone.center(Offset.zero));
        for (var i = 0; i < 5; i++) {
          await finger.moveBy(const Offset(-40, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(calls, isEmpty);
        expectLook();
        await finger.up();
        await tester.pump(const Duration(milliseconds: 16));
        expectLook();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(calls, hasLength(1));
        expectLook();

        completer.complete(_notText(1));
        await tester.pumpAndSettle();
        expect(onPage(StratumSpinnerIndeterminate), findsNothing);
      });
    }

    testWidgets('a page passed while the strip scrubs shows its cover, else '
        'its mark, and loads nothing', (tester) async {
      final calls = <int>[];
      final cache = MediaViewerFileCache();
      addTearDown(cache.dispose);
      final cover = ReadyPicture(
        await tester.runAsync(() => createTestImage(width: 8, height: 4)) ??
            (throw StateError('no image')),
      );
      final onPage = find.descendant(
        of: find.byType(MediaViewerFilePage),
        matching: find.byType(FileMark),
      );
      final file = counted(calls, () => _notText(1));

      await pumpPage(
        tester,
        MediaViewerItem.file(file),
        cache,
        isScrubbing: true,
      );
      expect(onPage, findsOneWidget);

      final covered = MediaViewerItem.file(file, cover: cover);
      await pumpPage(tester, covered, cache, isScrubbing: true);
      expect(onPage, findsNothing);
      expect(
        find.descendant(
          of: find.byType(MediaViewerFilePage),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
      expect(calls, isEmpty);

      await pumpPage(tester, covered, cache);
      await tester.pumpAndSettle();
      expect(calls, hasLength(1));
      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    });

    testWidgets('a loading page shows a centered spinner, determinate with '
        'progress', (tester) async {
      final (file, completer, reports) = pending();
      await open(tester, [file]);
      await showItem(tester, 1);

      final spinner = find.byType(StratumSpinner);
      expect(spinner, findsOneWidget);
      expect(
        tester.widget<StratumSpinner>(spinner).type,
        StratumSpinnerType.indeterminate,
      );
      expect(tester.getCenter(spinner), _phone.center(Offset.zero));

      reports.single(0.4);
      await tester.pump();
      final determinate = tester.widget<StratumSpinner>(spinner);
      expect(determinate.type, StratumSpinnerType.progress);
      expect(determinate.value, 0.4);

      completer.complete(_notText(1));
      await tester.pumpAndSettle();
      expect(spinner, findsNothing);
    });

    testFailedLoads(
      'a throwing loader falls back to the card with its own line '
      'over a Retry button',
      (tester) async {
        final file = MediaViewerFile.load(
          (_) async => throw StateError('no network'),
          name: 'slide.txt',
        );
        await open(tester, [file]);
        await showItem(tester, 1);
        await tester.pumpAndSettle();

        expect(find.text('Cannot preview'), findsNothing);
        expect(find.text("The file couldn't be opened."), findsNothing);
        expect(
          tester.getBottomLeft(find.text(_loadFailed)).dy,
          lessThan(tester.getTopLeft(retryButton()).dy),
        );
        expect(find.byType(StratumSpinner), findsNothing);
      },
    );

    testFailedLoads(
      'a failed load shows its own line and none of the thrown text',
      (tester) async {
        final handle = tester.ensureSemantics();
        final file = MediaViewerFile.load(
          (_) async => throw StateError('GET /slide.txt?token=abc failed'),
          name: 'slide.txt',
        );
        await open(tester, [file]);
        await showItem(tester, 1);
        await tester.pumpAndSettle();

        expect(find.text(_loadFailed), findsOneWidget);
        expect(find.bySemanticsLabel(_loadFailed), findsOneWidget);
        expect(find.textContaining('token=abc'), findsNothing);
        expect(find.bySemanticsLabel(RegExp('token=abc')), findsNothing);
        handle.dispose();
      },
    );

    testFailedLoads('Retry runs the loader again', (tester) async {
      var calls = 0;
      final file = MediaViewerFile.load((_) async {
        calls++;
        if (calls == 1) throw StateError('first try');
        return _notText(1);
      }, name: 'slide.txt');
      await open(tester, [file]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      await tester.tap(retryButton());
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text(_loadFailed), findsNothing);
      expect(retryButton(), findsNothing);
      expect(find.text('Cannot preview'), findsOneWidget);
    });

    testWidgets('a second view reuses the loaded file', (tester) async {
      final calls = <int>[];
      final (file, completer, _) = pending(calls: calls);
      await open(tester, [file]);
      await showItem(tester, 1);
      completer.complete(_notText(1));
      await tester.pumpAndSettle();

      await showItem(tester, 0);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(find.text('Cannot preview'), findsOneWidget);
    });

    testWidgets('a second view while the loader still runs joins that load', (
      tester,
    ) async {
      final calls = <int>[];
      final (file, completer, _) = pending(calls: calls);
      await open(tester, [file]);
      await showItem(tester, 1);
      await showItem(tester, 0);
      await showItem(tester, 1);

      completer.complete(_notText(1));
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(find.byType(StratumSpinner), findsNothing);
      expect(find.text('Cannot preview'), findsOneWidget);
    });

    testFailedLoads(
      'Retry runs a loader that throws before it returns a future',
      (tester) async {
        var calls = 0;
        final file = MediaViewerFile.load((_) {
          calls++;
          if (calls == 1) throw StateError('first try');
          return Future.syncValue(_notText(1));
        }, name: 'slide.txt');
        await open(tester, [file]);
        await showItem(tester, 1);
        await tester.pumpAndSettle();
        expect(find.text(_loadFailed), findsOneWidget);

        await tester.tap(retryButton());
        await tester.pumpAndSettle();

        expect(calls, 2);
        expect(retryButton(), findsNothing);
      },
    );

    test('releasing an item frees its bytes and loads it afresh', () async {
      final cache = MediaViewerFileCache();
      var calls = 0;
      final item = MediaViewerItem.file(
        MediaViewerFile.load((_) async {
          calls++;
          return Uint8List(1);
        }, name: 'a.bin'),
      );
      await cache.bytesOf(item);

      cache.release(item);

      expect(cache.stateOf(item).value, isA<MediaViewerFileIdle>());
      await cache.bytesOf(item);
      expect(calls, 2);
    });

    test(
      'the cache keys an item by identity and keeps what it loaded',
      () async {
        final cache = MediaViewerFileCache();
        var calls = 0;
        final file = MediaViewerFile.load((_) async {
          calls++;
          return Uint8List.fromList([1, 2]);
        }, name: 'a.bin');
        final item = MediaViewerItem.file(file);
        final twin = MediaViewerItem.file(file);

        expect(await cache.bytesOf(item), [1, 2]);
        expect(await cache.bytesOf(item), [1, 2]);
        expect(calls, 1);
        expect(cache.stateOf(item).value, isA<MediaViewerFileReady>());
        expect(cache.stateOf(twin).value, isA<MediaViewerFileIdle>());

        cache.dispose();
        expect(await cache.bytesOf(item), [1, 2]);
        expect(calls, 2);
      },
    );

    testWidgets('paging back to a dropped file shows the spinner and loads '
        'again', (tester) async {
      final calls = <int>[];
      final reloads = <Completer<Uint8List>>[];
      final dropped = MediaViewerFile.load((_) {
        calls.add(calls.length);
        final completer = Completer<Uint8List>();
        reloads.add(completer);
        return completer.future;
      }, name: 'slide.txt');
      final big = <int>[];
      await open(tester, [
        dropped,
        counted(big, () => _notText(40 << 20)),
        counted(big, () => _notText(40 << 20)),
      ]);
      await showItem(tester, 1);
      reloads.single.complete(_notText(1 << 20));
      await tester.pumpAndSettle();
      await showItem(tester, 2);
      await showItem(tester, 3);
      await tester.pumpAndSettle();

      await showItem(tester, 1);

      expect(calls, hasLength(2));
      expect(find.byType(StratumSpinner), findsOneWidget);
      reloads.last.complete(_notText(1 << 20));
      await tester.pumpAndSettle();
      expect(find.byType(StratumSpinner), findsNothing);
      expect(find.text('Cannot preview'), findsOneWidget);
    });

    testWidgets('paging to a neighbor reloads nothing', (tester) async {
      final calls = <int>[];
      await open(tester, [
        counted(calls, () => _notText(40 << 20)),
        counted(calls, () => _notText(40 << 20)),
      ]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();
      await showItem(tester, 2);
      await tester.pumpAndSettle();

      await showItem(tester, 1);
      await showItem(tester, 2);
      await tester.pumpAndSettle();

      expect(calls, hasLength(2));
      expect(find.byType(StratumSpinner), findsNothing);
    });
  });

  group('show the cannot-preview card', () {
    testWidgets('a kind with no preview shows its card from the first frame '
        'and runs no loader, and reads the size an action loads', (
      tester,
    ) async {
      final calls = <int>[];
      final cache = MediaViewerFileCache();
      addTearDown(cache.dispose);
      final item = MediaViewerItem.file(
        counted(calls, () => Uint8List(2048), name: 'slide.pdf'),
      );

      await pumpPage(tester, item, cache);
      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('2 KB'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      expect(calls, isEmpty);

      await cache.bytesOf(item);
      await tester.pump();
      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('2 KB'), findsOneWidget);
    });

    testWidgets('a PDF with no previewer shows the card', (tester) async {
      await open(tester, [bytes]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text("The file couldn't be opened."), findsNothing);
    });

    testWidgets('a file over the preview limit shows its card with Open with '
        'from the first frame and runs no loader', (tester) async {
      final calls = <int>[];
      final file = MediaViewerFile.load(
        (_) async {
          calls.add(calls.length);
          return _notText(1);
        },
        name: 'slide.txt',
        byteSize: kMediaViewerMaxPreviewBytes + 1,
      );
      await open(tester, [file], openWith: FakeOpenWithAction());
      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
      await tester.pump();

      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('104.9 MB'), findsOneWidget);
      expect(openWithButton(), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text("The file couldn't be opened."), findsNothing);
      expect(retryButton(), findsNothing);
      expect(calls, isEmpty);
    });

    testFailedLoads(
      'an action whose load fails leaves the card of a kind with no '
      'preview as it is',
      (tester) async {
        final cache = MediaViewerFileCache();
        addTearDown(cache.dispose);
        final item = MediaViewerItem.file(
          MediaViewerFile.load(
            (_) async => throw StateError('no network'),
            name: 'slide.pdf',
          ),
        );
        await pumpPage(tester, item, cache);

        await expectLater(cache.bytesOf(item), throwsStateError);
        await tester.pump();

        expect(find.text('Cannot preview'), findsOneWidget);
        expect(find.text("The file couldn't be opened."), findsNothing);
        expect(retryButton(), findsNothing);
      },
    );

    testWidgets('a card shows the kind mark, name, and size with no Open with '
        'when none is listed', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, [bytes]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('report.pdf'), findsOneWidget);
      expect(find.text('2 KB'), findsOneWidget);
      expect(cardMark(), findsOneWidget);
      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('Open with'), findsNothing);
      expect(retryButton(), findsNothing);
      expect(
        tester.getCenter(cardMark()).dy,
        closeTo(tester.getCenter(find.text('report.pdf')).dy, 40),
      );
      final card = tester
          .getRect(cardMark())
          .expandToInclude(tester.getRect(find.text('report.pdf')));
      expect(card.center.dx, closeTo(_phone.center(Offset.zero).dx, 1));
      expect(
        find.bySemanticsLabel(RegExp('report.pdf, .*2 KB')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets("a card shows and reads a stranger's name without the "
        'characters that fool a reader', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, [
        MediaViewerFile.bytes(Uint8List(2048), name: 'photo\u202Egpj.apk\nok'),
        MediaViewerFile.bytes(Uint8List(2048), name: '${'x' * 5000}\u202E.apk'),
      ]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('photogpj.apk ok'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'^photogpj\.apk ok, .*2 KB$')),
        findsOneWidget,
      );

      await showItem(tester, 2);
      await tester.pumpAndSettle();
      expect(find.textContaining(RegExp(r'^x+…x+\.apk$')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a card whose file name shows nothing names the kind of file '
        'once', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, [
        MediaViewerFile.bytes(Uint8List(2048), name: ' \u202E '),
      ]);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('file'), findsOneWidget);
      expect(find.bySemanticsLabel('file, 2 KB'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('long card text wraps', (tester) async {
      final long = 'a long line of text ' * 6;
      final longName = '${'very-long-name ' * 6}.zip';
      final file = MediaViewerFile.bytes(
        Uint8List(8),
        name: longName,
        byteSize: 123456789012345,
      );
      await open(
        tester,
        [file],
        window: const Size(320, 640),
        textScale: 2,
        cannotPreviewLabel: long,
      );
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      for (final text in [
        find.text(long),
        find.text(longName),
        find.text('123456.8 GB'),
      ]) {
        final box = tester.renderObject<RenderParagraph>(text);
        expect(
          box.size.height,
          greaterThan(box.getMinIntrinsicHeight(double.infinity) * 1.5),
        );
      }
    });

    for (final (platform, side) in [
      (TargetPlatform.macOS, 44.0),
      (TargetPlatform.android, 48.0),
    ]) {
      testFailedLoads('the card buttons keep the chrome target size on '
          '$platform', (tester) async {
        final file = MediaViewerFile.load(
          (_) async => throw StateError('x'),
          name: 'slide.txt',
        );
        await open(tester, [file], platform: platform);
        await showItem(tester, 1);
        await tester.pumpAndSettle();

        final target = find.ancestor(
          of: retryButton(),
          matching: find.byType(TapTargetPadding),
        );
        expect(tester.getSize(target).width, greaterThanOrEqualTo(side));
        expect(tester.getSize(target).height, greaterThanOrEqualTo(side));
      });
    }

    testFailedLoads(
      'the retry and load-failed params win on screen and in semantics',
      (tester) async {
        final handle = tester.ensureSemantics();
        final file = MediaViewerFile.load(
          (_) async => throw StateError('x'),
          name: 'slide.txt',
        );
        await open(
          tester,
          [file],
          retryLabel: 'Try again',
          loadFailedLabel: 'That did not load',
        );
        await showItem(tester, 1);
        await tester.pumpAndSettle();

        expect(find.text('Try again'), findsOneWidget);
        expect(find.bySemanticsLabel('Try again'), findsOneWidget);
        expect(find.bySemanticsLabel('Retry'), findsNothing);
        expect(find.text('That did not load'), findsOneWidget);
        expect(find.bySemanticsLabel('That did not load'), findsOneWidget);
        expect(find.text(_loadFailed), findsNothing);
        handle.dispose();
      },
    );

    testWidgets('the cannot-preview param wins on screen and in semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, [bytes], cannotPreviewLabel: 'No preview here');
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('No preview here'), findsOneWidget);
      expect(find.bySemanticsLabel('No preview here'), findsOneWidget);
      expect(find.text('Cannot preview'), findsNothing);
      handle.dispose();
    });
  });

  group('open the file from its page', () {
    testWidgets('the card shows Open with when it is listed and runs', (
      tester,
    ) async {
      final gate = Completer<void>();
      final action = FakeOpenWithAction(gate: gate);
      await open(tester, [bytes], openWith: action);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      final button = find.descendant(
        of: openWithButton(),
        matching: find.byType(StratumButton),
      );
      expect(
        tester.widget<StratumButton>(button).leadingIcon,
        PhosphorIconsRegular.arrowSquareOut,
      );
      expect(
        tester.getTopLeft(button).dy,
        greaterThan(tester.getBottomLeft(find.text('Cannot preview')).dy),
      );
      final target = tester.getRect(openWithButton());

      await tester.tap(button);
      await tester.pump();

      expect(action.runs.single.item.file, bytes);
      expect(action.runs.single.anchor, target);
      final onBar = openWithOnBar('Open with');
      expect(tester.widget<StratumButton>(button).loading, isTrue);
      expect(tester.widget<StratumIconButton>(onBar).loading, isTrue);
      await tester.tap(onBar);
      await tester.tap(button);
      await tester.pump();
      expect(action.runs, hasLength(1));

      gate.complete();
      await tester.pumpAndSettle();
      expect(tester.widget<StratumButton>(button).loading, isFalse);

      await tester.tap(onBar);
      await tester.pumpAndSettle();
      expect(action.runs, hasLength(2));
    });

    testWidgets('the card shows no Open with for a file the action does not '
        'take', (tester) async {
      await open(tester, [bytes], openWith: FakeOpenWithAction(canOpen: false));
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('Cannot preview'), findsOneWidget);
      expect(openWithButton(), findsNothing);
      expect(openWithOnBar('Open with'), findsNothing);
    });

    testWidgets('an audio file with no cover shows Open with', (tester) async {
      final action = FakeOpenWithAction();
      final song = MediaViewerFile.bytes(Uint8List(8), name: 'song.mp3');
      await open(tester, [song], openWith: action);
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      final mark = find.descendant(
        of: find.byType(MediaViewerFilePage),
        matching: find.byType(FileMark),
      );
      expect(
        tester.getTopLeft(openWithButton()).dy,
        greaterThan(tester.getBottomLeft(mark).dy),
      );
      await tester.tap(openWithButton());
      await tester.pumpAndSettle();
      expect(action.runs.single.item.file, song);
    });

    testWidgets('the open-with label param wins on screen and in semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(
        tester,
        [bytes],
        openWithLabel: 'Pick an app',
        openWith: FakeOpenWithAction(
          outcome: const MediaViewerActionOutcome.failed('x'),
        ),
      );
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('Pick an app'), findsOneWidget);
      expect(find.bySemanticsLabel('Pick an app'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Open with'), findsNothing);
      expect(openWithOnBar('Pick an app'), findsOneWidget);

      await tester.tap(openWithButton());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Pick an app failed. Try again.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 12));
      handle.dispose();
    });

    testWidgets("the action's own label wins over the open-with label param", (
      tester,
    ) async {
      await open(
        tester,
        [bytes],
        openWithLabel: 'Pick an app',
        openWith: FakeOpenWithAction(label: 'Hand over'),
      );
      await showItem(tester, 1);
      await tester.pumpAndSettle();

      expect(find.text('Hand over'), findsOneWidget);
      expect(openWithOnBar('Hand over'), findsOneWidget);
      expect(find.text('Pick an app'), findsNothing);
    });

    testFailedLoads('keyboard and focus: Tab reaches Open with, then Retry', (
      tester,
    ) async {
      final action = FakeOpenWithAction();
      await open(tester, [failing()], openWith: action);
      await showItem(tester, 1);
      await tester.pumpAndSettle();
      bool holdsFocus(Finder finder) => find
          .descendant(
            of: finder,
            matching: find.byElementPredicate(
              (element) => identical(
                element,
                FocusManager.instance.primaryFocus?.context,
              ),
            ),
          )
          .evaluate()
          .isNotEmpty;
      Future<void> pressTab() async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }

      for (var i = 0; i < 6 && !holdsFocus(openWithButton()); i++) {
        await pressTab();
      }
      expect(holdsFocus(openWithButton()), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(action.runs, hasLength(1));
      await pressTab();
      expect(holdsFocus(retryButton()), isTrue);
    });

    for (final (platform, side) in [
      (TargetPlatform.macOS, 44.0),
      (TargetPlatform.android, 48.0),
    ]) {
      testWidgets('target size: Open with keeps the chrome target size on '
          '$platform', (tester) async {
        await open(
          tester,
          [bytes],
          platform: platform,
          openWith: FakeOpenWithAction(),
        );
        await showItem(tester, 1);
        await tester.pumpAndSettle();

        final size = tester.getSize(openWithButton());
        expect(size.width, greaterThanOrEqualTo(side));
        expect(size.height, greaterThanOrEqualTo(side));
      });
    }

    testFailedLoads(
      'text scale: at twice the text size in a short window every '
      'page with Open with shows no overflow',
      (tester) async {
        await open(
          tester,
          [failing(), MediaViewerFile.bytes(Uint8List(8), name: 'song.mp3')],
          window: const Size(568, 320),
          textScale: 2,
          openWithLabel: 'Open this file with another app on the device',
          openWith: FakeOpenWithAction(),
        );
        for (final index in [1, 2]) {
          await showItem(tester, index);
          await tester.pumpAndSettle();
          expect(openWithButton(), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });

  /// A PNG of [width] by [height] px.
  Future<Uint8List> pngOf(
    WidgetTester tester, {
    required int width,
    required int height,
  }) async {
    var png = Uint8List(0);
    await tester.runAsync(() async {
      final image = await createTestImage(
        width: width,
        height: height,
        cache: false,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      png = Uint8List.sublistView(data ?? ByteData(0));
    });
    return png;
  }

  MediaViewerFile imageFile(Uint8List png) => MediaViewerFile.bytes(
    png,
    name: 'photo.png',
    mimeType: 'image/png',
    byteSize: png.length,
  );

  MediaViewerFile svgFile(Uint8List data) => MediaViewerFile.bytes(
    data,
    name: 'logo.svg',
    mimeType: 'image/svg+xml',
    byteSize: data.length,
  );

  /// An SVG whose dash pattern makes a parser loop for a very long time.
  final hostileSvg = Uint8List.fromList(
    [
      '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10">',
      '<path d="M0 0H10" stroke="red" stroke-dasharray="0.0001 0.0001"/>',
      '</svg>',
    ].join().codeUnits,
  );

  /// Lets the real async work of an image or SVG load finish.
  Future<void> settleLoad(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// The zoom the file page draws its current state in.
  Finder pageZoom() => find.descendant(
    of: find.byType(MediaViewerFilePage),
    matching: find.byType(MediaViewerZoom),
  );

  /// Every picture of the file page decoded from the loaded bytes.
  List<ResizeImage> decodesOf(WidgetTester tester) => tester
      .widgetList<Image>(
        find.descendant(
          of: find.byType(MediaViewerFilePage),
          matching: find.byType(Image),
        ),
      )
      .map((image) => image.image)
      .where((image) => sourceOf(image) is MediaViewerHeldImage)
      .whereType<ResizeImage>()
      .toList();

  /// The bytes holder a file page's decode draws from.
  MediaViewerHeldBytes heldOf(ImageProvider decode) =>
      (sourceOf(decode) as MediaViewerHeldImage).held;

  ResizeImage detailOf(WidgetTester tester, ImageProvider decode) =>
      mediaViewerDetailImage(
        tester.element(find.byType(MediaViewerFilePage)),
        sourceOf(decode),
      ) as ResizeImage;

  MediaViewerZoomController zoomOf(WidgetTester tester) =>
      tester.state<MediaViewerState>(find.byType(MediaViewer)).zoom;

  group('keep the opening file', () {
    testWidgets('a file over the cap that the viewer opens on stays loaded and '
        'draws', (tester) async {
      var calls = 0;
      final file = MediaViewerFile.load((_) async {
        calls++;
        return _notText(70 << 20);
      }, name: 'slide.txt');

      await open(tester, [], first: MediaViewerItem.file(file));

      expect(calls, 1);
      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    });
  });

  group('keep the file of a page on screen', () {
    MediaViewerFile big(List<int> calls) => MediaViewerFile.load((_) async {
      calls.add(calls.length);
      return _notText(40 << 20);
    }, name: 'slide.txt');

    testWidgets('a page that takes another item gives up the file it held', (
      tester,
    ) async {
      final cache = MediaViewerFileCache();
      addTearDown(cache.dispose);
      final calls = <int>[];
      final first = MediaViewerItem.file(big(calls));
      final second = MediaViewerItem.file(big(calls));
      await pumpPage(tester, first, cache);
      await tester.pump();

      await pumpPage(tester, second, cache);
      await tester.pump();

      expect(cache.stateOf(first).value, isA<MediaViewerFileIdle>());
      expect(cache.stateOf(second).value, isA<MediaViewerFileReady>());
    });

    testWidgets('a page reached by a second swipe before the first settles '
        'keeps its file and loads it once', (tester) async {
      final near = <int>[];
      final far = <int>[];
      await open(tester, [big(near), big(far)], platform: TargetPlatform.iOS);
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));

      Future<void> swipe() async {
        await tester.fling(
          find.byType(MediaViewer),
          const Offset(-250, 0),
          2500,
        );
        await tester.pump(const Duration(milliseconds: 40));
      }

      await swipe();
      await swipe();
      expect(state.index, 0, reason: 'the swipes must not have settled yet');
      await tester.pumpAndSettle();

      expect(state.index, 2);
      expect(near, isEmpty);
      expect(far, hasLength(1));
      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    });

    testWidgets('an animated page left by a far jump keeps its picture for the '
        'frame it still draws, and lets it go once it unmounts', (
      tester,
    ) async {
      await open(tester, [
        MediaViewerFile.load(
          (_) async => animatedGif(40, 30, loops: true),
          name: 'photo.gif',
          mimeType: 'image/gif',
        ),
        MediaViewerFile.load(
          (_) async => _notText(70 << 20),
          name: 'slide.txt',
        ),
        MediaViewerFile.bytes(Uint8List(1), name: 'note.bin'),
      ]);
      await showItem(tester, 2);
      await showItem(tester, 1);
      await settleLoad(tester);
      final held = heldOf(decodesOf(tester).single);
      expect(held.liveCodecs, 1);

      tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(3);

      expect(held.bytes, isNotNull);
      expect(held.liveCodecs, 1);
      await tester.pump();
      await settleLoad(tester);
      expect(tester.takeException(), isNull);
      expect(held.bytes, isNull);
      expect(held.liveCodecs, 0);
    });
  });

  group('keep no bytes of a picture file the viewer let go', () {
    testWidgets('a dropped picture file leaves no bytes behind, draws sharp '
        'when it loads again, and leaves its neighbor alone', (tester) async {
      final png = await pngOf(tester, width: 64, height: 48);
      final calls = <int>[];
      final neighborCalls = <int>[];
      final big = <int>[];
      MediaViewerFile counted(List<int> calls, Uint8List Function() data) =>
          MediaViewerFile.load(
            (_) async {
              calls.add(calls.length);
              return data();
            },
            name: 'photo.png',
            mimeType: 'image/png',
          );
      await open(tester, [
        counted(calls, () => Uint8List.fromList(png)),
        counted(neighborCalls, () => Uint8List.fromList(png)),
        counted(big, () => _notText(70 << 20)),
        counted(big, () => _notText(70 << 20)),
      ]);
      await showItem(tester, 1);
      await settleLoad(tester);
      final first = heldOf(decodesOf(tester).single);
      await showItem(tester, 2);
      await settleLoad(tester);
      final neighbor = heldOf(decodesOf(tester).single);
      await showItem(tester, 1);
      await showItem(tester, 2);
      await settleLoad(tester);
      expect(neighborCalls, hasLength(1));
      expect(heldOf(decodesOf(tester).single), same(neighbor));
      expect(first.bytes, isNotNull);

      await showItem(tester, 3);
      await showItem(tester, 4);
      await settleLoad(tester);

      expect(first.bytes, isNull);
      expect(neighbor.bytes, isNull);

      await showItem(tester, 1);
      await settleLoad(tester);

      expect(calls, hasLength(2));
      expect(find.byType(MediaViewerCannotPreview), findsNothing);
      expect(heldOf(decodesOf(tester).single).bytes, png);
      zoomOf(tester).zoomBy(3, _phone.center(Offset.zero));
      await settleLoad(tester);
      expect(decodesOf(tester), hasLength(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('closing the viewer leaves no decode of its files in the image '
        'cache', (tester) async {
      final png = await pngOf(tester, width: 64, height: 48);
      await open(tester, [
        imageFile(png),
        MediaViewerFile.bytes(
          animatedGif(40, 30, loops: true),
          name: 'photo.gif',
          mimeType: 'image/gif',
        ),
      ]);
      final decodes = <ImageProvider>[];
      for (final index in [1, 2]) {
        await showItem(tester, index);
        await settleLoad(tester);
        zoomOf(tester).zoomIn();
        await tester.pump();
        await settleLoad(tester);
        decodes.addAll(decodesOf(tester));
      }
      Future<List<bool>> cached() async => [
        for (final decode in decodes)
          PaintingBinding.instance.imageCache.containsKey(
            await decode.obtainKey(ImageConfiguration.empty),
          ),
      ];
      expect(decodes, hasLength(4));
      expect(await cached(), everyElement(isTrue));

      Navigator.of(tester.element(find.byType(MediaViewer))).pop();
      await tester.pumpAndSettle();

      expect(await cached(), everyElement(isFalse));
      expect(tester.takeException(), isNull);
    });

    testWidgets('closing the viewer leaves no bytes behind', (tester) async {
      final png = await pngOf(tester, width: 64, height: 48);
      await open(tester, [imageFile(png)]);
      await showItem(tester, 1);
      await settleLoad(tester);
      final held = heldOf(decodesOf(tester).single);

      Navigator.of(tester.element(find.byType(MediaViewer))).pop();
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsNothing);
      expect(held.bytes, isNull);
    });
  });

  group('let go of an animated picture file', () {
    /// An animated file that loads from a loader, so the viewer may drop it.
    MediaViewerFile animated() => MediaViewerFile.load(
      (_) async => animatedGif(40, 30, loops: true),
      name: 'photo.gif',
      mimeType: 'image/gif',
    );

    MediaViewerFile big() => MediaViewerFile.load(
      (_) async => _notText(70 << 20),
      name: 'slide.txt',
    );

    ui.Image frameOf(WidgetTester tester) => tester
        .widgetList<RawImage>(
          find.descendant(
            of: find.byType(MediaViewerFilePage),
            matching: find.byType(RawImage),
          ),
        )
        .map((raw) => raw.image)
        .nonNulls
        .first
        .clone();

    testWidgets('a dropped animated file leaves no codec behind', (
      tester,
    ) async {
      await open(tester, [animated(), big(), big()]);
      await showItem(tester, 1);
      await settleLoad(tester);
      final held = heldOf(decodesOf(tester).single);
      expect(held.liveCodecs, 1);

      await showItem(tester, 2);
      await showItem(tester, 3);
      await settleLoad(tester);

      expect(tester.takeException(), isNull);
      expect(held.bytes, isNull);
      expect(held.liveCodecs, 0);
    });

    testWidgets('closing the viewer leaves no codec behind', (tester) async {
      await open(tester, [animated()]);
      await showItem(tester, 1);
      await settleLoad(tester);
      final held = heldOf(decodesOf(tester).single);
      expect(held.liveCodecs, 1);

      Navigator.of(tester.element(find.byType(MediaViewer))).pop();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(held.liveCodecs, 0);
    });

    testWidgets('an animated file in view keeps playing while other files are '
        'dropped', (tester) async {
      await open(tester, [big(), animated()]);
      await showItem(tester, 1);
      await settleLoad(tester);
      await showItem(tester, 2);
      await settleLoad(tester);
      final held = heldOf(decodesOf(tester).single);
      final cache = tester
          .widget<MediaViewerFilePage>(find.byType(MediaViewerFilePage))
          .files;
      final first = frameOf(tester);
      addTearDown(first.dispose);

      await cache.bytesOf(MediaViewerItem.file(big()));
      await settleLoad(tester);
      await settleLoad(tester);

      final later = frameOf(tester);
      addTearDown(later.dispose);
      expect(held.liveCodecs, 1);
      expect(later.isCloneOf(first), isFalse);
    });
  });

  group('preview an image file', () {
    testWidgets('an image file shows as a zoomable picture', (tester) async {
      final png = await pngOf(tester, width: 64, height: 48);
      await open(tester, [imageFile(png)]);
      await showItem(tester, 1);
      await settleLoad(tester);

      expect(find.text('Cannot preview'), findsNothing);
      final decodes = decodesOf(tester);
      expect(decodes, hasLength(1));
      expect(heldOf(decodes.single).bytes, png);
      expect(tester.widget<MediaViewerZoom>(pageZoom()).controller, isNotNull);
      expect(
        tester
            .widgetList<RawImage>(find.byType(RawImage))
            .where((raw) => raw.image != null),
        isNotEmpty,
      );
    });

    testWidgets('screen reader: a loaded picture is heard once, as its page, '
        'and one that does not draw as its card', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final png = await pngOf(tester, width: 64, height: 48);
      final (good, goodBytes, _) = pending(name: 'good.png');
      final (bad, badBytes, _) = pending(name: 'bad.png');
      await open(tester, [good, bad]);
      Future<List<String>> heardOf(int index, void Function() arrive) async {
        await showItem(tester, index);
        tester.takeAnnouncements();
        arrive();
        await settleLoad(tester);
        await settleLoad(tester);
        return [
          for (final announcement in tester.takeAnnouncements())
            announcement.message,
        ];
      }

      expect(await heardOf(1, () => goodBytes.complete(png)), ['File 2 of 3']);
      expect(await heardOf(2, () => badBytes.complete(Uint8List(8))), [
        'Cannot preview',
      ]);
    });

    testWidgets('a neighbor image file page decodes at window size, not the '
        'detail size', (tester) async {
      final png = await pngOf(tester, width: 64, height: 48);
      final cache = MediaViewerFileCache();
      addTearDown(cache.dispose);
      await pumpPage(tester, MediaViewerItem.file(imageFile(png)), cache);
      await settleLoad(tester);

      final decodes = decodesOf(tester);
      expect(decodes, hasLength(1));
      final detail = detailOf(tester, decodesOf(tester).first);
      expect(
        decodes.single.width! * decodes.single.height!,
        lessThan(detail.width! * detail.height!),
      );
    });

    testWidgets('a big image file decodes no wider than the zoom range needs', (
      tester,
    ) async {
      final png = await pngOf(tester, width: 64, height: 48);
      await open(
        tester,
        [imageFile(png)],
        window: const Size(1200, 900),
        devicePixelRatio: 3,
      );
      await showItem(tester, 1);
      expect(decodesOf(tester), hasLength(1));

      zoomOf(tester).zoomIn();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final decodes = decodesOf(tester);
      final detail = detailOf(tester, decodesOf(tester).first);
      expect(decodes, hasLength(2));
      expect(
        decodes.any(
          (decode) =>
              decode.width == detail.width && decode.height == detail.height,
        ),
        isTrue,
      );
      expect(
        detail.width,
        lessThanOrEqualTo(1200 * MediaViewerZoomController.maxScale),
      );
      expect(detail.width! * detail.height!, lessThanOrEqualTo(16000000));
      expect(detail.policy, ResizeImagePolicy.fit);
      expect(detail.allowUpscaling, isFalse);
    });

    testWidgets('a very tall image file decodes within the pixel budget', (
      tester,
    ) async {
      final png = await pngOf(tester, width: 64, height: 6400);
      await open(
        tester,
        [imageFile(png)],
        window: const Size(1200, 900),
        devicePixelRatio: 3,
      );
      await showItem(tester, 1);
      zoomOf(tester).zoomIn();
      await tester.pump();
      await settleLoad(tester);

      final detail = detailOf(tester, decodesOf(tester).first);
      expect(detail.width! * detail.height!, lessThanOrEqualTo(16000000));
      expect(tester.takeException(), isNull);
      expect(find.text('Cannot preview'), findsNothing);
    });

    testWidgets('a scrubbed past image file decodes nothing from its bytes', (
      tester,
    ) async {
      final png = await pngOf(tester, width: 64, height: 48);
      final cache = MediaViewerFileCache();
      addTearDown(cache.dispose);
      final item = MediaViewerItem.file(imageFile(png));

      await pumpPage(tester, item, cache, isScrubbing: true);
      await settleLoad(tester);
      expect(
        find.descendant(
          of: find.byType(MediaViewerFilePage),
          matching: find.byType(Image),
        ),
        findsNothing,
      );

      await pumpPage(tester, item, cache);
      await settleLoad(tester);
      expect(decodesOf(tester), hasLength(1));
    });

    testWidgets(
      'a scrubbed past image file with a cover draws only the cover',
      (tester) async {
        final png = await pngOf(tester, width: 64, height: 48);
        final cover = ReadyPicture(
          await tester.runAsync(() => createTestImage(width: 8, height: 4)) ??
              (throw StateError('no image')),
        );
        final cache = MediaViewerFileCache();
        addTearDown(cache.dispose);

        await pumpPage(
          tester,
          MediaViewerItem.file(imageFile(png), cover: cover),
          cache,
          isScrubbing: true,
        );
        await settleLoad(tester);

        expect(decodesOf(tester), isEmpty);
        expect(
          find.descendant(
            of: find.byType(MediaViewerFilePage),
            matching: find.byType(Image),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('an image file that does not decode shows the card', (
      tester,
    ) async {
      final file = imageFile(Uint8List.fromList('not a picture'.codeUnits));
      await open(tester, [file]);
      await showItem(tester, 1);
      await settleLoad(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('photo.png'), findsOneWidget);
    });

    testWidgets('a file whose header is over the budget shows the card and '
        'draws nothing', (tester) async {
      final file = imageFile(hostilePng(16000, 16000));
      await open(tester, [file]);
      await showItem(tester, 1);
      await settleLoad(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('photo.png'), findsOneWidget);
      expect(
        tester
            .widgetList<RawImage>(
              find.descendant(
                of: find.byType(MediaViewerFilePage),
                matching: find.byType(RawImage),
              ),
            )
            .where((raw) => raw.image != null),
        isEmpty,
      );
    });

    testWidgets('an animated file over the zoom range shows the card', (
      tester,
    ) async {
      final gif = animatedGif(5000, 5000);
      await open(tester, [
        MediaViewerFile.bytes(
          gif,
          name: 'photo.gif',
          mimeType: 'image/gif',
          byteSize: gif.length,
        ),
      ]);
      await showItem(tester, 1);
      await settleLoad(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('photo.gif'), findsOneWidget);
    });

    for (final (name, data) in [
      ('does not decode', Uint8List.fromList('not a picture'.codeUnits)),
      ('has a header over the budget', hostilePng(16000, 16000)),
      ('has a readable header and corrupt data', corruptPng()),
    ]) {
      testWidgets('a file that loaded but does not draw shows its card '
          'outside the zoom at 1x: it $name', (tester) async {
        await open(tester, [imageFile(data)]);
        await showItem(tester, 1);
        await settleLoad(tester);

        expect(find.text('Cannot preview'), findsOneWidget);
        expect(tester.widget<MediaViewerZoom>(pageZoom()).controller, isNull);
        expect(
          find.ancestor(
            of: find.byType(MediaViewerCannotPreview),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is MediaViewerZoom && widget.controller != null,
            ),
          ),
          findsNothing,
        );
      });
    }

    testWidgets('an unreadable header shows the card with no error line and '
        'no Retry', (tester) async {
      await open(tester, [
        imageFile(Uint8List.fromList('not a picture'.codeUnits)),
      ]);
      await showItem(tester, 1);
      await settleLoad(tester);

      expect(find.text('Cannot preview'), findsOneWidget);
      expect(retryButton(), findsNothing);
      expect(
        tester
            .widget<MediaViewerCannotPreview>(
              find.byType(MediaViewerCannotPreview),
            )
            .hasFailed,
        isFalse,
      );
    });

    testWidgets('a real photo file within the budget keeps its sharp zoom '
        'decode', (tester) async {
      final png = await pngOf(tester, width: 64, height: 48);
      await open(
        tester,
        [imageFile(png)],
        window: const Size(1200, 900),
        devicePixelRatio: 3,
      );
      await showItem(tester, 1);
      zoomOf(tester).zoomIn();
      await tester.pump();
      await settleLoad(tester);

      final decodes = decodesOf(tester);
      final detail = detailOf(tester, decodesOf(tester).first);
      expect(find.text('Cannot preview'), findsNothing);
      expect(
        decodes.any(
          (decode) =>
              decode.width == detail.width && decode.height == detail.height,
        ),
        isTrue,
      );
    });

    testFailedLoads(
      'an image file that fails to load shows the card outside the '
      'zoom, and Retry loads the picture',
      (tester) async {
        final png = await pngOf(tester, width: 64, height: 48);
        var calls = 0;
        final file = MediaViewerFile.load(
          (_) async {
            calls++;
            if (calls == 1) throw StateError('first try');
            return png;
          },
          name: 'photo.png',
          mimeType: 'image/png',
        );
        await open(tester, [file]);
        await showItem(tester, 1);
        await tester.pumpAndSettle();

        expect(find.text(_loadFailed), findsOneWidget);
        expect(tester.widget<MediaViewerZoom>(pageZoom()).controller, isNull);

        await tester.tap(retryButton());
        await settleLoad(tester);

        expect(calls, 2);
        expect(find.text('Cannot preview'), findsNothing);
        expect(decodesOf(tester), hasLength(1));
        expect(
          tester.widget<MediaViewerZoom>(pageZoom()).controller,
          isNotNull,
        );
      },
    );

    testWidgets('an image item with no file still crossfades', (tester) async {
      final preview = ReadyPicture(
        await tester.runAsync(() => createTestImage(width: 8, height: 4)) ??
            (throw StateError('no image')),
      );
      final pending = PendingPicture();
      await open(
        tester,
        const [],
        first: MediaViewerItem.image(pending, preview: preview),
      );
      Finder shownAs(ImageProvider provider) => find.byWidgetPredicate(
        (widget) => widget is Image && sourceOf(widget.image) == provider,
      );
      expect(shownAs(preview), findsOneWidget);

      final arrived =
          await tester.runAsync(() => createTestImage(width: 8, height: 4)) ??
          (throw StateError('no image'));
      pending.arrive(arrived);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(shownAs(pending), findsOneWidget);
      expect(shownAs(preview), findsOneWidget);

      await tester.pumpAndSettle();
      expect(shownAs(pending), findsOneWidget);
      expect(shownAs(preview), findsNothing);
      expect(find.byType(MediaViewerFilePage), findsNothing);
    });
  });

  group('preview an SVG file', () {
    testWidgets('an SVG file shows the cannot-preview card with its name and '
        'size', (tester) async {
      await open(tester, [svgFile(hostileSvg)]);
      await showItem(tester, 1);
      await settleLoad(tester);

      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('logo.svg'), findsOneWidget);
      expect(find.text('134 B'), findsOneWidget);
      expect(find.byType(SvgPicture), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an SVG file card keeps the vector mark', (tester) async {
      await open(tester, [svgFile(hostileSvg)]);
      await showItem(tester, 1);
      await settleLoad(tester);

      expect(tester.widget<FileMark>(cardMark()).format, FileFormat.svg);
    });

    testWidgets('an SVG file with no extension keeps the vector mark', (
      tester,
    ) async {
      await open(tester, [
        MediaViewerFile.bytes(
          hostileSvg,
          name: 'logo',
          mimeType: 'image/svg+xml',
        ),
      ]);
      await showItem(tester, 1);
      await settleLoad(tester);

      expect(tester.widget<FileMark>(cardMark()).kind, StratumFileKind.vector);
    });
  });
}
