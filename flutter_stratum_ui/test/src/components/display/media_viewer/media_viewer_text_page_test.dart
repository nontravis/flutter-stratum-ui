import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:math' as math;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind, kSecondaryButton;
import 'package:flutter/rendering.dart' show RenderParagraph, RendererBinding;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, MethodCall, SystemChannels;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_counter.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_file.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart' show cursorAt;
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/windows_arrow_finder.dart';
import '../media/fake_picture.dart';
import 'cost_ratio.dart';
import 'fake_open_with_action.dart';

const Size _phone = Size(390, 844);
final GlobalKey _openerKey = GlobalKey();

/// A text of [count] numbered lines.
String _lines(int count) =>
    List.generate(count, (i) => 'Line number $i of the log').join('\n');

/// [length] characters of short lines; one huge unbroken word lays out far
/// slower than a log does.
String _sized(int length) {
  final line = '${'x' * 79}\n';
  return (line * (length ~/ line.length + 1)).substring(0, length);
}

void main() {
  late ReadyPicture picture;

  Future<void> open(
    WidgetTester tester,
    List<int> bytes, {
    Size window = _phone,
    TargetPlatform platform = TargetPlatform.android,
    double textScale = 1,
    String? emptyFileLabel,
    String? tooLongLabel,
    bool isFirst = false,
    bool isAccessible = false,
    bool settles = true,
    String? caption,
    TextDirection? appDirection,
    bool disableAnimations = false,
    ThemeMode mode = ThemeMode.light,
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
    FakeOpenWithAction? openWith,
    StratumScrollbarLook? scrollbarLook,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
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
            accessibleNavigation: isAccessible,
            disableAnimations: disableAnimations,
          ),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            highContrast: highContrast,
            componentPartDefaults: (_) => {
              StratumScrollbar: StratumScrollbarStyle(look: scrollbarLook),
            },
            child: Directionality(
              textDirection: appDirection ?? Directionality.of(context),
              child: openWith == null
                  ? child!
                  : StratumToastHost(child: child!),
            ),
          ),
        ),
        home: SizedBox(key: _openerKey),
      ),
    );
    final file = MediaViewerItem.file(
      MediaViewerFile.bytes(Uint8List.fromList(bytes), name: 'notes.txt'),
      caption: caption,
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: [
          if (!isFirst) MediaViewerItem.image(picture),
          file,
          MediaViewerItem.image(picture),
        ],
        initialIndex: isFirst ? 0 : 1,
        emptyFileLabel: emptyFileLabel,
        tooLongLabel: tooLongLabel,
        actions: [if (openWith != null) MediaViewerAction.ready(openWith)],
      ),
    );
    if (settles) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump();
    }
  }

  /// [text] as UTF-8, opened as the viewer's item in view.
  Future<void> openText(
    WidgetTester tester,
    String text, {
    TargetPlatform platform = TargetPlatform.android,
  }) => open(tester, utf8.encode(text), platform: platform);

  final page = find.byType(MediaViewerTextPage);

  MediaViewerState viewer(WidgetTester tester) =>
      tester.state<MediaViewerState>(find.byType(MediaViewer));

  ScrollPosition scroll(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(of: page, matching: find.byType(Scrollable)),
      )
      .position;

  bool isChromeShown(WidgetTester tester) =>
      tester
          .widget<AnimatedOpacity>(
            find
                .descendant(
                  of: find.byType(MediaViewerChromeFade),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity ==
      1;

  RenderParagraph paragraph(WidgetTester tester, Pattern text) =>
      tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.textContaining(text),
          matching: find.byType(RichText),
        ),
      );

  /// The texts the page has built, in order.
  List<String> built(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: page, matching: find.byType(Text)),
    ))
      text.data!,
  ];

  /// Scrolls to the end, whose place a lazy list only estimates.
  Future<void> scrollToEnd(WidgetTester tester) async {
    final position = scroll(tester);
    while (position.pixels < position.maxScrollExtent) {
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  /// The text selected in the block that shows [text].
  String selected(WidgetTester tester, Pattern text) {
    final block = paragraph(tester, text);
    final all = block.text.toPlainText();
    return block.selections.map((s) => s.textInside(all)).join();
  }

  /// The place on screen of the character at [offset] of the block that shows
  /// [text].
  Offset placeOf(WidgetTester tester, Pattern text, int offset) {
    final block = paragraph(tester, text);
    final box = block
        .getBoxesForSelection(
          TextSelection(baseOffset: offset, extentOffset: offset + 1),
        )
        .first
        .toRect();
    return block.localToGlobal(box.center);
  }

  Future<void> click(WidgetTester tester, Offset at) async {
    await tester.tapAt(at, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// Runs out the double-tap window, then every animation.
  Future<void> settleClicks(WidgetTester tester) =>
      tester.pumpAndSettle(const Duration(milliseconds: 400));

  /// Clicks at [at] with a mouse that slips by [slip] before it lifts.
  Future<void> slipClick(WidgetTester tester, Offset at, Offset slip) async {
    final mouse = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
    await mouse.moveBy(slip);
    await tester.pump();
    await mouse.up();
    await settleClicks(tester);
  }

  /// Copies by the platform's shortcut and returns the clipboard's text.
  Future<String?> copy(WidgetTester tester) async {
    String? text;
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call case MethodCall(
          method: 'Clipboard.setData',
          arguments: {'text': final String copied},
        )) {
          text = copied;
        }
        return null;
      });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pump();
    return text;
  }

  Future<void> selectAll(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pump();
  }

  /// A platform override must be unset before a test body ends.
  void done() => debugDefaultTargetPlatformOverride = null;

  testWidgets('a text file shows plain selectable text on the default dark '
      'ground', (tester) async {
    await openText(tester, 'alpha beta');

    expect(find.text('alpha beta'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('alpha beta'),
        matching: find.byType(SelectionArea),
      ),
      findsOneWidget,
    );
    final ground = defaultThemeSet.dark!.color.background.defaults.normal;
    expect(
      find.descendant(
        of: page,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ContainerLayout &&
              widget.style?.backgroundColor == ground,
        ),
      ),
      findsOneWidget,
    );
    done();
  });

  testWidgets('an empty file reads the empty-file text', (tester) async {
    await openText(tester, '');

    expect(find.text('Empty file'), findsOneWidget);
    expect(find.byType(MediaViewerCannotPreview), findsNothing);
    done();
  });

  testWidgets('a file over the cap shows its start and the too-long line', (
    tester,
  ) async {
    await openText(
      tester,
      'start ${_sized(kMediaViewerTextMaxBytes - 6)}past the cap',
    );

    expect(find.textContaining('start x'), findsOneWidget);
    await scrollToEnd(tester);
    expect(find.textContaining('past the cap'), findsNothing);
    expect(
      find.text(
        'Showing the start only. This file is too long to show in full.',
      ),
      findsOneWidget,
    );
    done();
  });

  testWidgets('an over-cap text page shows Open with', (tester) async {
    final action = FakeOpenWithAction();
    await open(
      tester,
      utf8.encode(_sized(kMediaViewerTextMaxBytes + 1)),
      openWith: action,
    );
    await scrollToEnd(tester);
    final button = find.byType(MediaViewerOpenWithButton);
    expect(
      tester.getTopLeft(button).dy,
      greaterThan(
        tester.getBottomLeft(find.textContaining('Showing the start only')).dy,
      ),
    );

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      action.runs.clear();
      await tester.tap(button, kind: kind);
      await settleClicks(tester);
      expect(action.runs, hasLength(1), reason: kind.name);
      expect(isChromeShown(tester), isTrue, reason: kind.name);
    }
    for (final slip in const [
      Offset(3, 0),
      Offset(0, 3),
      Offset(15, 0),
      Offset(0, 15),
    ]) {
      action.runs.clear();
      await slipClick(tester, tester.getCenter(button), slip);
      expect(action.runs, hasLength(1), reason: '$slip');
      expect(isChromeShown(tester), isTrue, reason: '$slip');
    }
    done();
  });

  testWidgets('a right click on the text after a click on Open with opens the '
      'selection menu', (tester) async {
    await open(
      tester,
      utf8.encode(_sized(kMediaViewerTextMaxBytes + 1)),
      platform: TargetPlatform.macOS,
      openWith: FakeOpenWithAction(),
    );
    await scrollToEnd(tester);
    final button = find.byType(MediaViewerOpenWithButton);
    await tester.tap(button, kind: PointerDeviceKind.mouse);
    await settleClicks(tester);

    await tester.tapAt(
      tester.getTopLeft(button) - const Offset(0, 200),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();

    expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
    done();
  });

  testWidgets('Escape while a mouse holds Open with, after a slip, closes the '
      'viewer and opens nothing', (tester) async {
    final action = FakeOpenWithAction();
    await open(
      tester,
      utf8.encode(_sized(kMediaViewerTextMaxBytes + 1)),
      platform: TargetPlatform.macOS,
      openWith: action,
    );
    await scrollToEnd(tester);

    final mouse = await tester.startGesture(
      tester.getCenter(find.byType(MediaViewerOpenWithButton)),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(3, 0));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await mouse.up();
    await tester.pumpAndSettle();

    expect(find.byType(MediaViewer), findsNothing);
    expect(action.runs, isEmpty);
    done();
  });

  testWidgets('a mouse drag that starts on Open with pages at 1x, pans a '
      'zoomed text, and selects and opens nothing', (tester) async {
    final action = FakeOpenWithAction();
    await open(
      tester,
      utf8.encode(_sized(kMediaViewerTextMaxBytes + 1)),
      platform: TargetPlatform.macOS,
      openWith: action,
    );
    await scrollToEnd(tester);
    final button = find.byType(MediaViewerOpenWithButton);
    Future<void> drag(Offset move) async {
      final mouse = await tester.startGesture(
        tester.getCenter(button),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 10; i++) {
        await mouse.moveBy(move / 10);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await mouse.up();
      await tester.pumpAndSettle();
    }

    final zoom = viewer(tester).zoom..zoomBy(2, tester.getCenter(button));
    await tester.pumpAndSettle();
    final before = zoom.transformation.value.getTranslation();
    await drag(const Offset(60, -80));
    final after = zoom.transformation.value.getTranslation();
    expect(after.x - before.x, greaterThan(30));
    expect(after.y - before.y, lessThan(-40));
    expect(viewer(tester).index, 1);

    zoom.reset(animate: false);
    await tester.pumpAndSettle();
    await drag(const Offset(250, 0));
    expect(viewer(tester).index, 0);
    expect(action.runs, isEmpty);
    done();
  });

  testWidgets('keyboard and focus: Tab reaches Open with after an over-cap '
      'text', (tester) async {
    final action = FakeOpenWithAction();
    await open(
      tester,
      utf8.encode(_sized(kMediaViewerTextMaxBytes + 1)),
      platform: TargetPlatform.macOS,
      openWith: action,
    );
    await scrollToEnd(tester);
    final button = find.byType(MediaViewerOpenWithButton);
    bool holdsFocus() => find
        .descendant(
          of: button,
          matching: find.byElementPredicate(
            (element) =>
                identical(element, FocusManager.instance.primaryFocus?.context),
          ),
        )
        .evaluate()
        .isNotEmpty;

    for (var i = 0; i < 8 && !holdsFocus(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(holdsFocus(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(action.runs, hasLength(1));
    done();
  });

  testWidgets('text scale: Open with after an over-cap text wraps at twice the '
      'text size with no overflow', (tester) async {
    await open(
      tester,
      utf8.encode(_sized(kMediaViewerTextMaxBytes + 1)),
      window: const Size(320, 640),
      textScale: 2,
      openWith: FakeOpenWithAction(
        label: 'Open this file with another app on the device',
      ),
    );
    await scrollToEnd(tester);

    final button = find.byType(MediaViewerOpenWithButton);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(button).height, greaterThan(100));
    expect(tester.getRect(button).left, greaterThanOrEqualTo(0));
    expect(tester.getRect(button).right, lessThanOrEqualTo(320));
    done();
  });

  testWidgets('a whole text shows no Open with on its page', (tester) async {
    await open(tester, utf8.encode('short'), openWith: FakeOpenWithAction());

    expect(find.text('short'), findsOneWidget);
    expect(find.byType(MediaViewerOpenWithButton), findsNothing);
    done();
  });

  testWidgets('a file at the cap shows whole, with no too-long line', (
    tester,
  ) async {
    await openText(tester, '${_sized(kMediaViewerTextMaxBytes - 4)} end');

    await scrollToEnd(tester);
    expect(find.textContaining(' end'), findsOneWidget);
    expect(find.textContaining('too long'), findsNothing);
    done();
  });

  testWidgets('an over-cap file with a multi-byte character across the cap '
      'shows its start, not the card', (tester) async {
    final head = '${_sized(kMediaViewerTextMaxBytes - 5)} end';
    await openText(tester, '$head\u{1F600} tail');

    expect(find.byType(MediaViewerCannotPreview), findsNothing);
    await scrollToEnd(tester);
    expect(built(tester).reversed.elementAt(1), endsWith(' end'));
    done();
  });

  testWidgets('invalid UTF-8 shows the card', (tester) async {
    await open(tester, [0x61, 0xFF, 0x62]);

    expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    expect(page, findsNothing);
    done();
  });

  testWidgets('a file cut short inside its last character shows the card', (
    tester,
  ) async {
    await open(tester, [0x61, 0xE0, 0xB8]);

    expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    done();
  });

  testWidgets('invalid UTF-8 past the cap shows the card', (tester) async {
    await open(tester, [
      ...utf8.encode(_sized(kMediaViewerTextMaxBytes + 100000)),
      0xFF,
    ]);

    expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    done();
  });

  testWidgets('a vertical drag scrolls, and past the top a downward drag '
      'closes', (tester) async {
    await openText(tester, _lines(200));

    await tester.drag(page, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, greaterThan(0));
    expect(find.byType(MediaViewer), findsOneWidget);
    expect(isChromeShown(tester), isTrue);

    // A drag that starts away from the top scrolls back and never closes.
    await tester.drag(page, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, 0);
    expect(find.byType(MediaViewer), findsOneWidget);

    await tester.drag(page, const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewer), findsNothing);
    done();
  });

  testWidgets('a drag up at the end of the text does not close', (
    tester,
  ) async {
    await openText(tester, _lines(200));
    await scrollToEnd(tester);

    await tester.drag(page, const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.byType(MediaViewer), findsOneWidget);
    done();
  });

  testWidgets('a pull taken back before release keeps the viewer open at the '
      'top', (tester) async {
    await openText(tester, _lines(200));

    final drag = await tester.startGesture(tester.getCenter(page));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, -30));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await drag.up();
    await tester.pumpAndSettle();

    expect(find.byType(MediaViewer), findsOneWidget);
    expect(scroll(tester).pixels, lessThan(40));
    done();
  });

  testWidgets('a downward drag on a short text closes', (tester) async {
    await openText(tester, 'short');

    await tester.drag(find.text('short'), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.byType(MediaViewer), findsNothing);
    done();
  });

  testWidgets('a horizontal drag on the text pages the viewer', (tester) async {
    await openText(tester, _lines(200));

    await tester.drag(page, const Offset(-300, 0));
    await tester.pumpAndSettle();

    expect(viewer(tester).index, 2);
    done();
  });

  for (final (name, step, leads) in const [
    ('a slow pinch', 2.0, 0),
    ('a fast pinch', 20.0, 0),
    ('a fast pinch the first finger starts', 20.0, 1),
    ('a fast pinch the second finger starts', 20.0, 2),
  ]) {
    testWidgets('$name zooms the text page and never scrolls it', (
      tester,
    ) async {
      await openText(tester, _lines(200));
      final center = tester.getCenter(page);

      final first = await tester.startGesture(center - const Offset(0, 20));
      if (leads == 1) await first.moveBy(Offset(0, -step));
      final second = await tester.startGesture(center + const Offset(0, 20));
      if (leads == 2) await second.moveBy(Offset(0, step));
      for (var moved = 0.0; moved < 120; moved += step) {
        await first.moveBy(Offset(0, -step));
        await second.moveBy(Offset(0, step));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await first.up();
      await second.up();
      await tester.pumpAndSettle();

      expect(viewer(tester).zoom.scale, greaterThan(1.5));
      expect(scroll(tester).pixels, 0);
      expect(isChromeShown(tester), isTrue);
      done();
    });
  }

  testWidgets('a second finger landing mid-scroll zooms, and the one left '
      'scrolls again', (tester) async {
    await openText(tester, _lines(200));
    final center = tester.getCenter(page);

    final first = await tester.startGesture(center);
    for (var i = 0; i < 6; i++) {
      await first.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    final scrolled = scroll(tester).pixels;
    expect(scrolled, greaterThan(0));

    final second = await tester.startGesture(center);
    for (var i = 0; i < 8; i++) {
      await second.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(viewer(tester).zoom.scale, greaterThan(1.5));
    expect(scroll(tester).pixels, scrolled);

    await second.up();
    final zoomed = viewer(tester).zoom.scale;
    for (var i = 0; i < 6; i++) {
      await first.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(scroll(tester).pixels, greaterThan(scrolled));
    expect(viewer(tester).zoom.scale, zoomed);
    await first.up();
    await tester.pumpAndSettle();
    done();
  });

  testWidgets('a second finger zooms after the first has rested long enough '
      'to select, and the selection goes', (tester) async {
    await openText(tester, _lines(200));
    final center = tester.getCenter(page);

    final first = await tester.startGesture(center - const Offset(0, 20));
    await tester.pump(const Duration(milliseconds: 700));
    expect(selected(tester, 'number 0 '), isNotEmpty);
    final second = await tester.startGesture(center + const Offset(0, 20));
    for (var i = 0; i < 8; i++) {
      await first.moveBy(const Offset(0, -10));
      await second.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(selected(tester, 'number 0 '), isEmpty);
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    expect(viewer(tester).zoom.scale, greaterThan(1.5));
    expect(scroll(tester).pixels, 0);
    expect(selected(tester, 'number 0 '), isEmpty);
    expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);

    await tester.longPressAt(center);
    await tester.pumpAndSettle();
    expect(selected(tester, 'number 0 '), isNotEmpty);
    done();
  });

  testWidgets('a pinch keeps the text between the fingers between them', (
    tester,
  ) async {
    await openText(tester, _lines(200));
    final at = tester.getCenter(page) + const Offset(0, 100);

    final first = await tester.startGesture(at - const Offset(0, 40));
    final second = await tester.startGesture(at + const Offset(0, 40));
    final before = page.evaluate().single.renderObject! as RenderBox;
    final held = before.globalToLocal(at);
    for (var i = 0; i < 8; i++) {
      await first.moveBy(const Offset(0, -10));
      await second.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(before.localToGlobal(held), offsetMoreOrLessEquals(at, epsilon: 1));
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
    done();
  });

  testWidgets('a tap that stops a fling leaves the chrome', (tester) async {
    await openText(tester, _lines(1000));
    await tester.fling(page, const Offset(0, -300), 3000);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapAt(tester.getCenter(page));
    await tester.pump();
    final stopped = scroll(tester).pixels;
    await settleClicks(tester);

    expect(scroll(tester).pixels, stopped);
    expect(isChromeShown(tester), isTrue);
    done();
  });

  testWidgets('the zoom in button zooms the text page', (tester) async {
    await open(
      tester,
      utf8.encode(_lines(200)),
      window: const Size(1000, 800),
      platform: TargetPlatform.macOS,
    );

    await tester.tap(find.bySemanticsLabel('Zoom in').first);
    await tester.pumpAndSettle();

    expect(viewer(tester).zoom.scale, moreOrLessEquals(1.5));
    done();
  });

  testWidgets('a sideways drag on a zoomed text pans it before it pages', (
    tester,
  ) async {
    await openText(tester, _sized(8000));
    viewer(tester).zoom.zoomIn();
    await tester.pumpAndSettle();
    final before = viewer(tester).zoom.transformation.value.getTranslation().x;

    await tester.timedDrag(
      page,
      const Offset(-60, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();

    expect(
      viewer(tester).zoom.transformation.value.getTranslation().x,
      moreOrLessEquals(before - 60, epsilon: 1),
    );
    expect(viewer(tester).index, 1);
    done();
  });

  testWidgets('a short text does not close on an upward drag', (tester) async {
    await openText(tester, 'short');

    await tester.drag(find.text('short'), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.byType(MediaViewer), findsOneWidget);
    done();
  });

  testWidgets('a zoomed text page scrolls by a drag, then pans past its end', (
    tester,
  ) async {
    await openText(tester, _lines(200));
    viewer(tester).zoom.zoomIn();
    await tester.pumpAndSettle();
    Offset translation() {
      final value = viewer(tester).zoom.transformation.value.getTranslation();
      return Offset(value.x, value.y);
    }

    final before = translation();
    await tester.drag(page, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, greaterThan(0));
    expect(translation(), before);

    scroll(tester).jumpTo(0);
    await tester.pumpAndSettle();
    await tester.drag(page, const Offset(0, 500));
    await tester.pumpAndSettle();
    expect(translation().dy, 0);
    expect(find.byType(MediaViewer), findsOneWidget);
    done();
  });

  testWidgets('a tap toggles the chrome', (tester) async {
    await openText(tester, _lines(200));

    await tester.tapAt(tester.getCenter(page));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(isChromeShown(tester), isFalse);

    await tester.tapAt(tester.getCenter(page));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(isChromeShown(tester), isTrue);
    done();
  });

  testWidgets('a long press selects text and keeps the chrome', (tester) async {
    await openText(tester, _lines(200));

    await tester.longPressAt(tester.getCenter(page));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(
      paragraph(
        tester,
        'Line number 0',
      ).selections.where((s) => !s.isCollapsed),
      isNotEmpty,
    );
    expect(isChromeShown(tester), isTrue);
    done();
  });

  testWidgets('a mouse press and drag selects text, and neither pages nor '
      'closes', (tester) async {
    await openText(tester, _lines(200), platform: TargetPlatform.macOS);
    final start = tester.getCenter(page);

    final mouse = await tester.startGesture(
      start,
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 300; i += 1) {
      await mouse.moveBy(const Offset(0.5, 1));
    }
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();

    expect(
      paragraph(
        tester,
        'Line number 0',
      ).selections.where((s) => !s.isCollapsed),
      isNotEmpty,
    );
    expect(find.byType(MediaViewer), findsOneWidget);
    expect(viewer(tester).index, 1);
    done();
  });

  for (final (side, x, first, last) in [
    ('left', 40.0, 'Line number 3 ', 'Line number 5 of the log'),
    ('right', 1240.0, 'Line number 4 ', 'Line number 6 of the log'),
  ]) {
    testWidgets('a slow mouse drag down from the ground on the $side of the '
        'text selects from the nearest line, and moves and closes nothing', (
      tester,
    ) async {
      await open(
        tester,
        utf8.encode(_lines(200)),
        platform: TargetPlatform.macOS,
        window: const Size(1280, 800),
      );
      final top = tester.getTopLeft(page);
      double lineAt(int line) => placeOf(
        tester,
        'number 0 ',
        _lines(200).indexOf('Line number $line '),
      ).dy;
      final from = lineAt(3);
      final to = lineAt(6);

      final mouse = await tester.startGesture(
        Offset(x, from),
        kind: PointerDeviceKind.mouse,
      );
      for (var y = from; y < to; y++) {
        await mouse.moveBy(const Offset(0, 1));
        await tester.pump(const Duration(milliseconds: 8));
        expect(tester.getTopLeft(page), top);
      }
      await mouse.up();
      await tester.pumpAndSettle();

      final text = selected(tester, 'number 0 ').trim();
      expect(text, startsWith(first));
      expect(text, endsWith(last));
      done();
    });
  }

  testWidgets('a slow sideways mouse drag on the ground beside the text never '
      'pages', (tester) async {
    await open(
      tester,
      utf8.encode(_lines(200)),
      platform: TargetPlatform.macOS,
      window: const Size(1280, 800),
    );
    final left = tester.getTopLeft(page);

    final mouse = await tester.startGesture(
      const Offset(240, 300),
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 200; i++) {
      await mouse.moveBy(const Offset(-1, 0));
    }
    await tester.pump();
    expect(tester.getTopLeft(page), left);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(viewer(tester).index, 1);
    done();
  });

  testWidgets('a click on the ground beside the text toggles the chrome', (
    tester,
  ) async {
    await open(
      tester,
      utf8.encode(_lines(200)),
      platform: TargetPlatform.macOS,
      window: const Size(1280, 800),
    );

    await click(tester, const Offset(200, 300));
    await settleClicks(tester);
    expect(isChromeShown(tester), isFalse);
    done();
  });

  testWidgets('mouse cursor: the pointer over the text shows the text cursor', (
    tester,
  ) async {
    await openText(tester, _lines(200), platform: TargetPlatform.macOS);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(page));
    await tester.pump();

    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.text,
    );
    done();
  });

  testWidgets('mouse cursor: the margins of a text keep the arrow', (
    tester,
  ) async {
    await openText(tester, _lines(200), platform: TargetPlatform.macOS);

    final at = tester.getRect(page).centerLeft + const Offset(4, 0);
    expect(await cursorAt(tester, at), SystemMouseCursors.basic);
    done();
  });

  testWidgets('Up and Down scroll the text page, zoomed or not', (
    tester,
  ) async {
    await openText(tester, _lines(200), platform: TargetPlatform.macOS);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final once = scroll(tester).pixels;
    expect(once, greaterThan(0));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, 0);

    viewer(tester).zoom.zoomIn();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, greaterThan(0));
    done();
  });

  testWidgets('a wheel over the text scrolls it and never pages', (
    tester,
  ) async {
    await openText(tester, _lines(200), platform: TargetPlatform.macOS);
    final wheel = TestPointer(9, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(page));

    await tester.sendEventToBinding(wheel.scroll(const Offset(0, 200)));
    await tester.pumpAndSettle();

    expect(scroll(tester).pixels, 200);
    expect(viewer(tester).index, 1);
    done();
  });

  testWidgets('a wheel over a zoomed text scrolls it and leaves the pan', (
    tester,
  ) async {
    await openText(tester, _lines(200), platform: TargetPlatform.macOS);
    viewer(tester).zoom.zoomIn();
    await tester.pumpAndSettle();
    final before = viewer(tester).zoom.transformation.value.clone();
    final wheel = TestPointer(9, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(page));

    await tester.sendEventToBinding(wheel.scroll(const Offset(0, 100)));
    await tester.pumpAndSettle();

    expect(scroll(tester).pixels, greaterThan(0));
    expect(viewer(tester).zoom.transformation.value, before);
    done();
  });

  testWidgets('text scale: text at twice the size draws twice as high and '
      'scrolls with no overflow', (tester) async {
    await open(tester, utf8.encode(_lines(20)));
    final once = paragraph(tester, 'Line number 0').size.height;
    await tester.pumpWidget(const SizedBox.shrink());

    await open(tester, utf8.encode(_lines(20)), textScale: 2);

    expect(tester.takeException(), isNull);
    expect(
      paragraph(tester, 'Line number 0').size.height,
      greaterThanOrEqualTo(once * 1.9),
    );
    done();
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('screen reader: with the chrome always shown, both ends of the '
        'text scroll clear of it at ${scale}x text', (tester) async {
      await open(
        tester,
        utf8.encode('first\n${_lines(200)}\nlast'),
        isAccessible: true,
        textScale: scale,
        caption: 'A caption of the file, long enough to wrap to a second line',
      );

      expect(
        tester.getTopLeft(find.textContaining('first')).dy,
        greaterThan(tester.getBottomLeft(find.byType(MediaViewerCounter)).dy),
      );
      await scrollToEnd(tester);
      expect(
        tester.getBottomLeft(find.textContaining('last')).dy,
        lessThan(tester.getTopLeft(find.byType(MediaViewerCaption)).dy),
      );
      done();
    });
  }

  testWidgets('the text stays in place as a tap hides the status bar', (
    tester,
  ) async {
    const inset = FakeViewPadding(top: 47);
    tester.view
      ..viewPadding = inset
      ..padding = inset;
    await openText(tester, _lines(200));
    final before = tester.getTopLeft(find.textContaining('number 0'));

    await tester.tapAt(tester.getCenter(page));
    await tester.pump(const Duration(milliseconds: 400));
    tester.view
      ..viewPadding = FakeViewPadding.zero
      ..padding = FakeViewPadding.zero;
    await tester.pumpAndSettle();

    expect(isChromeShown(tester), isFalse);
    expect(tester.getTopLeft(find.textContaining('number 0')), before);
    done();
  });

  final bar = find.byType(StratumScrollbar);

  /// The place on screen of the start of the numbered line [number].
  Offset lineAt(WidgetTester tester, int number) {
    final name = 'number $number of';
    final block = paragraph(tester, name).text.toPlainText();
    return placeOf(tester, name, block.indexOf(name));
  }

  /// The last numbered line drawn whole above [bottom].
  int lastLineAbove(WidgetTester tester, double bottom) {
    var line = 0;
    while (lineAt(tester, line + 1).dy + 15 < bottom) {
      line++;
    }
    return line;
  }

  for (final scale in const [1.0, 1.5]) {
    testWidgets('pointer and drag: a press on the track keeps the last line '
        'clear of the chrome in view, at ${scale}x', (tester) async {
      await openText(tester, _lines(400));
      if (scale > 1) viewer(tester).zoom.zoomIn();
      await tester.pumpAndSettle();
      final track = tester.getRect(bar);
      final last = lastLineAbove(tester, track.bottom);
      final before = lineAt(tester, last).dy;

      await tester.tapAt(track.bottomRight - const Offset(5, 20));
      await tester.pumpAndSettle();

      final after = lineAt(tester, last).dy;
      expect(after, greaterThan(track.top));
      expect(before - after, greaterThan(track.height * 0.8));
      done();
    });
  }

  testWidgets('a mouse click that slips on the track scrolls as far as one '
      'that does not', (tester) async {
    await openText(tester, _lines(400));
    final at = tester.getRect(bar).bottomRight - const Offset(5, 40);

    final scrolled = <double>[];
    for (final slip in [0.0, 3.0, 15.0]) {
      scroll(tester).jumpTo(0);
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
      scrolled.add(scroll(tester).pixels);
    }

    expect(scrolled.first, greaterThan(0));
    expect(scrolled, everyElement(scrolled.first));
    done();
  });

  testWidgets('drag alternative: on touch the scrollbar shows between the '
      'chrome, and a press on its track scrolls', (tester) async {
    await openText(tester, _lines(400));

    expect(bar, findsOneWidget);
    final track = tester.getRect(bar);
    expect(track.top, tester.getBottomLeft(find.byType(MediaViewerCounter)).dy);
    expect(track.bottom, lessThan(_phone.height));

    await tester.tapAt(track.bottomCenter - const Offset(0, 20));
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, greaterThan(track.height * 0.8));
    expect(isChromeShown(tester), isTrue);
    done();
  });

  testWidgets('the scrollbar stays in reach on a zoomed text, and its thumb '
      'drags the text', (tester) async {
    await openText(tester, _lines(400));
    final before = tester.getRect(bar);
    viewer(tester).zoom.zoomIn();
    await tester.pumpAndSettle();

    expect(tester.getRect(bar), before);
    await tester.dragFrom(
      before.topCenter + const Offset(0, 10),
      const Offset(0, 100),
    );
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, greaterThan(500));
    done();
  });

  testWidgets('a thumb dragged down from the top scrolls at 1x and never '
      'closes the viewer', (tester) async {
    await openText(tester, _lines(400));

    await tester.dragFrom(
      tester.getRect(bar).topCenter + const Offset(0, 10),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MediaViewer), findsOneWidget);
    expect(scroll(tester).pixels, greaterThan(500));
    done();
  });

  testWidgets(
    'a swipe up at the edge, on the track, scrolls the text and never '
    'closes the viewer',
    (tester) async {
      await openText(tester, _lines(400));

      await tester.dragFrom(
        tester.getRect(bar).bottomRight - const Offset(4, 40),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(scroll(tester).pixels, inInclusiveRange(200, 400));
      done();
    },
  );

  testWidgets('a click on the track scrolls and leaves the chrome', (
    tester,
  ) async {
    await openText(tester, _lines(400), platform: TargetPlatform.macOS);

    final track = tester.getRect(bar);
    await tester.tapAt(
      track.bottomRight - const Offset(5, 20),
      kind: PointerDeviceKind.mouse,
    );
    await settleClicks(tester);

    expect(scroll(tester).pixels, greaterThan(track.height * 0.8));
    expect(isChromeShown(tester), isTrue);
    done();
  });

  for (final (platform, side) in const [
    (TargetPlatform.android, 48.0),
    (TargetPlatform.iOS, 44.0),
    (TargetPlatform.macOS, 24.0),
  ]) {
    for (final kind in const [
      PointerDeviceKind.touch,
      PointerDeviceKind.mouse,
    ]) {
      testWidgets('target size: the scrollbar takes a ${kind.name} press and '
          'its thumb a drag ${side}px from the edge on ${platform.name}', (
        tester,
      ) async {
        await openText(tester, _lines(400), platform: platform);
        final track = tester.getRect(bar);
        final inner = _phone.width - side + 1;

        await tester.tapAt(Offset(inner, track.bottom - 20), kind: kind);
        await settleClicks(tester);
        expect(scroll(tester).pixels, greaterThan(0));
        expect(isChromeShown(tester), isTrue);

        scroll(tester).jumpTo(0);
        await tester.pumpAndSettle();
        await tester.dragFrom(
          Offset(inner, track.top + 10),
          const Offset(0, 100),
          kind: kind,
        );
        await tester.pumpAndSettle();
        expect(scroll(tester).pixels, greaterThan(500));
        done();
      });
    }
  }

  testWidgets('target size: under an app-wide Windows look the scrollbar '
      'keeps its own look, and a press at its end scrolls a page', (
    tester,
  ) async {
    await open(
      tester,
      utf8.encode(_lines(400)),
      scrollbarLook: StratumScrollbarLook.windows,
    );
    final track = tester.getRect(bar);

    expect(windowsArrowPainters, findsNothing);
    await tester.tapAt(track.bottomRight - const Offset(5, 8));
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, greaterThan(track.height * 0.8));
    done();
  });

  testWidgets('a finger that rests on the track scrolls nothing, and a second '
      'one then zooms', (tester) async {
    await openText(tester, _lines(400));
    final track = tester.getRect(bar);

    final first = await tester.startGesture(
      track.centerRight - const Offset(20, 0),
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(scroll(tester).pixels, 0);
    final second = await tester.startGesture(tester.getCenter(page));
    for (var i = 0; i < 12; i++) {
      await second.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    expect(viewer(tester).zoom.scale, greaterThan(1.2));
    expect(scroll(tester).pixels, 0);
    done();
  });

  testWidgets('a long press on the track selects the text under it and '
      'scrolls nothing', (tester) async {
    await openText(tester, _sized(8000));

    await tester.longPressAt(
      tester.getRect(bar).centerLeft + const Offset(10, 0),
    );
    await tester.pumpAndSettle();

    expect(selected(tester, 'xxx'), isNotEmpty);
    expect(scroll(tester).pixels, 0);
    done();
  });

  Finder sideButton(String label) => find.byWidgetPredicate(
    (widget) => widget is StratumIconButton && widget.semanticLabel == label,
  );

  for (final look in [null, StratumScrollbarLook.windows]) {
    testWidgets('both side buttons keep one inset on a picture and on a long '
        'text, clear of the bar the viewer draws under '
        '${look == null ? 'no app-wide look' : 'an app-wide Windows look'}', (
      tester,
    ) async {
      const inset = 8.0;
      await open(
        tester,
        utf8.encode(_lines(400)),
        scrollbarLook: look,
        // Its tap target adds no padding around a button's drawn box.
        platform: TargetPlatform.macOS,
      );
      final next = tester.getRect(sideButton('Next'));
      final previous = tester.getRect(sideButton('Previous'));
      expect(bar, findsOneWidget);
      expect(_phone.width - next.right, inset);
      expect(previous.left, inset);
      final drawn =
          tester.getRect(bar).right -
          StratumScrollbarMetrics.of(StratumScrollbarLook.custom).barThickness;
      expect(next.right, lessThanOrEqualTo(drawn));

      viewer(tester).showItem(0);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.getRect(sideButton('Next')), next);
      }
      expect(bar, findsNothing);
      done();
    });
  }

  Color? groundOf(WidgetTester tester, String label) => tester
      .widget<StratumIconButton>(sideButton(label))
      .customStyle
      ?.background;

  testWidgets('a wide window holds the text to a centered column clear of the '
      'side buttons, with the scrollbar at the edge, and a drag beside it '
      'scrolls', (tester) async {
    const window = Size(1200, 800);
    await open(tester, utf8.encode(_lines(400)), window: window);

    final block = tester.getRect(
      find
          .ancestor(
            of: find.textContaining('number 0 '),
            matching: find.byType(DefaultSelectionStyle),
          )
          .first,
    );
    expect(block.width, 720);
    expect(block.center.dx, window.width / 2);
    for (final label in ['Previous', 'Next']) {
      expect(tester.getRect(sideButton(label)).overlaps(block), isFalse);
    }
    expect(tester.getRect(bar).right, window.width);

    await tester.dragFrom(const Offset(120, 600), const Offset(0, -200));
    await tester.pump();
    expect(scroll(tester).pixels, greaterThan(150));
    done();
  });

  testWidgets('contrast and labels: a side button stands on a lighter ground '
      'than the chrome that its icon still reads on, over the text and over a '
      'picture', (tester) async {
    await open(tester, utf8.encode(_lines(400)), window: const Size(800, 900));
    final theme = StratumTheme.of(
      tester.element(page),
      themeMode: ThemeMode.dark,
    );
    final ground = theme.transparent.black.p50;
    expect(groundOf(tester, 'Previous'), ground);
    expect(groundOf(tester, 'Next'), ground);
    final overWhite = Color.alphaBlend(ground, const Color(0xFFFFFFFF));
    final icon = find.descendant(
      of: sideButton('Next'),
      matching: find.byType(Icon),
    );
    final color =
        tester.widget<Icon>(icon).color ??
        IconTheme.of(tester.element(icon)).color!;
    expect(
      (color.computeLuminance() + 0.05) / (overWhite.computeLuminance() + 0.05),
      greaterThanOrEqualTo(3),
    );

    viewer(tester).showItem(0);
    await tester.pumpAndSettle();
    expect(groundOf(tester, 'Next'), ground);
    done();
  });

  testWidgets('the side buttons keep the ground before and after a zoom of a '
      'centered column', (tester) async {
    await open(tester, utf8.encode(_lines(400)), window: const Size(1200, 800));
    final ground = groundOf(tester, 'Next');
    expect(ground, isNotNull);

    viewer(tester).zoom.toggleAt(const Offset(600, 400));
    await tester.pumpAndSettle();
    expect(groundOf(tester, 'Next'), ground);
    done();
  });

  testWidgets('the scrollbar stays clear of a cutout at the end side', (
    tester,
  ) async {
    const inset = FakeViewPadding(right: 44);
    tester.view
      ..viewPadding = inset
      ..padding = inset;
    await open(tester, utf8.encode(_lines(400)), window: const Size(844, 390));

    expect(tester.getRect(bar).right, 800);
    done();
  });

  testWidgets('a long jump of the thumb builds only what is near the screen, '
      'and both ends stay in reach', (tester) async {
    await openText(tester, _lines(18000));
    final track = tester.getRect(bar);
    var inFrame = 0;
    var most = 0;
    debugOnRebuildDirtyWidget = (element, isRebuild) {
      if (element.widget is Text && !isRebuild) inFrame++;
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    Future<void> frame() async {
      inFrame = 0;
      await tester.pump(const Duration(milliseconds: 16));
      most = math.max(most, inFrame);
    }

    Future<void> jump(Offset from, double dy) async {
      final finger = await tester.startGesture(from);
      await finger.moveBy(Offset(0, dy.sign));
      await frame();
      await finger.moveBy(Offset(0, dy));
      await frame();
      await finger.moveBy(Offset(0, dy.sign));
      await frame();
      await finger.up();
      await tester.pumpAndSettle();
    }

    await jump(track.topRight + const Offset(-6, 10), track.height);
    expect(scroll(tester).extentAfter, moreOrLessEquals(0, epsilon: 1));
    expect(built(tester).last, contains('number 17999 of'));

    await jump(track.bottomRight + const Offset(-6, -10), -track.height);
    expect(scroll(tester).pixels, 0);
    expect(built(tester).first, startsWith('Line number 0 of'));

    await jump(track.topRight + const Offset(-6, 10), track.height / 40);
    final shown = built(tester);
    expect(shown.first, isNot(startsWith('Line number 0 of')));
    await scrollToEnd(tester);
    while (scroll(tester).pixels > 0) {
      scroll(tester).jumpTo(math.max(0, scroll(tester).pixels - 4000));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(built(tester).first, startsWith('Line number 0 of'));
    expect(most, inInclusiveRange(1, 30));
    debugOnRebuildDirtyWidget = null;
    done();
  });

  testWidgets('blank lines split into blocks too, so a jump into them lays '
      'out only what is near the screen', (tester) async {
    await openText(tester, '${'\n' * 20000}${_lines(2000)}');

    expect(
      built(tester).first,
      '\n' * (kMediaViewerTextBlockLines - 1),
      reason: 'the next block starts the next line on its own',
    );
    expect(built(tester).length, lessThan(5));
    scroll(tester).jumpTo(scroll(tester).maxScrollExtent * 0.9);
    await tester.pump();
    expect(built(tester).length, lessThan(12));
    done();
  });

  testWidgets('a turned screen keeps the text at the top in place', (
    tester,
  ) async {
    final text = [
      for (var i = 0; i < 400; i++) 'Line number $i of the log ${'word ' * 20}',
    ].join('\n');
    await openText(tester, text);
    scroll(tester).jumpTo(12000);
    await tester.pumpAndSettle();
    final barBottom = tester.getBottomLeft(find.byType(MediaViewerCounter)).dy;
    int topLine() {
      final numbers = built(tester)
          .expand(RegExp(r'number (\d+) of').allMatches)
          .map((match) => int.parse(match[1]!));
      return numbers.firstWhere((line) => lineAt(tester, line).dy > barBottom);
    }

    final before = topLine();
    expect(before, greaterThan(50));
    for (final window in [_phone.flipped, _phone]) {
      tester.view.physicalSize = window;
      await tester.pumpAndSettle();
      expect(topLine(), closeTo(before, 2), reason: '$window');
    }

    scroll(tester).jumpTo(0);
    await tester.pumpAndSettle();
    tester.view.physicalSize = _phone.flipped;
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, 0);
    done();
  });

  testWidgets('scrolling back up after a long jump moves the text by what the '
      'finger moved', (tester) async {
    await openText(tester, _lines(18000));
    final position = scroll(tester);
    position.jumpTo(position.maxScrollExtent / 2);
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      final line = built(tester)
          .expand(RegExp(r'number (\d+) of').allMatches)
          .map((match) => int.parse(match[1]!))
          .firstWhere((line) => lineAt(tester, line).dy > 200);
      final before = lineAt(tester, line).dy;
      position.jumpTo(position.pixels - 200);
      await tester.pump();
      expect(
        lineAt(tester, line).dy - before,
        moreOrLessEquals(200, epsilon: 1),
      );
    }
    done();
  });

  testWidgets('a text that fits shows no scrollbar', (tester) async {
    await openText(tester, 'short');

    expect(bar, findsNothing);
    done();
  });

  testWidgets('a big file shows no text while its check runs, nor a spinner '
      'when the check is short', (tester) async {
    final bytes = utf8.encode(_sized(kMediaViewerTextSliceBytes * 3));
    await open(tester, bytes, settles: false);

    final spinner = find.byType(StratumSpinner);
    expect(find.byType(MediaViewerTextFile), findsOneWidget);
    expect(spinner, findsNothing);
    expect(page, findsNothing);

    await tester.pumpAndSettle();
    expect(spinner, findsNothing);
    expect(page, findsOneWidget);
    done();
  });

  /// Drags the item before the text aside, and holds the finger down.
  Future<TestGesture> dragToText(WidgetTester tester, String text) async {
    await openText(tester, text, platform: TargetPlatform.iOS);
    viewer(tester).showItem(0);
    await tester.pumpAndSettle();
    final finger = await tester.startGesture(_phone.center(Offset.zero));
    for (var i = 0; i < 8; i++) {
      await finger.moveBy(const Offset(-30, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    return finger;
  }

  testWidgets('a long text waits behind the spinner while a finger moves the '
      'pager, and shows once it rests', (tester) async {
    final finger = await dragToText(
      tester,
      _sized(kMediaViewerTextInstantBytes + 1),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(MediaViewerTextFile), findsOneWidget);
    expect(page, findsNothing);
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);

    await finger.up();
    await tester.pumpAndSettle();
    expect(viewer(tester).index, 1);
    expect(page, findsOneWidget);
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
    done();
  });

  testWidgets('a short text shows at once while a finger moves the pager', (
    tester,
  ) async {
    final finger = await dragToText(
      tester,
      _sized(kMediaViewerTextInstantBytes),
    );

    expect(page, findsOneWidget);
    expect(find.byType(StratumSpinner), findsNothing);
    await finger.up();
    await tester.pumpAndSettle();
    done();
  });

  testWidgets('a long text waits until the viewer has opened', (tester) async {
    await open(
      tester,
      utf8.encode(_sized(kMediaViewerTextInstantBytes + 1)),
      settles: false,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(MediaViewerTextFile), findsOneWidget);
    expect(page, findsNothing);

    await tester.pumpAndSettle();
    expect(page, findsOneWidget);
    done();
  });

  testWidgets('a short text shows while the viewer opens', (tester) async {
    await open(tester, utf8.encode('hello there'), settles: false);

    expect(find.text('hello there'), findsOneWidget);
    expect(find.byType(StratumSpinner), findsNothing);
    await tester.pumpAndSettle();
    done();
  });

  testWidgets('the check of a big file stops when its page leaves', (
    tester,
  ) async {
    final bytes = utf8.encode(_sized(kMediaViewerTextSliceBytes * 3));
    await open(tester, bytes, settles: false);
    expect(page, findsNothing);

    // The test fails at its end when a slice is still scheduled.
    await tester.pumpWidget(const SizedBox.shrink());
    done();
  });

  for (final (name, text) in [
    ('of ordinary lines', _sized(kMediaViewerTextMaxBytes)),
    ('of one unbroken line', 'x' * kMediaViewerTextMaxBytes),
    ('of one character with endless marks', 'a${'\u0301' * 100000}'),
  ]) {
    testWidgets('a long text $name lays out only what is near the screen', (
      tester,
    ) async {
      await openText(tester, text);

      expect(built(tester).join().length, lessThan(20000));
      done();
    });
  }

  test('a text of one unbroken line splits in time that grows with its '
      'length alone', () async {
    const pieces = 64;
    final piece = 'x' * (64 * 1024);
    final text = piece * pieces;

    // Reading on to the end for every block costs many times the pieces.
    expect(
      await costRatio(
        () => mediaViewerTextBlocks(text),
        baseline: () {
          for (var i = 0; i < pieces; i++) {
            mediaViewerTextBlocks(piece);
          }
        },
      ),
      lessThan(4),
    );
    final blocks = mediaViewerTextBlocks(text);
    expect(blocks.map((block) => block.text).join().length, text.length);
  });

  testWidgets('one Arabic line between Latin lines reads from the right alone, '
      'and the copy keeps every line end', (tester) async {
    const arabic = '\u0645\u0631\u062D\u0628\u0627.';
    const text = 'first [ok].\n12:00\n$arabic\n[42]\nthird [ok].\nfourth.';
    await openText(tester, text, platform: TargetPlatform.macOS);

    expect(built(tester), [
      'first [ok].\n12:00',
      '$arabic\n[42]',
      'third [ok].\nfourth.',
    ]);
    expect(paragraph(tester, 'first').textDirection, TextDirection.ltr);
    expect(paragraph(tester, arabic).textDirection, TextDirection.rtl);
    expect(paragraph(tester, 'third').textDirection, TextDirection.ltr);
    await click(tester, placeOf(tester, 'first', 0));
    await selectAll(tester);
    expect(await copy(tester), text);
    await settleClicks(tester);
    done();
  });

  testWidgets('every block of a cut paragraph reads by the first letter of '
      'that paragraph', (tester) async {
    // Each head fills the first block, so the word after it starts the next.
    final hebrew = '\u05D0' * (kMediaViewerTextBlockLength - 1);
    final latin = 'x' * (kMediaViewerTextBlockLength - 1);
    const arabic = '\u0645\u0631\u062D\u0628\u0627';
    const line = '\u05E9\u05DC\u05D5\u05DD';
    await open(
      tester,
      utf8.encode('${hebrew}abc\n$line\n$latin$arabic end'),
      window: const Size(1200, 2000),
    );

    expect(built(tester), [hebrew, 'abc\n$line', latin, '$arabic end']);
    expect(
      [
        for (final block in built(tester))
          tester
              .widget<Text>(
                find.descendant(of: page, matching: find.text(block)),
              )
              .textDirection,
      ],
      [
        TextDirection.rtl,
        TextDirection.rtl,
        TextDirection.ltr,
        TextDirection.ltr,
      ],
    );
    done();
  });

  /// The direction each block draws in, null where it takes the app's.
  List<TextDirection?> directions(List<MediaViewerTextBlock> blocks) => [
    for (final block in blocks)
      block.paragraphDirection ?? MediaViewerTextPage.directionOf(block.text),
  ];

  test('a cut paragraph with no letter takes no direction from the line after '
      'it', () {
    final head = '1' * (kMediaViewerTextBlockLength - 1);
    final tail = '2' * 501;
    const line = '\u05E9\u05DC\u05D5\u05DD';

    final blocks = mediaViewerTextBlocks('$head$tail\n$line');

    expect(blocks.map((block) => block.text), [head, '$tail\n', line]);
    expect(directions(blocks), [null, null, TextDirection.rtl]);
  });

  test('every block of a long paragraph reads by its first letter, wherever '
      'that letter falls', () {
    const length = kMediaViewerTextBlockLength - 1;
    final digits = '1' * length;
    final first = '\u05D0${'x' * (length - 1)}';
    final middle = 'y' * length;

    final blocks = mediaViewerTextBlocks('$digits$first${middle}end');

    expect(blocks.map((block) => block.text), [digits, first, middle, 'end']);
    expect(directions(blocks), List.filled(4, TextDirection.rtl));
  });

  test(
    'a paragraph of the other direction after a cut one is its own block',
    () {
      final head = '\u05D0' * (kMediaViewerTextBlockLength - 1);

      final blocks = mediaViewerTextBlocks('${head}abc\nsecond');

      expect(blocks.map((block) => block.text), [head, 'abc\n', 'second']);
      expect(directions(blocks), [
        TextDirection.rtl,
        TextDirection.rtl,
        TextDirection.ltr,
      ]);
    },
  );

  testWidgets('a long line is cut at a character edge, never inside one', (
    tester,
  ) async {
    const family = '\u{1F468}\u200D\u{1F469}\u200D\u{1F467}';
    final head = 'x' * (kMediaViewerTextBlockLength - 4);
    await openText(tester, '$head$family tail');

    expect(built(tester).first, head);
    await scrollToEnd(tester);
    expect(built(tester).last, '$family tail');
    done();
  });

  testWidgets('Windows and old Mac line ends, tabs, right-to-left, and Thai '
      'text draw with no error', (tester) async {
    await openText(
      tester,
      'one\r\ntwo\rthree\tfour\n'
      '\u0645\u0631\u062D\u0628\u0627\n'
      '\u0E17\u0E35\u0E48\u0E19\u0E35\u0E48',
    );

    expect(tester.takeException(), isNull);
    expect(built(tester), [
      'one\ntwo\nthree\tfour',
      '\u0645\u0631\u062D\u0628\u0627',
      '\u0E17\u0E35\u0E48\u0E19\u0E35\u0E48',
    ]);
    done();
  });

  for (final (name, text, direction) in const [
    (
      'Arabic after digits',
      '12. \u0645\u0631\u062D\u0628\u0627 abc',
      TextDirection.rtl,
    ),
    ('Latin after an emoji', '\u{1F600} hello \u0645\u0631', TextDirection.ltr),
    ('no letter at all', '{ 1, 2 }', TextDirection.rtl),
  ]) {
    testWidgets('in a right-to-left app a text of $name reads '
        '${direction.name}', (tester) async {
      await open(tester, utf8.encode(text), appDirection: TextDirection.rtl);

      expect(paragraph(tester, text).textDirection, direction);
      done();
    });
  }

  testWidgets('in a left-to-right app a right-to-left text reads from the '
      'right', (tester) async {
    await openText(tester, '\u0645\u0631\u062D\u0628\u0627');

    expect(paragraph(tester, '\u0645\u0631').textDirection, TextDirection.rtl);
    done();
  });

  testWidgets('the copy shortcut copies the selection with every line end', (
    tester,
  ) async {
    final long = 'word ' * 250;
    final text = 'one\ntwo\n$long\n\n$long\nend';
    // Selecting all takes the blocks built, so the window holds them all.
    await open(
      tester,
      utf8.encode(text),
      platform: TargetPlatform.macOS,
      window: const Size(1200, 2000),
    );
    await click(tester, placeOf(tester, 'one', 0));

    await selectAll(tester);

    expect(await copy(tester), text);
    await settleClicks(tester);
    done();
  });

  testWidgets('a double click selects a word, a triple click its line, and '
      'neither toggles the chrome', (tester) async {
    await openText(tester, _lines(20), platform: TargetPlatform.macOS);
    final at = placeOf(tester, 'number 0', 6);

    await click(tester, at);
    await click(tester, at);
    expect(selected(tester, 'number 0'), 'number');
    await click(tester, at);
    expect(selected(tester, 'number 0').trim(), 'Line number 0 of the log');

    await settleClicks(tester);
    expect(isChromeShown(tester), isTrue);
    expect(viewer(tester).zoom.scale, 1);
    done();
  });

  testWidgets('a double click whose second press is held selects the word and '
      'leaves the chrome, and a quick click that clears it toggles', (
    tester,
  ) async {
    await openText(tester, _lines(20), platform: TargetPlatform.macOS);
    final at = placeOf(tester, 'number 0', 6);

    await click(tester, at);
    final held = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
    // The selection takes the word while the second press is still down.
    await tester.pump(const Duration(milliseconds: 150));
    await held.up();
    await settleClicks(tester);
    expect(selected(tester, 'number 0'), 'number');
    expect(isChromeShown(tester), isTrue);

    await click(tester, placeOf(tester, 'number 0', 20));
    await settleClicks(tester);
    expect(selected(tester, 'number 0'), isEmpty);
    expect(isChromeShown(tester), isFalse);
    done();
  });

  testWidgets('a click toggles the chrome, and a shift click extends the '
      'selection and keeps it', (tester) async {
    await openText(tester, _lines(20), platform: TargetPlatform.macOS);

    await click(tester, placeOf(tester, 'number 0', 0));
    await settleClicks(tester);
    expect(isChromeShown(tester), isFalse);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await click(tester, placeOf(tester, 'number 0', 11));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await settleClicks(tester);
    expect(selected(tester, 'number 0'), startsWith('ine numbe'));
    expect(isChromeShown(tester), isFalse);
    done();
  });

  testWidgets('a click that slips toggles the chrome, and one that selects a '
      'character on the way does not', (tester) async {
    await openText(tester, _lines(40), platform: TargetPlatform.macOS);
    // Too far apart for a double click.
    final places = [
      placeOf(tester, 'Line number 3 ', 5),
      placeOf(tester, 'Line number 3 ', 400),
    ];

    for (final (index, slip) in const [
      Offset(0, 1),
      Offset(0, 2),
      Offset(0, 4),
      Offset(1, 0),
    ].indexed) {
      await slipClick(tester, places[index % 2], slip);
      expect(isChromeShown(tester), index.isOdd, reason: '$slip');
    }
    await slipClick(tester, places.first, const Offset(16, 0));
    expect(selected(tester, 'Line number 3 '), isNotEmpty);
    expect(isChromeShown(tester), isTrue);
    done();
  });

  testWidgets('a slow sideways mouse drag selects and never pages', (
    tester,
  ) async {
    await openText(tester, _lines(20), platform: TargetPlatform.macOS);

    final mouse = await tester.startGesture(
      placeOf(tester, 'number 0', 0),
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 60; i++) {
      await mouse.moveBy(const Offset(1.5, 0));
    }
    await mouse.up();
    await tester.pumpAndSettle();

    expect(selected(tester, 'number 0'), isNotEmpty);
    expect(viewer(tester).index, 1);
    done();
  });

  testWidgets('a selection is gone after paging away and back', (tester) async {
    await openText(tester, _lines(200));
    await tester.longPressAt(tester.getCenter(page));
    await tester.pumpAndSettle();

    viewer(tester).showItem(2);
    await tester.pumpAndSettle();
    viewer(tester).showItem(1);
    await tester.pumpAndSettle();

    expect(
      paragraph(tester, 'number 0 ').selections.where((s) => !s.isCollapsed),
      isEmpty,
    );
    done();
  });

  testWidgets('a diagonal trackpad scroll on a zoomed text scrolls it and pans '
      'it sideways', (tester) async {
    await openText(tester, _lines(200), platform: TargetPlatform.macOS);
    viewer(tester).zoom.zoomIn();
    await tester.pumpAndSettle();
    final before = viewer(tester).zoom.transformation.value.getTranslation();
    final trackpad = TestPointer(9, PointerDeviceKind.trackpad)
      ..hover(tester.getCenter(page));

    await tester.sendEventToBinding(trackpad.scroll(const Offset(30, 40)));
    await tester.pumpAndSettle();

    final after = viewer(tester).zoom.transformation.value.getTranslation();
    expect(after.x, moreOrLessEquals(before.x - 30));
    expect(after.y, before.y);
    expect(scroll(tester).pixels, 40);
    done();
  });

  testWidgets('a mostly sideways scroll at 1x pages and never scrolls the '
      'text', (tester) async {
    await openText(tester, _lines(200), platform: TargetPlatform.macOS);
    final wheel = TestPointer(9, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(page));

    await tester.sendEventToBinding(wheel.scroll(const Offset(150, 10)));
    await tester.pumpAndSettle();

    expect(viewer(tester).index, 2);
    viewer(tester).showItem(1);
    await tester.pumpAndSettle();
    expect(scroll(tester).pixels, 0);
    done();
  });

  testWidgets('contrast and labels: the text and the too-long line pass the '
      'text contrast guideline', (tester) async {
    await openText(tester, 'short ${_sized(kMediaViewerTextMaxBytes)}');
    await scrollToEnd(tester);

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    done();
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final contrast in [
      StratumHighContrastMode.off,
      StratumHighContrastMode.on,
    ]) {
      testWidgets('contrast in every theme: the text, the too-long line, and '
          'the empty-file line pass in ${mode.name} with high contrast '
          '${contrast.name}', (tester) async {
        await open(
          tester,
          utf8.encode('short ${_sized(kMediaViewerTextMaxBytes)}'),
          mode: mode,
          highContrast: contrast,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await scrollToEnd(tester);
        expect(find.textContaining('too long'), findsOneWidget);
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.pumpWidget(const SizedBox.shrink());
        await open(tester, const [], mode: mode, highContrast: contrast);
        expect(find.text('Empty file'), findsOneWidget);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        done();
      });
    }
  }

  testWidgets('reduced motion: a press on the scrollbar track lands in its '
      'first frame', (tester) async {
    await open(tester, utf8.encode(_lines(400)), disableAnimations: true);

    await tester.tapAt(tester.getRect(bar).bottomRight - const Offset(5, 20));
    await tester.pump();
    final first = scroll(tester).pixels;
    await tester.pumpAndSettle();

    expect(first, greaterThan(0));
    expect(scroll(tester).pixels, first);
    done();
  });

  testWidgets('screen reader: the text of a text file reads as its own node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openText(tester, 'alpha beta');

    expect(find.bySemanticsLabel('alpha beta'), findsOneWidget);
    handle.dispose();
    done();
  });

  testWidgets('the empty-file and too-long params win on screen and in '
      'semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, const [], emptyFileLabel: 'Nothing here');
    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.bySemanticsLabel('Nothing here'), findsOneWidget);
    expect(find.text('Empty file'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await open(
      tester,
      utf8.encode(_sized(kMediaViewerTextMaxBytes + 1)),
      tooLongLabel: 'Cut off',
    );
    await scrollToEnd(tester);
    expect(find.text('Cut off'), findsOneWidget);
    expect(find.bySemanticsLabel('Cut off'), findsOneWidget);
    handle.dispose();
    done();
  });
}
