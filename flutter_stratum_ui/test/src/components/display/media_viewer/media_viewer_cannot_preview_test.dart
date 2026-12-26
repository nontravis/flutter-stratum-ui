import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart'
    show FlutterError, FlutterErrorDetails, debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, SystemMouseCursors;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_counter.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'fake_open_with_action.dart';
import 'load_reports.dart';

const Size _phone = Size(390, 844);
const String _loadFailed = "Couldn't load the file. Try again.";

/// Shows its loading look until [show], then one page until [fail].
class _SlowPreviewer extends MediaViewerPreviewer {
  final _stage = ValueNotifier<int>(0);

  void show() => _stage.value = 1;

  void fail() => _stage.value = 2;

  @override
  bool canPreview(MediaViewerPreviewKind kind) => true;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      ValueListenableBuilder(
        valueListenable: _stage,
        builder: (context, stage, _) => switch (stage) {
          0 => request.loading(),
          1 => request.pages(
            count: 1,
            aspectRatioOf: (_) => 1,
            pageBuilder: (_, _) => const SizedBox.expand(),
          ),
          _ => request.cannotPreview(StateError('no page')),
        },
      );
}

void main() {
  /// Opens the viewer on [files], listing an Open with action.
  Future<void> open(
    WidgetTester tester,
    List<MediaViewerFile> files, {
    Size window = _phone,
    double textScale = 1,
    ThemeMode mode = ThemeMode.light,
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
    TargetPlatform platform = TargetPlatform.macOS,
    bool disableAnimations = false,
    String? openWithLabel,
    String? caption,
    List<MediaViewerPreviewer> previewers = const [],
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      tester.view.reset();
    });
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
          ),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            highContrast: highContrast,
            child: StratumToastHost(child: child!),
          ),
        ),
        home: const SizedBox(),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byType(SizedBox).first),
        items: [
          for (final file in files)
            MediaViewerItem.file(file, caption: caption),
        ],
        openWithLabel: openWithLabel,
        previewers: previewers,
        actions: [MediaViewerAction.ready(FakeOpenWithAction())],
      ),
    );
    // A spinner never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  MediaViewerFile failing() => MediaViewerFile.load(
    (_) async => throw StateError('offline'),
    name: 'a file name long enough to wrap.txt',
    byteSize: 2048,
  );

  MediaViewerFile song() =>
      MediaViewerFile.bytes(Uint8List(8), name: 'song.mp3');

  final retry = find.byWidgetPredicate(
    (widget) => widget is StratumButton && widget.label == 'Retry',
  );
  final openWith = find.descendant(
    of: find.byType(MediaViewerOpenWithButton),
    matching: find.byType(StratumButton),
  );

  Future<void> showItem(WidgetTester tester, int index) async {
    tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(index);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  group('stay clear of the bars', () {
    ScrollPosition scrollOf(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(MediaViewerFilePage),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    double counterEnd(WidgetTester tester) =>
        tester.getRect(find.byType(MediaViewerCounter)).bottom;

    /// Where the bottom band starts.
    double bandStart(WidgetTester tester) => tester
        .getRect(
          find
              .ancestor(
                of: find.byType(MediaViewerStrip),
                matching: find.byType(MediaViewerBand),
              )
              .first,
        )
        .top;

    final mark = find.descendant(
      of: find.byType(MediaViewerFilePage),
      matching: find.byType(MediaViewerFileMark),
    );

    for (final (window, scale) in const [
      (Size(568, 320), 1.0),
      (Size(568, 320), 2.0),
      (_phone, 2.0),
    ]) {
      testFailedLoads('text scale: at ${scale}x in a ${window.width} by '
          '${window.height} window the card and the mark page start below the '
          'top bars and scroll to an end above the bottom ones', (
        tester,
      ) async {
        await open(
          tester,
          [failing(), song()],
          window: window,
          textScale: scale,
        );

        for (final (index, last) in [(0, retry), (1, openWith)]) {
          await showItem(tester, index);
          expect(
            tester.getRect(mark).top,
            greaterThanOrEqualTo(counterEnd(tester)),
          );
          final scroll = scrollOf(tester);
          scroll.jumpTo(scroll.maxScrollExtent);
          await tester.pump();
          expect(
            tester.getRect(last).bottom,
            lessThanOrEqualTo(bandStart(tester)),
          );
          expect(tester.takeException(), isNull);
        }
      });
    }

    for (final scale in [1.0, 2.0]) {
      testFailedLoads('text scale: at ${scale}x a long caption in a short '
          'window leaves the card the whole window to scroll in once a tap '
          'hides the chrome', (tester) async {
        const window = Size(568, 320);
        await open(
          tester,
          [failing(), song()],
          window: window,
          textScale: scale,
          caption: List.filled(20, 'a caption of many words').join(' '),
        );

        await tester.tapAt(const Offset(20, 160));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        for (final (index, buttons) in [
          (0, [openWith, retry]),
          (1, [openWith]),
        ]) {
          await showItem(tester, index);
          expect(scrollOf(tester).viewportDimension, window.height);
          for (final button in buttons) {
            await tester.ensureVisible(button);
            await tester.pump();
            final rect = tester.getRect(button);
            expect(rect.top, greaterThanOrEqualTo(0));
            expect(rect.bottom, lessThanOrEqualTo(window.height));
          }
        }
      });
    }

    testFailedLoads('a card that fits stays centered between the bars', (
      tester,
    ) async {
      await open(tester, [failing(), song()], caption: 'A caption');

      final card = tester.getRect(mark).expandToInclude(tester.getRect(retry));
      final above = card.top - counterEnd(tester);
      expect(bandStart(tester) - card.bottom, closeTo(above, 12));
      expect(scrollOf(tester).maxScrollExtent, 0);
    });

    testFailedLoads('keyboard and focus: Tab brings each button of a card '
        'that scrolls out from under the bars', (tester) async {
      await open(
        tester,
        [failing(), song()],
        window: const Size(568, 320),
        textScale: 2,
      );

      for (final button in [openWith, retry, openWith]) {
        bool hasFocus() {
          final focus = FocusManager.instance.primaryFocus;
          return focus != null &&
              tester.getRect(button).contains(focus.rect.center);
        }

        for (var i = 0; i < 20 && !hasFocus(); i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        await tester.pump();
        expect(hasFocus(), isTrue);
        final rect = tester.getRect(button);
        expect(rect.top, greaterThanOrEqualTo(counterEnd(tester)));
        expect(rect.bottom, lessThanOrEqualTo(bandStart(tester)));
      }
    });

    testFailedLoads('a card taller than its room scrolls back to its top, then '
        'closes by a drag down from there', (tester) async {
      await open(
        tester,
        [failing(), song()],
        window: const Size(568, 320),
        textScale: 2,
        platform: TargetPlatform.iOS,
      );
      const from = Offset(284, 160);
      final scroll = scrollOf(tester);
      final viewer = find.byType(MediaViewer);
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }

      scroll.jumpTo(60);
      await tester.dragFrom(from, const Offset(0, 150));
      await settle();
      expect(viewer, findsOneWidget);
      expect(scroll.pixels, 0);

      // A pull taken back closes nothing and scrolls nothing on the way.
      final drag = await tester.startGesture(from);
      final top = tester.getTopLeft(mark).dy;
      for (var i = 0; i < 5; i++) {
        await drag.moveBy(const Offset(0, 24));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.getTopLeft(mark).dy, greaterThan(top + 60));
      for (var i = 0; i < 4; i++) {
        await drag.moveBy(const Offset(0, -24));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(scroll.pixels, 0);
      await tester.pump(const Duration(milliseconds: 200));
      await drag.up();
      await settle();
      expect(viewer, findsOneWidget);
      expect(tester.getTopLeft(mark).dy, top);

      await tester.dragFrom(from, const Offset(0, 150));
      await settle();
      expect(viewer, findsNothing);
    });

    testFailedLoads('a second finger on a card taller than its room takes the '
        'pull back, and the viewer stays once both lift', (tester) async {
      await open(
        tester,
        [failing(), song()],
        window: const Size(568, 320),
        textScale: 2,
        platform: TargetPlatform.iOS,
      );
      final top = tester.getTopLeft(mark).dy;

      final first = await tester.startGesture(const Offset(284, 160));
      for (var i = 0; i < 5; i++) {
        await first.moveBy(const Offset(0, 24));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tester.getTopLeft(mark).dy, greaterThan(top + 60));

      final second = await tester.startGesture(
        const Offset(200, 200),
        pointer: 20,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getTopLeft(mark).dy, top);

      await first.up();
      await second.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(MediaViewer), findsOneWidget);
      expect(tester.getTopLeft(mark).dy, top);
    });

    testFailedLoads("a neighbor's caption moves no card", (tester) async {
      await open(tester, [failing(), failing()]);
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));
      final before = tester.getCenter(retry);

      // Away from its item the page keeps the room it had in view.
      final drag = await tester.startGesture(const Offset(300, 420));
      await drag.moveBy(const Offset(-30, 0));
      await drag.moveBy(const Offset(-30, 0));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(retry, findsNWidgets(2));
      state.chromeExtents.value = const EdgeInsets.only(bottom: 400);
      await tester.pump();
      await tester.pump();
      expect(tester.getCenter(retry.first).dy, lessThan(before.dy));
      expect(tester.getCenter(retry.last).dy, before.dy);
      await drag.up();
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('offer no zoom where nothing zooms', () {
    StratumIconButton zoomButton(WidgetTester tester, String label) =>
        tester.widget(
          find.byWidgetPredicate(
            (widget) =>
                widget is StratumIconButton && widget.semanticLabel == label,
          ),
        );

    /// The names of the screen-reader actions the item in view offers.
    List<String?> itemActions() => [
      for (final node
          in find.semantics
              .byPredicate(
                (node) =>
                    node.getSemanticsData().customSemanticsActionIds != null,
              )
              .evaluate())
        for (final id in node.getSemanticsData().customSemanticsActionIds!)
          CustomSemanticsAction.getAction(id)?.label,
    ];

    testFailedLoads('a viewer that opens on a card has its zoom off from the '
        'start', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, [failing(), song()], window: const Size(1000, 800));

      expect(zoomButton(tester, 'Zoom in').disabled, isTrue);
      expect(itemActions(), contains('Close'));
      expect(itemActions(), isNot(contains('Zoom in')));
      handle.dispose();
    });

    testFailedLoads('the card and the mark page disable both zoom buttons and '
        'offer no zoom to a screen reader, and a text page has them again', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      MediaViewerFile text() =>
          MediaViewerFile.bytes(utf8.encode('hello'), name: 'a.txt');
      await open(tester, [
        text(),
        failing(),
        song(),
        text(),
      ], window: const Size(1000, 800));
      final viewer = tester.state<MediaViewerState>(find.byType(MediaViewer));

      for (final index in [1, 2]) {
        await showItem(tester, index);
        expect(zoomButton(tester, 'Zoom in').disabled, isTrue);
        expect(zoomButton(tester, 'Zoom out').disabled, isTrue);
        expect(itemActions(), contains('Close'));
        expect(itemActions(), isNot(contains(startsWith('Zoom'))));
        viewer.zoom.zoomIn();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(viewer.zoom.isZoomed, isFalse);
      }

      await showItem(tester, 3);
      expect(zoomButton(tester, 'Zoom in').disabled, isFalse);
      expect(itemActions(), contains('Zoom in'));
      viewer.zoom.zoomIn();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(viewer.zoom.isZoomed, isTrue);
      handle.dispose();
    });
  });

  group('announce the end of a load', () {
    late List<Completer<Uint8List>> loads;

    /// A file each load of which waits in [loads].
    MediaViewerFile waiting([String name = 'notes.txt']) {
      loads = [];
      return MediaViewerFile.load((_) {
        loads.add(Completer());
        return loads.last.future;
      }, name: name);
    }

    List<String> heard(WidgetTester tester) => [
      for (final announcement in tester.takeAnnouncements())
        announcement.message,
    ];

    void useAnnouncements(WidgetTester tester) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testFailedLoads('screen reader: a load that fails is heard once in the '
        "card's own line, and so is each end of a Retry", (tester) async {
      useAnnouncements(tester);
      await open(tester, [waiting()]);
      heard(tester);

      loads.last.completeError(StateError('offline'));
      await settle(tester);
      expect(heard(tester), [_loadFailed]);

      await tester.tap(retry);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      loads.last.completeError(StateError('offline'));
      await settle(tester);
      expect(heard(tester), ['Loading', _loadFailed]);

      await tester.tap(retry);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      loads.last.complete(utf8.encode('hello'));
      await settle(tester);
      expect(find.text('hello'), findsOneWidget);
      expect(heard(tester), ['Loading', 'File 1 of 1']);
    });

    testWidgets('screen reader: the wait for a file a previewer opens is heard '
        'once, through its load and its opening', (tester) async {
      final previewer = _SlowPreviewer();
      useAnnouncements(tester);
      await open(tester, [waiting('a.pdf')], previewers: [previewer]);
      loads.last.complete(Uint8List(8));
      await settle(tester);
      previewer.show();
      await settle(tester);

      expect(heard(tester), ['Loading', 'File 1 of 1']);
    });

    testWidgets('screen reader: pages that give way to the card are heard as '
        'the card', (tester) async {
      final reported = <FlutterErrorDetails>[];
      final onError = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = onError);
      final previewer = _SlowPreviewer();
      useAnnouncements(tester);
      await open(tester, [waiting('a.pdf')], previewers: [previewer]);
      loads.last.complete(Uint8List(8));
      await settle(tester);
      previewer.show();
      await settle(tester);
      heard(tester);

      previewer.fail();
      await settle(tester);
      FlutterError.onError = onError;

      expect(reported.single.silent, isTrue);
      expect(find.text('Cannot preview'), findsOneWidget);
      expect(heard(tester), ["Cannot preview, The file couldn't be opened."]);
    });

    testWidgets('screen reader: a page a swipe only touches says no wait, and '
        'one it lands on says it once', (tester) async {
      useAnnouncements(tester);
      await open(tester, [song(), waiting()], platform: TargetPlatform.iOS);
      heard(tester);

      Future<TestGesture> swipe(int moves) async {
        final finger = await tester.startGesture(_phone.center(Offset.zero));
        for (var i = 0; i < moves; i++) {
          await finger.moveBy(const Offset(-30, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        return finger;
      }

      final back = await swipe(3);
      expect(find.byType(MediaViewerFilePage), findsNWidgets(2));
      await tester.pump(const Duration(milliseconds: 100));
      await back.up();
      await settle(tester);
      expect(heard(tester), isEmpty);

      await (await swipe(8)).up();
      await settle(tester);
      expect(heard(tester), ['Loading']);
    });

    testWidgets('screen reader: a loaded file that cannot be shown is heard as '
        'its card', (tester) async {
      useAnnouncements(tester);
      await open(tester, [waiting()]);
      heard(tester);

      loads.last.complete(Uint8List.fromList([0xFF]));
      await settle(tester);

      expect(find.text('Cannot preview'), findsOneWidget);
      expect(heard(tester), ['Cannot preview']);
    });

    testWidgets('screen reader: a load that ends once its page has left is not '
        'heard', (tester) async {
      useAnnouncements(tester);
      await open(tester, [waiting(), song()]);
      await showItem(tester, 1);
      heard(tester);

      loads.last.complete(utf8.encode('hello'));
      await settle(tester);

      expect(heard(tester), isEmpty);
    });

    testFailedLoads('screen reader: where the platform takes no announcement, '
        'a live region says the end of the load for one frame', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, [waiting()], platform: TargetPlatform.android);
      final live = find.semantics.byPredicate(
        (node) => node.getSemanticsData().flagsCollection.isLiveRegion,
      );

      loads.last.completeError(StateError('offline'));
      final spoken = <String>[];
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        spoken.addAll(live.evaluate().map((node) => node.label));
      }

      expect(spoken, [_loadFailed]);
      handle.dispose();
    });
  });

  group('accessibility gate', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final contrast in [
        StratumHighContrastMode.off,
        StratumHighContrastMode.on,
      ]) {
        testFailedLoads('contrast in every theme: the lines and buttons of the '
            'card and the mark page pass in ${mode.name} with high contrast '
            '${contrast.name}', (tester) async {
          final handle = tester.ensureSemantics();
          await open(
            tester,
            [
              failing(),
              MediaViewerFile.bytes(Uint8List(2048), name: 'a.zip'),
              song(),
            ],
            mode: mode,
            highContrast: contrast,
          );

          for (var index = 0; index < 3; index++) {
            await showItem(tester, index);
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
          handle.dispose();
        });
      }
    }

    testFailedLoads('contrast and labels: each tap target of the card and the '
        'mark page has a label', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, [failing(), song()]);

      for (var index = 0; index < 2; index++) {
        await showItem(tester, index);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    for (final (platform, guideline) in [
      (TargetPlatform.android, androidTapTargetGuideline),
      (TargetPlatform.iOS, iOSTapTargetGuideline),
    ]) {
      testFailedLoads(
        "target size: Retry and Open with meet ${platform.name}'s "
        'size',
        (tester) async {
          final handle = tester.ensureSemantics();
          await open(tester, [failing(), song()], platform: platform);

          await expectLater(tester, meetsGuideline(guideline));
          await showItem(tester, 1);
          await expectLater(tester, meetsGuideline(guideline));
          handle.dispose();
        },
      );
    }

    testFailedLoads('mouse cursor: each button of the card shows the cursor of '
        'a tap surface, and the page around it keeps the arrow', (
      tester,
    ) async {
      final plain = await plainInkWellCursor(tester, themedHost);
      await open(tester, [failing(), song()]);

      expect(await cursorAt(tester, tester.getCenter(retry)), plain);
      expect(await cursorAt(tester, tester.getCenter(openWith)), plain);
      expect(
        await cursorAt(tester, const Offset(195, 200)),
        SystemMouseCursors.basic,
      );
      await showItem(tester, 1);
      expect(await cursorAt(tester, tester.getCenter(openWith)), plain);
    });
  });
}
