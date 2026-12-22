import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph, RendererBinding;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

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
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
          ),
        ),
        home: SizedBox(key: _openerKey),
      ),
    );
    final file = MediaViewerItem.file(
      MediaViewerFile.bytes(Uint8List.fromList(bytes), name: 'notes.txt'),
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
      ),
    );
    await tester.pumpAndSettle();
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
    final text = 'start ${_sized(kMediaViewerTextMaxBytes)}';
    await openText(tester, text);

    final shown = tester.widget<Text>(find.textContaining('start x'));
    expect(shown.data, hasLength(kMediaViewerTextMaxBytes));
    scroll(tester).jumpTo(scroll(tester).maxScrollExtent);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Showing the start only. This file is too long to show in full.',
      ),
      findsOneWidget,
    );
    done();
  });

  testWidgets('a file at the cap shows whole, with no too-long line', (
    tester,
  ) async {
    await openText(tester, _sized(kMediaViewerTextMaxBytes));

    scroll(tester).jumpTo(scroll(tester).maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.textContaining('too long'), findsNothing);
    done();
  });

  testWidgets('an over-cap file with a multi-byte character across the cap '
      'shows its start, not the card', (tester) async {
    final head = _sized(kMediaViewerTextMaxBytes - 1);
    await openText(tester, '$head\u{1F600} tail');

    expect(find.byType(MediaViewerCannotPreview), findsNothing);
    expect(tester.widget<Text>(find.textContaining('xxx')).data, head);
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
    scroll(tester).jumpTo(scroll(tester).maxScrollExtent);
    await tester.pumpAndSettle();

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

  testWidgets('a pinch zooms the text page', (tester) async {
    await openText(tester, _lines(200));
    final center = tester.getCenter(page);

    final first = await tester.startGesture(center - const Offset(0, 20));
    final second = await tester.startGesture(center + const Offset(0, 20));
    // A finger moves a few pixels a frame, so the span grows past its slop
    // before one finger passes the list's.
    for (var i = 0; i < 15; i++) {
      await first.moveBy(const Offset(0, -8));
      await second.moveBy(const Offset(0, 8));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    expect(viewer(tester).zoom.scale, greaterThan(1.5));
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

  testWidgets('text scale: text at twice the size scrolls with no overflow', (
    tester,
  ) async {
    await open(tester, utf8.encode(_lines(200)), textScale: 2);

    expect(tester.takeException(), isNull);
    expect(scroll(tester).maxScrollExtent, greaterThan(0));
    done();
  });

  testWidgets('contrast and labels: the text and the too-long line pass the '
      'text contrast guideline', (tester) async {
    await openText(tester, 'short ${_sized(kMediaViewerTextMaxBytes)}');
    scroll(tester).jumpTo(scroll(tester).maxScrollExtent);
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(textContrastGuideline));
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
    scroll(tester).jumpTo(scroll(tester).maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Cut off'), findsOneWidget);
    expect(find.bySemanticsLabel('Cut off'), findsOneWidget);
    handle.dispose();
    done();
  });
}
