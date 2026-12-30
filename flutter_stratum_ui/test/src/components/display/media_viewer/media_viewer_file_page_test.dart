import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:math' as math;
import 'dart:typed_data' show ByteData, Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show ValueChanged, debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart' show RenderImage, RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, SystemMouseCursors;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action_outcome.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_announcement.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/held_image.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_svg/flutter_svg.dart' show SvgPicture;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/guarded_picture_fixtures.dart';
import '../../common/fakes/cursor_probe.dart' show cursorAt;
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'fake_open_with_action.dart';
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

/// Shows one page in the viewer's own scroll, held back until [ready] when it
/// is given.
class _OnePagePreviewer extends MediaViewerPreviewer {
  const new({this.ready, this.page = const SizedBox()});

  final Future<void>? ready;
  final Widget page;

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      request.pages(
        count: 1,
        aspectRatioOf: (_) => 1,
        pageBuilder: (_, index) =>
            SizedBox(key: ValueKey('page $index'), child: page),
        ready: ready,
      );
}

/// Shows one page that waits for the future in [ready], which may change.
class _ReloadingPreviewer extends MediaViewerPreviewer {
  new(Future<void> first) : ready = ValueNotifier(first);

  final ValueNotifier<Future<void>> ready;

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      ValueListenableBuilder(
        valueListenable: ready,
        builder: (context, ready, _) =>
            _OnePagePreviewer(ready: ready).build(context, request),
      );
}

/// Shows one page whose own box still waits, under the viewer's loading look.
class _PageLoadingPreviewer extends MediaViewerPreviewer {
  const new();

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      request.pages(
        count: 1,
        aspectRatioOf: (_) => 1,
        pageBuilder: (_, _) => request.loading(),
      );
}

/// Shows an empty box of its own, then the loading look, then one page.
class _LatePagesPreviewer extends MediaViewerPreviewer {
  final step = ValueNotifier<int>(0);

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      ValueListenableBuilder(
        valueListenable: step,
        builder: (context, step, _) => switch (step) {
          0 => const SizedBox(),
          1 => request.loading(),
          _ => const _OnePagePreviewer().build(context, request),
        },
      );
}

/// Shows the viewer's loading look, then a text of its own and no pages.
class _OwnLookPreviewer extends MediaViewerPreviewer {
  final isLoading = ValueNotifier<bool>(true);

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      ValueListenableBuilder(
        valueListenable: isLoading,
        builder: (context, isLoading, _) =>
            isLoading ? request.loading() : const Text('own look'),
      );
}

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
    List<MediaViewerPreviewer> previewers = const [],
    bool settles = true,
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
        previewers: previewers,
        cannotPreviewLabel: cannotPreviewLabel,
        retryLabel: retryLabel,
        loadFailedLabel: loadFailedLabel,
        openWithLabel: openWithLabel,
        actions: [if (openWith != null) MediaViewerAction.ready(openWith)],
      ),
    );
    if (settles) {
      await tester.pumpAndSettle();
    } else {
      // A spinner may still turn.
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
    }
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
    testWidgets('mouse cursor: a page that loads keeps the arrow', (
      tester,
    ) async {
      final (file, completer, _) = pending();
      await open(tester, [file]);
      await showItem(tester, 1);

      for (final at in [_phone.center(Offset.zero), const Offset(195, 200)]) {
        expect(
          await cursorAt(tester, at),
          SystemMouseCursors.basic,
          reason: '$at',
        );
      }
      completer.complete(_notText(1));
      await tester.pumpAndSettle();
    });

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
      testWidgets('a page swiped into view shows the loading look '
          '${hasCover ? 'over its cover' : 'alone with no cover'}', (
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
        Future<void> expectLook() async {
          // The load may have begun in the frame before.
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump();
          expect(onPage(StratumSpinnerIndeterminate), findsOneWidget);
          expect(onPage(Image), hasCover ? findsOneWidget : findsNothing);
        }

        final finger = await tester.startGesture(_phone.center(Offset.zero));
        for (var i = 0; i < 5; i++) {
          await finger.moveBy(const Offset(-40, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(calls, isEmpty);
        await expectLook();
        await finger.up();
        await tester.pump(const Duration(milliseconds: 16));
        await expectLook();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(calls, hasLength(1));
        await expectLook();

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

  /// Whether a file page shows its card, or every picture it draws has
  /// decoded.
  bool hasLanded(WidgetTester tester) {
    final page = find.byType(MediaViewerFilePage);
    final card = find.byType(MediaViewerCannotPreview);
    if (find.descendant(of: page, matching: card).evaluate().isNotEmpty) {
      return true;
    }
    final pictures = tester.widgetList<RawImage>(
      find.descendant(of: page, matching: find.byType(RawImage)),
    );
    return pictures.isNotEmpty && pictures.every((raw) => raw.image != null);
  }

  /// Lets the real async work of an image or SVG load finish, until [isDone],
  /// else until the file page has landed on its look.
  Future<void> settleLoad(
    WidgetTester tester, {
    bool Function()? isDone,
  }) async {
    final isSettled = isDone ?? () => hasLanded(tester);
    for (var i = 0; i < 10 || (i < 500 && !isSettled()); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 1));
  }

  /// The zoom the file page draws its current state in.
  Finder pageZoom() => find.descendant(
    of: find.byType(MediaViewerFilePage),
    matching: find.byType(MediaViewerZoom),
  );

  /// Every guard of the file page over a resize of the loaded bytes, as drawn.
  List<GuardedImage> drawnDecodesOf(WidgetTester tester) => tester
      .widgetList<Image>(
        find.descendant(
          of: find.byType(MediaViewerFilePage),
          matching: find.byType(Image),
        ),
      )
      .map((image) => image.image)
      .whereType<GuardedImage>()
      .where(
        (guard) => guard.inner is ResizeImage && sourceOf(guard) is HeldImage,
      )
      .toList();

  /// The resize under each of [drawnDecodesOf].
  List<ResizeImage> decodesOf(WidgetTester tester) => [
    for (final guard in drawnDecodesOf(tester)) guard.inner as ResizeImage,
  ];

  /// The bytes holder a file page's decode draws from.
  HeldBytes heldOf(ImageProvider decode) =>
      (sourceOf(decode) as HeldImage).held;

  ResizeImage detailOf(WidgetTester tester, ImageProvider decode) =>
      (mediaViewerDetailImage(
            tester.element(find.byType(MediaViewerFilePage)),
            sourceOf(decode),
          ) as GuardedImage).inner
          as ResizeImage;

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
      await settleLoad(tester, isDone: () => held.liveCodecs == 0);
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
        decodes.addAll(drawnDecodesOf(tester));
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
      await settleLoad(tester, isDone: () => held.liveCodecs == 0);

      expect(tester.takeException(), isNull);
      expect(held.bytes, isNull);
      expect(held.liveCodecs, 0);
    });

    testWidgets('closing the viewer leaves no codec behind', (tester) async {
      await open(tester, [animated()]);
      await showItem(tester, 1);
      await settleLoad(tester);
      final held = heldOf(decodesOf(tester).single);
      // The strip opens a codec of its own until its thumbnail is made.
      for (var i = 0; i < 50 && held.liveCodecs != 1; i++) {
        await settleLoad(tester);
      }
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
      bool hasMovedOn() {
        final frame = frameOf(tester);
        final isSame = frame.isCloneOf(first);
        frame.dispose();
        return !isSame;
      }

      await settleLoad(tester, isDone: hasMovedOn);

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
        // A load is told, and so is its end, once it has run for 300 ms.
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        tester.takeAnnouncements();
        arrive();
        await settleLoad(tester);
        await settleLoad(tester);
        await tester.pumpAndSettle();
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
      // Nothing marks the end of a load that never starts.
      await settleLoad(tester, isDone: () => true);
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
      ('is an AVIF', plainAvif(64, 32)),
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
        await settleLoad(
          tester,
          isDone: () => decodesOf(tester).isNotEmpty && hasLanded(tester),
        );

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

  group('a page that loads shows its preview', () {
    late ReadyPicture preview;

    Future<void> makePreview(
      WidgetTester tester, {
      int width = 8,
      int height = 6,
    }) async => preview = ReadyPicture(
      (await tester.runAsync(
        () => createTestImage(width: width, height: height),
      ))!,
    );

    Finder shown() => find.descendant(
      of: find.byType(MediaViewerFilePage),
      matching: find.byWidgetPredicate(
        (widget) => widget is Image && sourceOf(widget.image) == preview,
      ),
    );

    MediaViewerItem withPreview(MediaViewerFile file) =>
        MediaViewerItem.file(file, preview: preview);

    /// Opens the viewer on [item] alone and lets the route land.
    Future<void> openOn(
      WidgetTester tester,
      MediaViewerItem item, {
      List<MediaViewerItem> rest = const [],
      bool disableAnimations = false,
      List<MediaViewerPreviewer> previewers = const [],
      TargetPlatform platform = TargetPlatform.macOS,
      Size window = _phone,
    }) async {
      await open(
        tester,
        const [],
        window: window,
        first: item,
        rest: rest,
        disableAnimations: disableAnimations,
        previewers: previewers,
        platform: platform,
        settles: false,
      );
    }

    /// How strongly the strongest of [content] paints, from 0 to 1; 0 when
    /// none is mounted.
    double strengthOf(WidgetTester tester, Finder content) {
      var strongest = 0.0;
      for (final element in content.evaluate()) {
        var strength = 1.0;
        element.visitAncestorElements((ancestor) {
          strength *= switch (ancestor.widget) {
            Opacity(:final opacity) => opacity,
            FadeTransition(:final opacity) => opacity.value,
            _ => 1,
          };
          return true;
        });
        strongest = math.max(strongest, strength);
      }
      return strongest;
    }

    /// How strongly a spinner of either kind paints, from 0 to 1.
    double spinnerStrength(WidgetTester tester) => math.max(
      strengthOf(tester, find.byType(StratumSpinner)),
      strengthOf(tester, find.byType(StratumSpinnerIndeterminate)),
    );

    /// Runs real decodes for 24 frames of 50 ms, and on until the preview has
    /// gone, and tells in how many the
    /// preview stood together with [other]. Each frame holds the preview or
    /// [other] at full strength.
    Future<int> overlaps(WidgetTester tester, Finder other) async {
      final picture = find.descendant(
        of: shown(),
        matching: find.byWidgetPredicate(
          (widget) => widget is RawImage && widget.image != null,
        ),
      );
      var both = 0;
      for (
        var i = 0;
        i < 24 || (i < 500 && shown().evaluate().isNotEmpty);
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        final hasPreview = strengthOf(tester, picture) == 1;
        final strength = strengthOf(tester, other);
        expect(hasPreview || strength == 1, isTrue, reason: 'frame $i');
        if (hasPreview && strength > 0) both++;
      }
      return both;
    }

    for (final isReduced in [false, true]) {
      testWidgets(
        '${isReduced ? 'reduced motion: ' : ''}an image page holds it '
        'where the picture will show, with no spinner, and the picture '
        '${isReduced ? 'takes its place at once' : 'fades in over it'}',
        (tester) async {
          await makePreview(tester);
          final png = await pngOf(tester, width: 64, height: 48);
          final (file, completer, reports) = pending(name: 'a.png');
          await openOn(tester, withPreview(file), disableAnimations: isReduced);

          final spinner = find.byType(StratumSpinner);
          expect(shown(), findsOneWidget);
          expect(tester.widget<Image>(shown()).fit, BoxFit.contain);
          final place = tester.getRect(shown());
          expect(place, Offset.zero & _phone);
          expect(spinnerStrength(tester), 0);
          reports.single(0.4);
          await tester.pump();
          expect(spinnerStrength(tester), 0);
          // A screen reader still reads how far the load is.
          expect(tester.widget<StratumSpinner>(spinner).value, 0.4);
          expect(shown(), findsOneWidget);

          completer.complete(png);
          final picture = find.byWidgetPredicate(
            (widget) => widget is Image && sourceOf(widget.image) is HeldImage,
          );
          final both = await overlaps(
            tester,
            find.descendant(
              of: find.byType(MediaViewerFilePage),
              matching: drawnFrom((source) => source is HeldImage),
            ),
          );

          expect(both, isReduced ? lessThanOrEqualTo(1) : greaterThan(1));
          expect(shown(), findsNothing);
          expect(spinner, findsNothing);
          expect(tester.getRect(picture), place);
        },
      );

      testWidgets(
        '${isReduced ? 'reduced motion: ' : ''}a text and pages from a '
        'previewer ${isReduced ? 'take its place' : 'fade in over it'}',
        (tester) async {
          await makePreview(tester);
          for (final (name, content) in [
            ('a.txt', find.textContaining('hello')),
            ('a.pdf', find.byKey(const ValueKey('page 0'))),
          ]) {
            final (file, completer, _) = pending(name: name);
            await openOn(
              tester,
              withPreview(file),
              disableAnimations: isReduced,
              previewers: const [_OnePagePreviewer()],
            );
            expect(shown(), findsOneWidget, reason: name);
            expect(content, findsNothing);

            completer.complete(utf8.encode('hello'));
            final both = await overlaps(tester, content);

            expect(
              both,
              isReduced ? lessThanOrEqualTo(1) : greaterThan(1),
              reason: name,
            );
            expect(content, findsOneWidget);
            expect(shown(), findsNothing, reason: name);
            await tester.pumpWidget(const SizedBox());
          }
        },
      );
    }

    for (final (name, hasPreview, end) in [
      ('has drawn', true, (Completer<void> drawn) => drawn.complete()),
      ('has drawn', false, (Completer<void> drawn) => drawn.complete()),
      (
        'ends in an error',
        true,
        (Completer<void> drawn) => drawn.completeError(StateError('undrawn')),
      ),
    ]) {
      testWidgets('pages wait unseen and unread until the first $name, under '
          '${hasPreview ? 'the preview alone' : 'the spinner on black'}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await makePreview(tester);
        final drawn = Completer<void>();
        final file = MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf');
        await openOn(
          tester,
          hasPreview ? withPreview(file) : MediaViewerItem.file(file),
          previewers: [_OnePagePreviewer(ready: drawn.future)],
        );
        await tester.pump(const Duration(seconds: 20));

        final content = find.byKey(const ValueKey('page 0'));
        final label = find.semantics.byLabel('Page 1 of 1');
        expect(content, findsOneWidget);
        expect(strengthOf(tester, content), 0);
        expect(label, findsNothing);
        expect(spinnerStrength(tester), hasPreview ? 0 : 1);
        expect(find.semantics.byLabel(RegExp('Loading')), findsOne);
        expect(shown(), hasPreview ? findsOneWidget : findsNothing);

        final reports = <FlutterErrorDetails>[];
        final onError = FlutterError.onError;
        FlutterError.onError = reports.add;
        end(drawn);
        await tester.pump();
        await tester.pump();
        FlutterError.onError = onError;

        expect(find.byType(StratumSpinner), findsNothing);
        expect(shown(), hasPreview ? findsOneWidget : findsNothing);
        await tester.pumpAndSettle();
        expect(strengthOf(tester, content), 1);
        expect(label, findsOne);
        expect(shown(), findsNothing);
        expect([
          for (final report in reports) report.silent,
        ], name == 'has drawn' ? isEmpty : [true]);
        handle.dispose();
      });
    }

    for (final (name, end) in [
      ('ends', (Completer<void> first) => first.complete()),
      (
        'fails',
        (Completer<void> first) => first.completeError(StateError('undrawn')),
      ),
    ]) {
      testWidgets('a wait that another one replaced shows no page when it '
          '$name', (tester) async {
        final first = Completer<void>();
        final second = Completer<void>();
        final previewer = _ReloadingPreviewer(first.future);
        await openOn(
          tester,
          MediaViewerItem.file(
            MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
          ),
          previewers: [previewer],
        );
        previewer.ready.value = second.future;
        await tester.pump();

        end(first);
        await tester.pump();
        await tester.pump();
        final content = find.byKey(const ValueKey('page 0'));
        expect(tester.takeException(), isNull);
        expect(strengthOf(tester, content), 0);
        expect(find.byType(StratumSpinner), findsOneWidget);

        second.complete();
        await tester.pumpAndSettle();
        expect(strengthOf(tester, content), 1);
      });
    }

    testWidgets('keyboard and focus: Tab reaches a control in a page only once '
        'the page shows', (tester) async {
      final drawn = Completer<void>();
      final control = FocusNode();
      addTearDown(control.dispose);
      await openOn(
        tester,
        MediaViewerItem.file(
          MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
        ),
        previewers: [
          _OnePagePreviewer(
            ready: drawn.future,
            page: Focus(focusNode: control, child: const SizedBox.expand()),
          ),
        ],
      );
      Future<bool> tabReachesIt() async {
        for (var i = 0; i < 12; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          if (control.hasFocus) return true;
        }
        return false;
      }

      expect(await tabReachesIt(), isFalse);
      drawn.complete();
      await tester.pumpAndSettle();
      expect(await tabReachesIt(), isTrue);
    });

    testWidgets('an exception that ends the wait is reported with its stack', (
      tester,
    ) async {
      final drawn = Completer<void>();
      await openOn(
        tester,
        MediaViewerItem.file(
          MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
        ),
        previewers: [_OnePagePreviewer(ready: drawn.future)],
      );
      final stack = StackTrace.fromString('from the previewer');
      final reports = <FlutterErrorDetails>[];
      final onError = FlutterError.onError;
      FlutterError.onError = reports.add;
      drawn.completeError(Exception('undrawn'), stack);
      await tester.pump();
      FlutterError.onError = onError;

      expect(reports.single.stack, same(stack));
      await tester.pumpAndSettle();
    });

    testWidgets('pages left before their first has drawn end quietly', (
      tester,
    ) async {
      final drawn = Completer<void>();
      await openOn(
        tester,
        MediaViewerItem.file(
          MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
        ),
        previewers: [_OnePagePreviewer(ready: drawn.future)],
      );
      await tester.pumpWidget(const SizedBox());

      drawn.completeError(StateError('undrawn'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('screen reader: pages after a second wait end it in the name '
        'of the file', (tester) async {
      final previewer = _LatePagesPreviewer();
      await openOn(
        tester,
        MediaViewerItem.file(
          MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
          semanticLabel: 'My file',
        ),
        previewers: [previewer],
      );
      await tester.pump();
      final before = tester
          .widgetList<MediaViewerAnnouncement>(
            find.byType(MediaViewerAnnouncement),
          )
          .map((told) => told.key)
          .toList();

      previewer.step.value = 1;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      previewer.step.value = 2;
      await tester.pumpAndSettle();

      final told = tester.widget<MediaViewerAnnouncement>(
        find.byType(MediaViewerAnnouncement),
      );
      expect(told.message, 'My file');
      expect(before, isNot(contains(told.key)));
    });

    testWidgets('a previewed file holds it where the first page will be, as '
        'wide as the page and in its own shape', (tester) async {
      await makePreview(tester);
      for (final window in [_phone, const Size(1600, 900)]) {
        final drawn = Completer<void>();
        await openOn(
          tester,
          withPreview(MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf')),
          previewers: [_OnePagePreviewer(ready: drawn.future)],
          window: window,
        );
        final place = tester.getRect(shown());
        final page = tester.getRect(find.byKey(const ValueKey('page 0')));

        expect(place.topLeft, page.topLeft);
        expect(place.width, page.width);
        expect(place.height, closeTo(page.width * 6 / 8, 1));
        drawn.complete();
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a preview taller than the room below the bar shows its top '
        'over the top of the first page, in full width', (tester) async {
      // The shape of an A4 sheet.
      await makePreview(tester, width: 595, height: 842);
      for (final window in [const Size(1600, 900), const Size(844, 390)]) {
        final drawn = Completer<void>();
        await openOn(
          tester,
          withPreview(MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf')),
          previewers: [_OnePagePreviewer(ready: drawn.future)],
          window: window,
        );
        final place = tester.getRect(shown());
        final page = tester.getRect(find.byKey(const ValueKey('page 0')));
        final picture = tester.renderObject<RenderImage>(
          find.descendant(of: shown(), matching: find.byType(RawImage)),
        );
        final full = Size(
          picture.image!.width.toDouble(),
          picture.image!.height.toDouble(),
        );
        final drawnPart = (picture.alignment as Alignment).inscribe(
          applyBoxFit(picture.fit!, full, picture.size).source,
          Offset.zero & full,
        );

        expect(place.topLeft, page.topLeft);
        expect(place.width, page.width);
        expect(drawnPart.height, lessThan(full.height));
        expect(drawnPart.topLeft, Offset.zero);
        expect(drawnPart.width, full.width);
        drawn.complete();
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a previewer keeps it under its own loading look, and what it '
        'draws in place of pages takes it away', (tester) async {
      await makePreview(tester);
      final previewer = _OwnLookPreviewer();
      await openOn(
        tester,
        withPreview(MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf')),
        previewers: [previewer],
      );
      expect(spinnerStrength(tester), 0);
      expect(find.byType(StratumSpinner), findsOneWidget);
      expect(shown(), findsOneWidget);

      previewer.isLoading.value = false;
      await tester.pumpAndSettle();
      expect(find.text('own look'), findsOneWidget);
      expect(shown(), findsNothing);

      // Nothing stands under a second wait.
      previewer.isLoading.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(shown(), findsNothing);
      expect(spinnerStrength(tester), 1);

      previewer.isLoading.value = false;
      await tester.pumpAndSettle();
      expect(spinnerStrength(tester), 0);
    });

    testWidgets('a page of a previewer that still waits shows the spinner once '
        'the preview has gone', (tester) async {
      await makePreview(tester);
      await openOn(
        tester,
        withPreview(MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf')),
        previewers: const [_PageLoadingPreviewer()],
      );
      await tester.pump(const Duration(seconds: 1));

      expect(shown(), findsNothing);
      expect(spinnerStrength(tester), 1);
    });

    testFailedLoads('a load that fails drops it for the card, and Retry shows '
        'it again', (tester) async {
      await makePreview(tester);
      var calls = 0;
      final second = Completer<Uint8List>();
      final item = withPreview(
        MediaViewerFile.load(
          (_) => calls++ == 0
              ? Future.error(StateError('no network'))
              : second.future,
          name: 'a.png',
        ),
      );
      await openOn(tester, item);
      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
      expect(shown(), findsNothing);

      await tester.tap(retryButton());
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(shown(), findsOneWidget);
      expect(spinnerStrength(tester), 0);
      expect(find.byType(StratumSpinner), findsOneWidget);
      second.complete(_notText(1));
      await overlaps(tester, find.byType(MediaViewerCannotPreview));
      expect(shown(), findsNothing);
    });

    testWidgets('a file that cannot show never has its card over it', (
      tester,
    ) async {
      await makePreview(tester);
      final card = find.byType(MediaViewerCannotPreview);
      for (final (name, length, byteSize) in [
        ('a.txt', 8, null),
        ('a.png', 8, null),
        ('a.png', 8, kMediaViewerMaxPreviewBytes + 1),
        ('a.zip', 8, null),
      ]) {
        await openOn(
          tester,
          withPreview(
            MediaViewerFile.load(
              (_) async => _notText(length),
              name: name,
              byteSize: byteSize,
            ),
          ),
        );
        for (
          var i = 0;
          i < 24 || (i < 500 && shown().evaluate().isNotEmpty);
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 50));
          if (card.evaluate().isEmpty || shown().evaluate().isEmpty) continue;
          // The frame that finds the bytes do not draw hides it by a ground.
          final grounds = tester
              .widgetList<ColoredBox>(
                find.ancestor(of: card, matching: find.byType(ColoredBox)),
              )
              .map((box) => box.color.a);
          expect(grounds, contains(1), reason: name);
        }
        expect(shown(), findsNothing, reason: name);
        expect(card, findsOneWidget, reason: name);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a page swiped to in mid-load and one the strip scrubs past '
        'show it', (tester) async {
      await makePreview(tester);
      final (file, completer, _) = pending(name: 'a.png');
      final cache = MediaViewerFileCache();
      addTearDown(cache.dispose);
      await pumpPage(tester, withPreview(file), cache, isScrubbing: true);
      expect(shown(), findsOneWidget);
      expect(find.byType(FileMark), findsNothing);
      await pumpPage(tester, withPreview(file), cache);
      expect(shown(), findsOneWidget);
      await tester.pumpWidget(const SizedBox());

      await openOn(
        tester,
        MediaViewerItem.image(preview),
        rest: [withPreview(file)],
        platform: TargetPlatform.iOS,
      );
      final finger = await tester.startGesture(_phone.center(Offset.zero));
      for (var i = 0; i < 5; i++) {
        await finger.moveBy(const Offset(-40, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(shown(), findsOneWidget);
      expect(spinnerStrength(tester), 0);
      await finger.up();
      await tester.pump(const Duration(seconds: 1));
      expect(shown(), findsOneWidget);
      completer.complete(_notText(1));
      await tester.pumpAndSettle();
    });

    for (final decodes in [true, false]) {
      testWidgets('the spinner under a preview that is late '
          '${decodes ? 'goes once it decodes' : 'stays when it fails'}, and '
          'the load is told once', (tester) async {
        final handle = tester.ensureSemantics();
        await makePreview(tester);
        final late = PendingPicture();
        final (file, completer, _) = pending(name: 'a.png');
        await openOn(tester, MediaViewerItem.file(file, preview: late));
        expect(spinnerStrength(tester), 1);

        if (decodes) {
          late.arrive(preview.image);
        } else {
          late.fail();
        }
        for (var i = 0; i < 5; i++) {
          await tester.pump();
        }
        expect(spinnerStrength(tester), decodes ? 0 : 1);
        expect(find.semantics.byLabel(RegExp('Loading')), findsOne);
        expect([
          for (final told in tester.takeAnnouncements())
            if (told.message.startsWith('Loading')) told.message,
        ], hasLength(1));
        completer.complete(_notText(1));
        await tester.pumpAndSettle();
        handle.dispose();
      });
    }

    testWidgets('screen reader: it adds no node, and the loading words stay', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await makePreview(tester);
      Future<List<String>> nodes(MediaViewerItem item) async {
        await openOn(tester, item);
        final found = <String>[];
        bool visit(SemanticsNode node) {
          final data = node.getSemanticsData();
          found.add('${data.label}|${data.flagsCollection.isImage}');
          node.visitChildren(visit);
          return true;
        }

        visit(tester.getSemantics(find.byType(MediaViewerFilePage).first));
        await tester.pumpWidget(const SizedBox());
        return found;
      }

      MediaViewerFile file() => pending(name: 'a.png').$1;
      final bare = await nodes(MediaViewerItem.file(file()));
      expect(await nodes(withPreview(file())), bare);
      expect(bare.join(), contains('Loading'));
      handle.dispose();
    });

    testWidgets('contrast and labels: the spinner reads over a light and a '
        'dark cover', (tester) async {
      await makePreview(tester);
      final (file, _, reports) = pending(name: 'a.png');
      await openOn(tester, MediaViewerItem.file(file, cover: preview));
      final spinner = find.byType(StratumSpinner);

      void expectContrast() {
        final ground = tester
            .widget<ContainerLayout>(
              find
                  .ancestor(of: spinner, matching: find.byType(ContainerLayout))
                  .first,
            )
            .style!
            .backgroundColor!;
        final arc = tester
            .widget<CircularProgressIndicator>(
              find.descendant(
                of: spinner,
                matching: find.byType(CircularProgressIndicator),
              ),
            )
            .valueColor!
            .value!;
        for (final under in [
          const Color(0xFFFFFFFF),
          const Color(0xFF000000),
        ]) {
          final back = Color.alphaBlend(ground, under).computeLuminance();
          final front = Color.alphaBlend(
            arc,
            Color.alphaBlend(ground, under),
          ).computeLuminance();
          expect(
            (front + 0.05) / (back + 0.05),
            greaterThanOrEqualTo(3),
            reason: '$under',
          );
        }
      }

      expectContrast();
      reports.single(0.4);
      await tester.pump();
      expectContrast();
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
