import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_swipe.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'viewer_route.dart';

const Size _window = Size(400, 800);
const Offset _center = Offset(200, 400);
const Duration _doubleTapGap = Duration(milliseconds: 60);

class _Host extends StatefulWidget {
  const new({
    required this.isWeb,
    required this.bubbled,
    this.overlay,
    this.wheelSteps,
  });

  final bool isWeb;
  final List<LogicalKeyboardKey> bubbled;
  final Widget? overlay;
  final List<int>? wheelSteps;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with SingleTickerProviderStateMixin {
  late final MediaViewerZoomController controller = MediaViewerZoomController(
    vsync: this,
  )..handOff = _swipe;
  final _pager = MediaViewerPagerController();
  late final _swipe = MediaViewerSwipe(
    pager: _pager,
    canPage: () => !controller.isZoomed,
    isLeavingItem: () => false,
    landOnAim: () {},
    pageBy: (step) {
      widget.wheelSteps?.add(step);
      return true;
    },
  );

  @override
  void dispose() {
    _swipe.dispose();
    _pager.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) widget.bubbled.add(event.logicalKey);
        return KeyEventResult.handled;
      },
      child: MediaViewerZoomKeys(
        controller: controller,
        isWeb: widget.isWeb,
        child: Focus(
          autofocus: true,
          child: MediaViewerSwipeArea(
            swipe: _swipe,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MediaViewerZoom(
                  controller: controller,
                  child: const ColoredBox(color: Color(0xFFCC3333)),
                ),
                ?widget.overlay,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  Future<MediaViewerZoomController> pumpZoom(
    WidgetTester tester, {
    bool isWeb = false,
    bool reduceMotion = false,
    List<LogicalKeyboardKey>? bubbled,
    Widget? overlay,
    List<int>? wheelSteps,
  }) async {
    tester.view.physicalSize = _window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en')],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.dark,
            child: child!,
          ),
        ),
        home: _Host(
          isWeb: isWeb,
          bubbled: bubbled ?? [],
          overlay: overlay,
          wheelSteps: wheelSteps,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.state<_HostState>(find.byType(_Host)).controller;
  }

  Offset translationOf(MediaViewerZoomController zoom) {
    final t = zoom.transformation.value.getTranslation();
    return Offset(t.x, t.y);
  }

  /// The point of the item that shows at [viewportPoint].
  Offset sceneAt(MediaViewerZoomController zoom, Offset viewportPoint) =>
      zoom.transformation.toScene(viewportPoint);

  Future<void> doubleTap(
    WidgetTester tester,
    Offset at, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
  }) async {
    final gesture = await tester.createGesture(kind: kind);
    await gesture.down(at);
    await gesture.up();
    await tester.pump(_doubleTapGap);
    await gesture.down(at);
    await gesture.up();
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey modifier = LogicalKeyboardKey.control,
  }) async {
    await tester.sendKeyDownEvent(modifier);
    await tester.sendKeyDownEvent(key);
    await tester.sendKeyUpEvent(key);
    await tester.sendKeyUpEvent(modifier);
  }

  Future<void> wheel(
    WidgetTester tester,
    Offset at,
    Offset delta, {
    LogicalKeyboardKey? modifier,
  }) async {
    final pointer = TestPointer(7, PointerDeviceKind.mouse);
    if (modifier != null) await tester.sendKeyDownEvent(modifier);
    await tester.sendEventToBinding(pointer.hover(at));
    await tester.sendEventToBinding(pointer.scroll(delta));
    if (modifier != null) await tester.sendKeyUpEvent(modifier);
    await tester.pump();
  }

  group('double tap to zoom', () {
    testWidgets('an item at 1x zooms to 3x about the tapped point and a '
        'second double tap returns it to 1x', (tester) async {
      final zoom = await pumpZoom(tester);
      const tapped = Offset(300, 200);

      await doubleTap(tester, tapped);
      await tester.pumpAndSettle();

      expect(zoom.scale, closeTo(3, 1e-6));
      expect(sceneAt(zoom, tapped).dx, closeTo(tapped.dx, 1e-6));
      expect(sceneAt(zoom, tapped).dy, closeTo(tapped.dy, 1e-6));

      await doubleTap(tester, const Offset(100, 100));
      await tester.pumpAndSettle();

      expect(zoom.scale, closeTo(1, 1e-6));
      expect(translationOf(zoom), Offset.zero);
    });

    testWidgets('an item at any scale other than 1x returns to 1x', (
      tester,
    ) async {
      final zoom = await pumpZoom(tester);
      zoom
        ..zoomIn()
        ..zoomIn();
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(2, 1e-6));

      await doubleTap(tester, _center);
      await tester.pumpAndSettle();

      expect(zoom.scale, closeTo(1, 1e-6));
    });

    testWidgets('a tap near an edge shifts the zoom so the item stays inside '
        'its pan bounds', (tester) async {
      final zoom = await pumpZoom(tester);

      await doubleTap(tester, const Offset(396, 796));
      await tester.pumpAndSettle();

      final shift = translationOf(zoom);
      expect(shift.dx, inInclusiveRange(_window.width * (1 - 3), 0));
      expect(shift.dy, inInclusiveRange(_window.height * (1 - 3), 0));
    });

    testWidgets('a mouse double click zooms the item as a touch one does', (
      tester,
    ) async {
      final zoom = await pumpZoom(tester);

      await doubleTap(tester, _center, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      expect(zoom.scale, closeTo(3, 1e-6));
    });

    testWidgets('under reduced motion the zoom jumps at once', (tester) async {
      final zoom = await pumpZoom(tester, reduceMotion: true);

      await doubleTap(tester, _center);
      await tester.pump();

      expect(zoom.scale, closeTo(3, 1e-6));
    });
  });

  group('pinch to zoom', () {
    Future<(TestGesture, TestGesture)> startPinch(
      WidgetTester tester,
      double gap, {
      Offset at = _center,
    }) async {
      final first = await tester.startGesture(
        at - Offset(gap / 2, 0),
        pointer: 1,
      );
      final second = await tester.startGesture(
        at + Offset(gap / 2, 0),
        pointer: 2,
      );
      return (first, second);
    }

    Future<void> spread(
      WidgetTester tester,
      (TestGesture, TestGesture) pinch,
      double gap, {
      Offset at = _center,
    }) async {
      await pinch.$1.moveTo(at - Offset(gap / 2, 0));
      await pinch.$2.moveTo(at + Offset(gap / 2, 0));
      await tester.pump();
    }

    testWidgets('the scale follows the pinch between 1x and 4x', (
      tester,
    ) async {
      final zoom = await pumpZoom(tester);
      final pinch = await startPinch(tester, 100);

      await spread(tester, pinch, 180);
      await spread(tester, pinch, 250);

      expect(zoom.scale, closeTo(2.5, 0.05));
      await pinch.$1.up();
      await pinch.$2.up();
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(2.5, 0.05));
    });

    testWidgets('past 4x the scale stretches with resistance, then eases back '
        'to 4x about the pinch centre on release', (tester) async {
      final zoom = await pumpZoom(tester);
      const pinchCentre = Offset(120, 300);
      final pinch = await startPinch(tester, 100, at: pinchCentre);

      await spread(tester, pinch, 300, at: pinchCentre);
      await spread(tester, pinch, 700, at: pinchCentre);

      expect(zoom.scale, greaterThan(4));
      expect(zoom.scale, lessThan(7));
      final focalScene = sceneAt(zoom, pinchCentre);

      await pinch.$1.up();
      await pinch.$2.up();
      await tester.pumpAndSettle();

      expect(zoom.scale, closeTo(4, 1e-6));
      expect(sceneAt(zoom, pinchCentre).dx, closeTo(focalScene.dx, 1));
      expect(sceneAt(zoom, pinchCentre).dy, closeTo(focalScene.dy, 1));
    });

    testWidgets('below 1x the scale stretches with resistance, then eases back '
        'to 1x on release', (tester) async {
      final zoom = await pumpZoom(tester);
      zoom.zoomIn();
      await tester.pumpAndSettle();
      final pinch = await startPinch(tester, 300);

      await spread(tester, pinch, 150);
      await spread(tester, pinch, 40);

      expect(zoom.scale, lessThan(1));
      expect(zoom.scale, greaterThan(0.5));

      await pinch.$1.up();
      await pinch.$2.up();
      await tester.pumpAndSettle();

      expect(zoom.scale, closeTo(1, 1e-6));
    });
  });

  group('pan a zoomed picture', () {
    testWidgets('a drag pans a zoomed item within its bounds', (tester) async {
      final zoom = await pumpZoom(tester);
      await doubleTap(tester, _center);
      await tester.pumpAndSettle();
      final before = translationOf(zoom);

      await tester.dragFrom(_center, const Offset(-100, 0));
      await tester.pumpAndSettle();
      expect(translationOf(zoom).dx, lessThan(before.dx - 50));

      await tester.dragFrom(_center, const Offset(-900, 0));
      await tester.pumpAndSettle();
      expect(translationOf(zoom).dx, closeTo(_window.width * (1 - 3), 1e-6));
    });
  });

  group('zoom by key', () {
    testWidgets('Ctrl or Cmd with plus, minus, and 0 zoom in, zoom out, and '
        'reset by 0.5x about the viewport centre', (tester) async {
      final zoom = await pumpZoom(tester);

      await press(tester, LogicalKeyboardKey.equal);
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(1.5, 1e-6));
      expect(sceneAt(zoom, _center).dx, closeTo(_center.dx, 1e-6));
      expect(sceneAt(zoom, _center).dy, closeTo(_center.dy, 1e-6));

      await press(
        tester,
        LogicalKeyboardKey.equal,
        modifier: LogicalKeyboardKey.meta,
      );
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(2, 1e-6));

      await press(tester, LogicalKeyboardKey.minus);
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(1.5, 1e-6));

      await press(tester, LogicalKeyboardKey.digit0);
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(1, 1e-6));
    });

    testWidgets(
      'on the web the keys stay the browser page zoom and the viewer takes '
      'none',
      (tester) async {
        final zoom = await pumpZoom(tester, isWeb: true);

        await press(tester, LogicalKeyboardKey.equal);
        await tester.pumpAndSettle();

        expect(zoom.scale, 1);
      },
    );

    testWidgets('a burst of zoom in presses at 4x and zoom out presses at 1x '
        'never leaves the range', (tester) async {
      final zoom = await pumpZoom(tester);
      var lowest = zoom.scale;
      var highest = zoom.scale;
      void watch() {
        lowest = lowest < zoom.scale ? lowest : zoom.scale;
        highest = highest > zoom.scale ? highest : zoom.scale;
      }

      for (var i = 0; i < 14; i++) {
        await press(tester, LogicalKeyboardKey.equal);
        await tester.pump(const Duration(milliseconds: 20));
        watch();
      }
      await tester.pumpAndSettle();
      expect(zoom.scale, closeTo(4, 1e-6));
      expect(zoom.canZoomIn, isFalse);

      for (var i = 0; i < 14; i++) {
        await press(tester, LogicalKeyboardKey.minus);
        await tester.pump(const Duration(milliseconds: 20));
        watch();
      }
      await tester.pumpAndSettle();

      expect(zoom.scale, closeTo(1, 1e-6));
      expect(zoom.canZoomOut, isFalse);
      expect(highest, lessThanOrEqualTo(4 + 1e-6));
      expect(lowest, greaterThanOrEqualTo(1 - 1e-6));
    });
  });

  group('pan by the arrow keys', () {
    testWidgets('above 1x an arrow key pans the item and keeps the viewer, '
        'and at 1x the key bubbles to the pager', (tester) async {
      final bubbled = <LogicalKeyboardKey>[];
      final zoom = await pumpZoom(tester, bubbled: bubbled);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(bubbled, [LogicalKeyboardKey.arrowRight]);
      expect(translationOf(zoom), Offset.zero);

      await doubleTap(tester, _center);
      await tester.pumpAndSettle();
      final before = translationOf(zoom);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);

      expect(bubbled, [LogicalKeyboardKey.arrowRight]);
      expect(translationOf(zoom).dx, closeTo(before.dx - 64, 1e-6));
      expect(translationOf(zoom).dy, closeTo(before.dy - 64, 1e-6));
    });
  });

  group('zoom with the wheel', () {
    testWidgets('the wheel with Ctrl or Cmd held zooms about the cursor', (
      tester,
    ) async {
      final zoom = await pumpZoom(tester);
      const cursor = Offset(300, 250);

      await wheel(
        tester,
        cursor,
        const Offset(0, -100),
        modifier: LogicalKeyboardKey.control,
      );

      expect(zoom.scale, greaterThan(1.5));
      expect(sceneAt(zoom, cursor).dx, closeTo(cursor.dx, 1e-6));
      expect(sceneAt(zoom, cursor).dy, closeTo(cursor.dy, 1e-6));

      await wheel(
        tester,
        cursor,
        const Offset(0, -1000),
        modifier: LogicalKeyboardKey.meta,
      );
      expect(zoom.scale, 4);
    });

    testWidgets('on the web the wheel with Ctrl or Cmd still zooms the '
        'viewer', (tester) async {
      final zoom = await pumpZoom(tester, isWeb: true);

      await wheel(
        tester,
        _center,
        const Offset(0, -100),
        modifier: LogicalKeyboardKey.control,
      );

      expect(zoom.scale, greaterThan(1.5));
    });

    testWidgets('the wheel with no key held steps one page at 1x and pans '
        'within the bounds above 1x', (tester) async {
      final steps = <int>[];
      final zoom = await pumpZoom(tester, wheelSteps: steps);

      await wheel(tester, _center, const Offset(0, 80));
      expect(steps, [1]);
      expect(zoom.scale, 1);
      expect(translationOf(zoom), Offset.zero);

      await doubleTap(tester, _center);
      await tester.pumpAndSettle();
      final before = translationOf(zoom);
      await wheel(tester, _center, const Offset(30, 80));

      expect(steps, [1]);
      expect(zoom.scale, closeTo(3, 1e-6));
      expect(translationOf(zoom).dx, closeTo(before.dx - 30, 1e-6));
      expect(translationOf(zoom).dy, closeTo(before.dy - 80, 1e-6));

      await wheel(tester, _center, const Offset(0, 5000));
      expect(translationOf(zoom).dy, closeTo(_window.height * (1 - 3), 1e-6));
    });

    testWidgets('over a scrolling caption or the strip that part takes the '
        'wheel and the item stays', (tester) async {
      final caption = ScrollController();
      final strip = ScrollController();
      addTearDown(caption.dispose);
      addTearDown(strip.dispose);
      final zoom = await pumpZoom(
        tester,
        overlay: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 100,
              height: 100,
              child: ListView(
                controller: caption,
                children: [
                  for (var i = 0; i < 20; i++) const SizedBox(height: 40),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 60,
              child: ListView(
                controller: strip,
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < 20; i++) const SizedBox(width: 60),
                ],
              ),
            ),
          ],
        ),
      );
      await doubleTap(tester, const Offset(200, 400));
      await tester.pumpAndSettle();
      final before = translationOf(zoom);

      await wheel(tester, const Offset(200, 150), const Offset(0, 60));
      await wheel(tester, const Offset(200, 770), const Offset(60, 0));

      expect(caption.offset, 60);
      expect(strip.offset, 60);
      expect(translationOf(zoom), before);
      expect(zoom.scale, closeTo(3, 1e-6));
    });
  });

  group('one event does one thing', () {
    testWidgets('Ctrl with a trackpad scroll leaves the zoom to the viewer, '
        'which pans', (tester) async {
      final zoom = await pumpZoom(tester);
      final pointer = TestPointer(8, PointerDeviceKind.trackpad);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendEventToBinding(pointer.hover(_center));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -100)));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await tester.pump();

      expect(zoom.scale, 1);
    });

    testWidgets('a trackpad scroll pans after a double tap', (tester) async {
      final zoom = await pumpZoom(tester);
      await doubleTap(tester, _center);
      await tester.pumpAndSettle();
      final before = translationOf(zoom);
      final pointer = TestPointer(8, PointerDeviceKind.trackpad);

      await tester.sendEventToBinding(pointer.hover(_center));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 40)));
      await tester.pump();

      expect(translationOf(zoom).dy, lessThan(before.dy));
    });

    testWidgets('a viewport that shrinks while zoomed pulls the item back '
        'inside its bounds', (tester) async {
      final zoom = await pumpZoom(tester);
      await doubleTap(tester, _center);
      await tester.pumpAndSettle();
      zoom.panBy(const Offset(-5000, -5000));
      expect(translationOf(zoom), const Offset(-800, -1600));

      tester.view.physicalSize = const Size(300, 600);
      await tester.pumpAndSettle();

      expect(translationOf(zoom).dx, closeTo(-600, 1e-6));
      expect(translationOf(zoom).dy, closeTo(-1200, 1e-6));
    });
  });

  group('one zoom for the viewer', () {
    testWidgets('the viewer returns to 1x when the item in view changes', (
      tester,
    ) async {
      tester.view.physicalSize = _window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final items = [
        const MediaViewerItem.image(BrokenPicture()),
        const MediaViewerItem.image(BrokenPicture()),
      ];
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('en')],
          builder: (context, child) => StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.dark,
            child: child!,
          ),
          onGenerateRoute: (_) => viewerRoute((_) => MediaViewer(items: items)),
        ),
      );
      await tester.pumpAndSettle();
      final viewer = tester.state<MediaViewerState>(find.byType(MediaViewer));
      viewer.zoom.zoomIn();
      await tester.pumpAndSettle();
      expect(viewer.zoom.scale, closeTo(1.5, 1e-6));

      viewer.showItem(1);
      await tester.pumpAndSettle();

      expect(viewer.zoom.scale, 1);
      expect(viewer.zoom.canZoomOut, isFalse);
    });
  });
}
