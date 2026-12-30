import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart'
    show FlutterError, FlutterErrorDetails, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, SystemMouseCursors;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_block_list.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const Size _phone = Size(390, 844);

/// Shows [count] pages of [ratioOf] in the viewer's own scroll.
class _PagesPreviewer extends MediaViewerPreviewer {
  const new(this.count, this.ratioOf, {this.log});

  final int count;
  final double Function(int index) ratioOf;
  final List<MediaViewerPreviewKind>? log;

  @override
  bool canPreview(MediaViewerPreviewKind kind) {
    log?.add(kind);
    return true;
  }

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      count == 0
      ? request.cannotPreview(StateError('secret'))
      : request.pages(
          count: count,
          aspectRatioOf: ratioOf,
          pageBuilder: (_, index) => ColoredBox(
            key: ValueKey('page $index'),
            color: const Color(0xFFFFFFFF),
          ),
        );
}

/// Shows the viewer's loading look in two places at once, until [finishFirst]
/// takes the first one away.
class _TwoLoadingPreviewer extends MediaViewerPreviewer {
  final _isFirstLoading = ValueNotifier<bool>(true);

  void finishFirst() => _isFirstLoading.value = false;

  @override
  bool canPreview(MediaViewerPreviewKind kind) => true;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      Column(
        children: [
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _isFirstLoading,
              builder: (context, isLoading, _) =>
                  isLoading ? request.loading() : const SizedBox.expand(),
            ),
          ),
          Expanded(child: request.loading()),
        ],
      );
}

/// Throws from [canPreview], or else from [build].
class _BrokenPreviewer extends MediaViewerPreviewer {
  const new({required this.throwsOnAsk});

  final bool throwsOnAsk;

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      throwsOnAsk ? throw StateError('secret') : true;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      throw StateError('secret');
}

void main() {
  Future<void> open(
    WidgetTester tester,
    MediaViewerPreviewer previewer, {
    MediaViewerPreviewer? second,
    MediaViewerFile? file,
    TargetPlatform platform = TargetPlatform.android,
    String? fileFailedLabel,
    Size window = _phone,
    bool hasNeighbor = false,
    List<MediaViewerAction> actions = const [],
    bool settles = true,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: const SizedBox(),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byType(SizedBox)),
        items: [
          MediaViewerItem.file(
            file ?? MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
          ),
          if (hasNeighbor)
            MediaViewerItem.file(
              MediaViewerFile.bytes(Uint8List(8), name: 'b.mp3'),
            ),
        ],
        previewers: [previewer, ?second],
        actions: actions,
        fileFailedLabel: fileFailedLabel,
      ),
    );
    if (settles) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }
    debugDefaultTargetPlatformOverride = null;
  }

  Finder page(int index) => find.byKey(ValueKey('page $index'));
  final anyPage = find.byWidgetPredicate(
    (widget) => widget.key.toString().contains("'page "),
  );

  /// Where a page's top rests, just below the top bar.
  double restingTop(WidgetTester tester) =>
      tester.getRect(find.byType(MediaViewerTopBar)).bottom;

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets("the pages sit on the viewer's own black", (tester) async {
    await open(tester, _PagesPreviewer(2, (_) => 1));

    final grounds = tester
        .widgetList<ContainerLayout>(
          find.ancestor(of: page(0), matching: find.byType(ContainerLayout)),
        )
        .map((layout) => layout.style?.backgroundColor)
        .nonNulls;
    expect(grounds, [const Color(0xFF000000)]);
  });

  testWidgets('PageDown and PageUp step pages of unlike heights, each to its '
      'own top', (tester) async {
    await open(tester, _PagesPreviewer(9, (index) => index.isEven ? 0.25 : 3));
    final top = tester.getTopLeft(page(0)).dy;
    expect(top, greaterThan(restingTop(tester)));

    for (final index in [1, 2, 3]) {
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(tester.getTopLeft(page(index)).dy, closeTo(top, 1));
    }
    for (final index in [2, 1, 0]) {
      await press(tester, LogicalKeyboardKey.pageUp);
      expect(tester.getTopLeft(page(index)).dy, closeTo(top, 1));
    }
    await press(tester, LogicalKeyboardKey.pageUp);
    expect(tester.getTopLeft(page(0)).dy, closeTo(top, 1));
  });

  testWidgets(
    'keyboard and focus: under an open More menu PageDown and PageUp step no '
    'page',
    (tester) async {
      await open(
        tester,
        _PagesPreviewer(9, (_) => 1),
        platform: TargetPlatform.macOS,
        window: const Size(800, 844),
        actions: [
          for (final label in ['A', 'B', 'C'])
            MediaViewerAction(
              icon: PhosphorIconsRegular.heart,
              label: label,
              onPressed: (_) {},
            ),
        ],
      );
      // The menu of a phone is a sheet, which holds the keys by itself.
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      final top = tester.getTopLeft(page(0)).dy;
      Future<void> openMenu() async {
        await tester.tap(
          find.byWidgetPredicate(
            (widget) =>
                widget is IconButtonFrame && widget.semanticLabel == 'More',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(MenuList), findsOneWidget);
      }

      await openMenu();
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(tester.getTopLeft(page(0)).dy, top);

      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(tester.getTopLeft(page(1)).dy, closeTo(top, 1));

      await openMenu();
      await press(tester, LogicalKeyboardKey.pageUp);
      expect(tester.getTopLeft(page(1)).dy, closeTo(top, 1));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('PageDown on a zoomed page shows the next page from its top', (
    tester,
  ) async {
    await open(tester, _PagesPreviewer(9, (_) => 0.7));
    final zoom = tester.state<MediaViewerState>(find.byType(MediaViewer)).zoom;
    final top = tester.getTopLeft(page(0)).dy;
    zoom.zoomIn();
    await tester.pumpAndSettle();

    await press(tester, LogicalKeyboardKey.pageDown);

    expect(zoom.scale, closeTo(1.5, 0.01));
    expect(tester.getTopLeft(page(1)).dy, closeTo(top * 1.5, 2));
  });

  for (final (name, ratio) in [
    ('flat as a line', 1e9),
    ('endlessly tall', 1e-12),
    ('of no real size', double.nan),
  ]) {
    testWidgets('100,000 pages $name build only the ones near the screen', (
      tester,
    ) async {
      await open(tester, _PagesPreviewer(100000, (_) => ratio));

      expect(anyPage.evaluate().length, inInclusiveRange(1, 60));
      expect(tester.takeException(), isNull);
    });
  }

  for (final (width, isOverPage) in [
    (390.0, true),
    (800.0, true),
    (1200.0, false),
  ]) {
    testWidgets('contrast and labels: the next button '
        '${isOverPage ? 'over a white page' : 'beside the pages'} keeps its '
        'dark ground in a $width px window', (tester) async {
      await open(
        tester,
        _PagesPreviewer(9, (_) => 0.7),
        window: Size(width, 900),
        hasNeighbor: true,
      );
      final next = find.byWidgetPredicate(
        (widget) =>
            widget is StratumIconButton && widget.semanticLabel == 'Next',
      );

      expect(
        tester.getRect(next).overlaps(tester.getRect(page(0))),
        isOverPage,
      );
      expect(
        tester.widget<StratumIconButton>(next).customStyle?.background,
        isNotNull,
      );
    });
  }

  testWidgets('a mouse drag scrolls the pages', (tester) async {
    await open(tester, _PagesPreviewer(9, (_) => 0.7));
    final before = tester.getTopLeft(page(0)).dy;

    await tester.dragFrom(
      const Offset(150, 600),
      const Offset(0, -200),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(page(0)).dy, closeTo(before - 200, 25));
  });

  testWidgets('mouse cursor: a page and the black around it keep the arrow', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await open(
      tester,
      _PagesPreviewer(9, (_) => 0.7),
      platform: TargetPlatform.macOS,
    );

    final sheet = tester.getRect(page(0));
    for (final at in [sheet.center, sheet.topCenter - const Offset(0, 4)]) {
      expect(
        await cursorAt(tester, at),
        SystemMouseCursors.basic,
        reason: '$at',
      );
    }
  });

  testWidgets('pages longer than the screen show the scrollbar', (
    tester,
  ) async {
    await open(tester, _PagesPreviewer(9, (_) => 0.7));

    expect(find.byType(StratumScrollbar), findsWidgets);
  });

  testWidgets('a previewer that cannot show the file leads to the card with '
      'the failure line, and its error is reported once and never shown', (
    tester,
  ) async {
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);
    await open(tester, _PagesPreviewer(0, (_) => 1));
    // A rebuild asks for the card again.
    tester.view.physicalSize = _phone.flipped;
    await tester.pumpAndSettle();
    FlutterError.onError = onError;

    expect(reported.single.exception, isStateError);
    expect(reported.single.library, 'flutter_stratum_ui');
    expect(reported.single.silent, isTrue);
    expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    expect(find.text("The file couldn't be opened."), findsOneWidget);
    expect(find.textContaining('secret'), findsNothing);
  });

  testWidgets('screen reader: a previewer that shows the loading look twice '
      'draws two spinners, and one of them says so, also once the first has '
      'left', (tester) async {
    final previewer = _TwoLoadingPreviewer();
    await open(tester, previewer, settles: false);

    expect(tester.takeException(), isNull);
    expect(find.byType(StratumSpinnerIndeterminate), findsNWidgets(2));
    expect(find.byType(StratumSpinner), findsOneWidget);

    previewer.finishFirst();
    await tester.pump();
    await tester.pump();
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    expect(find.byType(StratumSpinner), findsOneWidget);
  });

  testWidgets('a turned screen keeps the page at the top in place', (
    tester,
  ) async {
    await open(tester, _PagesPreviewer(60, (_) => 0.7));
    final top = tester.getTopLeft(page(0)).dy;
    for (var i = 0; i < 40; i++) {
      await press(tester, LogicalKeyboardKey.pageDown);
    }
    expect(tester.getTopLeft(page(40)).dy, closeTo(top, 1));

    for (final window in [_phone.flipped, _phone]) {
      tester.view.physicalSize = window;
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(page(40)).dy,
        closeTo(top, 30),
        reason: '$window',
      );
    }
  });

  testWidgets('the file-failed param wins on screen and in semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = onError);
    await open(
      tester,
      _PagesPreviewer(0, (_) => 1),
      fileFailedLabel: 'That did not open',
    );
    FlutterError.onError = onError;

    expect(reported.single.exception, isStateError);

    expect(find.text('That did not open'), findsOneWidget);
    expect(find.bySemanticsLabel('That did not open'), findsOneWidget);
    expect(find.text("The file couldn't be opened."), findsNothing);
    handle.dispose();
  });

  for (final (name, throwsOnAsk) in [
    ('asked for a kind', true),
    ('building', false),
  ]) {
    testWidgets('a previewer that throws while $name leads to the card, and '
        'its error is reported once and never shown', (tester) async {
      final reported = <FlutterErrorDetails>[];
      final onError = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = onError);

      await open(tester, _BrokenPreviewer(throwsOnAsk: throwsOnAsk));
      FlutterError.onError = onError;

      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
      expect(find.byType(ErrorWidget), findsNothing);
      expect(find.textContaining('secret'), findsNothing);
      expect(reported.single.exception, isStateError);
      expect(reported.single.silent, isFalse);
    });
  }

  testWidgets('the first of two previewers for one kind shows the file', (
    tester,
  ) async {
    await open(
      tester,
      _PagesPreviewer(1, (_) => 1),
      second: _PagesPreviewer(9, (_) => 1),
    );

    expect(find.bySemanticsLabel('Page 1 of 1'), findsOneWidget);
  });

  testWidgets('a mouse drag of the scrollbar thumb scrolls the pages with the '
      'thumb', (tester) async {
    await open(
      tester,
      _PagesPreviewer(9, (_) => 0.7),
      platform: TargetPlatform.macOS,
    );
    final before = tester.getTopLeft(page(0)).dy;
    final track = tester.getRect(find.byType(StratumScrollbar).first);

    final mouse = await tester.startGesture(
      Offset(track.right - 5, restingTop(tester) + 40),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await mouse.moveBy(const Offset(0, 20));
      await tester.pump();
    }
    await mouse.up();
    await tester.pumpAndSettle();

    // Pages dragged by themselves would follow the mouse down.
    expect(
      page(0).evaluate().isEmpty ||
          tester.getTopLeft(page(0)).dy < before - 200,
      isTrue,
    );
  });

  testWidgets('a mouse click that slips on the scrollbar track scrolls the '
      'pages as far as one that does not', (tester) async {
    await open(
      tester,
      _PagesPreviewer(9, (_) => 0.7),
      platform: TargetPlatform.macOS,
    );
    final track = tester.getRect(find.byType(StratumScrollbar).first);
    final at = track.bottomRight - const Offset(5, 40);
    final list = find.descendant(
      of: find.byType(MediaViewerBlockList),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(list.first).position;

    final scrolled = <double>[];
    for (final slip in [0.0, 3.0, 15.0]) {
      position.jumpTo(0);
      await tester.pumpAndSettle();
      final mouse = await tester.startGesture(
        at,
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(Offset(0, slip / 2));
      await mouse.moveBy(Offset(0, slip / 2));
      await mouse.up();
      await mouse.removePointer();
      await tester.pumpAndSettle();
      scrolled.add(position.pixels);
    }

    expect(scrolled.first, greaterThan(0));
    expect(scrolled, everyElement(scrolled.first));
  });

  testWidgets('a kind the viewer shows itself never goes to a previewer', (
    tester,
  ) async {
    final asked = <MediaViewerPreviewKind>[];
    await open(
      tester,
      _PagesPreviewer(1, (_) => 1, log: asked),
      file: MediaViewerFile.bytes(
        Uint8List.fromList('hello'.codeUnits),
        name: 'a.txt',
      ),
    );

    expect(asked, isEmpty);
    expect(find.text('hello'), findsOneWidget);
  });
}
