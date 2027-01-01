import 'dart:convert' show utf8;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _window = Size(800, 800);
const double _viewerHeight = 500;

/// A spot of the picture that no control covers.
const Offset _picture = Offset(300, 250);

void main() {
  late ReadyPicture picture;
  late ScrollController page;
  late FocusNode before;
  late FocusNode after;
  var wheelAt = Duration.zero;

  List<MediaViewerItem> pictures(int count, {String? caption}) => [
    for (var i = 0; i < count; i++)
      MediaViewerItem.image(picture, caption: caption),
  ];

  /// A route holding a page, with [inPage] between two buttons; [scrolls] false
  /// leaves no scroll view around them.
  Future<void> pumpPage(
    WidgetTester tester,
    Widget Function() inPage, {
    bool scrolls = true,
  }) async {
    tester.view.physicalSize = _window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    page = ScrollController();
    addTearDown(page.dispose);
    before = FocusNode(debugLabel: 'before');
    addTearDown(before.dispose);
    after = FocusNode(debugLabel: 'after');
    addTearDown(after.dispose);
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: const SizedBox(),
      ),
    );
    final column = Column(
      children: [
        TextButton(
          focusNode: before,
          onPressed: () {},
          child: const Text('Before'),
        ),
        SizedBox(height: _viewerHeight, child: inPage()),
        TextButton(
          focusNode: after,
          onPressed: () {},
          child: const Text('After'),
        ),
        if (scrolls) const SizedBox(height: 1200),
      ],
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              body: scrolls
                  ? SingleChildScrollView(controller: page, child: column)
                  : column,
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  MediaViewerState viewer(WidgetTester tester) =>
      tester.state<MediaViewerState>(find.byType(MediaViewer));

  bool isFocusInViewer() {
    final context = FocusManager.instance.primaryFocus?.context;
    return context?.findAncestorStateOfType<MediaViewerState>() != null;
  }

  /// Turns a mouse wheel by [delta] over [at], as a turn of its own.
  Future<void> wheel(WidgetTester tester, Offset at, Offset delta) async {
    wheelAt += const Duration(seconds: 1);
    final mouse = TestPointer(9, PointerDeviceKind.mouse)..hover(at);
    await tester.sendEventToBinding(mouse.scroll(delta, timeStamp: wheelAt));
    await tester.pumpAndSettle();
  }

  Future<void> fingerDrag(WidgetTester tester, Offset from, Offset by) async {
    const steps = 10;
    final finger = await tester.startGesture(from);
    for (var i = 0; i < steps; i++) {
      await finger.moveBy(by / steps.toDouble());
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 400));
    await finger.up();
    await tester.pumpAndSettle();
  }

  group('a viewer drawn in a page that scrolls', () {
    testWidgets('does not take the focus as the page opens', (tester) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));

      expect(isFocusInViewer(), isFalse);
    });

    testWidgets('is passed by Tab, and by Shift and Tab going back', (
      tester,
    ) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));
      before.requestFocus();
      await tester.pump();

      var stops = 0;
      for (var i = 0; i < 30 && !after.hasFocus; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        if (isFocusInViewer()) stops++;
      }
      expect(after.hasFocus, isTrue, reason: 'Tab never leaves the viewer');
      expect(stops, greaterThan(1), reason: 'Tab skips the viewer controls');

      var stopsBack = 0;
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      for (var i = 0; i < 30 && !before.hasFocus; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        if (isFocusInViewer()) stopsBack++;
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(before.hasFocus, isTrue, reason: 'Shift and Tab never leaves');
      expect(stopsBack, stops);
    });

    testWidgets('lets a mouse wheel turned over the picture scroll the page', (
      tester,
    ) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));

      await wheel(tester, _picture, const Offset(0, 100));

      expect(page.offset, 100);
      expect(viewer(tester).index, 0);
    });

    testWidgets('lets a finger drag up or down over the picture scroll the '
        'page, and never closes', (tester) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));

      await fingerDrag(tester, _picture, const Offset(0, 320));
      expect(find.byType(MediaViewer), findsOneWidget);

      await fingerDrag(tester, _picture, const Offset(0, -200));
      final scrolled = page.offset;
      expect(scrolled, greaterThan(100));

      await fingerDrag(tester, _picture, const Offset(0, 100));
      expect(page.offset, lessThan(scrolled));
      expect(find.byType(MediaViewer), findsOneWidget);
    });

    testWidgets('lets a finger flick that starts with a long move scroll the '
        'page', (tester) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));

      final finger = await tester.startGesture(_picture);
      await finger.moveBy(const Offset(0, -60));
      await finger.moveBy(const Offset(0, -40));
      await finger.up();
      await tester.pumpAndSettle();

      expect(page.offset, greaterThan(0));
    });

    testWidgets('still zooms by a pinch', (tester) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));

      final left = await tester.startGesture(_picture, pointer: 1);
      final right = await tester.startGesture(
        _picture + const Offset(100, 0),
        pointer: 2,
      );
      await left.moveBy(const Offset(-60, 0));
      await right.moveBy(const Offset(60, 0));
      await left.up();
      await right.up();
      await tester.pumpAndSettle();

      expect(viewer(tester).zoom.isZoomed, isTrue);
      expect(page.offset, 0);
    });

    testWidgets('is no route for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Media viewer')),
        isSemantics(
          label: 'Media viewer',
          scopesRoute: false,
          namesRoute: false,
        ),
      );
      semantics.dispose();
    });

    testWidgets('lets a two-finger trackpad scroll over the picture scroll '
        'the page', (tester) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));

      final pad = await tester.createGesture(kind: PointerDeviceKind.trackpad);
      await pad.panZoomStart(_picture);
      for (var i = 1; i <= 10; i++) {
        await pad.panZoomUpdate(_picture, pan: Offset(0, -20.0 * i));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await pad.panZoomEnd();
      await tester.pumpAndSettle();

      expect(page.offset, greaterThan(100));
      expect(viewer(tester).index, 0);
    });

    testWidgets('still pages by a sideways finger drag', (tester) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));

      await fingerDrag(tester, const Offset(600, 250), const Offset(-500, 0));

      expect(viewer(tester).index, 1);
      expect(page.offset, 0);
    });

    testWidgets('pans a zoomed picture by a finger drag up', (tester) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));
      final zoom = viewer(tester).zoom..toggleAt(const Offset(400, 250));
      await tester.pumpAndSettle();
      final top = zoom.transformation.value.getTranslation().y;

      await fingerDrag(tester, _picture, const Offset(0, -100));

      expect(zoom.transformation.value.getTranslation().y, lessThan(top));
      expect(page.offset, 0);
    });

    testWidgets('pans a zoomed picture by the wheel, then hands the wheel to '
        'the page at the end', (tester) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(3)));
      final zoom = viewer(tester).zoom..toggleAt(const Offset(400, 250));
      await tester.pumpAndSettle();
      final top = zoom.transformation.value.getTranslation().y;

      await wheel(tester, _picture, const Offset(0, 5000));
      expect(zoom.transformation.value.getTranslation().y, lessThan(top));
      expect(page.offset, 0);

      await wheel(tester, _picture, const Offset(0, 100));
      expect(page.offset, 100);
    });

    testWidgets('scrolls a text file by a finger or the wheel, and hands the '
        'wheel to the page at its end', (tester) async {
      final text = List.generate(200, (i) => 'Line number $i').join('\n');
      await pumpPage(
        tester,
        () => MediaViewer(
          items: [
            MediaViewerItem.file(
              MediaViewerFile.bytes(utf8.encode(text), name: 'notes.txt'),
            ),
          ],
        ),
      );
      final list = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(MediaViewerTextPage),
              matching: find.byType(Scrollable),
            ),
          )
          .position;

      await fingerDrag(tester, _picture, const Offset(0, -100));
      expect(list.pixels, greaterThan(0));
      final dragged = list.pixels;
      await wheel(tester, _picture, const Offset(0, 50));
      expect(list.pixels, greaterThan(dragged));
      expect(page.offset, 0);

      while (list.pixels != list.maxScrollExtent) {
        list.jumpTo(list.maxScrollExtent);
        await tester.pump();
      }
      await wheel(tester, _picture, const Offset(0, 100));
      expect(page.offset, 100);
    });

    testWidgets('scrolls a long caption by the wheel, and hands the wheel to '
        'the page at its end', (tester) async {
      await pumpPage(
        tester,
        () =>
            MediaViewer(items: pictures(1, caption: 'A caption line. ' * 200)),
      );
      final caption = find.byType(MediaViewerCaption);
      final list = tester
          .state<ScrollableState>(
            find.descendant(of: caption, matching: find.byType(Scrollable)),
          )
          .position;
      final over = tester.getCenter(caption);

      await wheel(tester, over, const Offset(0, 50));
      expect(list.pixels, 50);
      expect(page.offset, 0);

      list.jumpTo(list.maxScrollExtent);
      await tester.pump();
      await wheel(tester, over, const Offset(0, 100));
      expect(page.offset, 100);
    });

    testWidgets('scrolls a strip that overflows by the wheel, and hands the '
        'wheel to the page at its end', (tester) async {
      await pumpPage(tester, () => MediaViewer(items: pictures(60)));
      page.jumpTo(100);
      await tester.pump();
      Offset over() => tester.getCenter(find.byType(MediaViewerStrip));

      await wheel(tester, over(), const Offset(0, -50));
      expect(page.offset, 50);

      await wheel(tester, over(), const Offset(0, 50));
      expect(page.offset, 50);
    });
  });

  testWidgets('a viewer drawn in a page that does not scroll is no keyboard '
      'trap', (tester) async {
    await pumpPage(
      tester,
      () => MediaViewer(items: pictures(3)),
      scrolls: false,
    );
    before.requestFocus();
    await tester.pump();

    for (var i = 0; i < 30 && !after.hasFocus; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }

    expect(after.hasFocus, isTrue, reason: 'Tab never leaves the viewer');
  });

  testWidgets('a viewer opened on a navigator inside a page keeps the wheel '
      'and the vertical drag', (tester) async {
    await pumpPage(
      tester,
      () => Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (context) => TextButton(
            onPressed: () => showMediaViewer(
              context,
              items: pictures(3),
              useRootNavigator: false,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await wheel(tester, _picture, const Offset(0, 100));
    expect(viewer(tester).index, 1);
    expect(page.offset, 0);

    await fingerDrag(tester, _picture, const Offset(0, 320));
    expect(find.byType(MediaViewer), findsNothing);
  });
}
