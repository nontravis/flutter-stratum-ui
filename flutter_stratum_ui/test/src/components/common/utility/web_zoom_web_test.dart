@TestOn('browser')
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSlider;
import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/drag_to_close.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/web_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/cursor_probe.dart';
import '../fakes/fake_stratum_theme.dart';

/// The ease of a web zoom with no theme above it.
final Duration _defaultEase =
    StratumAnimation.packageDefault.defaultStyle.duration!;

/// [child] in a 400 by 300 box; [reduced] asks for `disableAnimations`.
Widget _host(Widget child, {bool reduced = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: SizedBox(width: 400, height: 300, child: child)),
  ),
);

/// [_host] under the fake Stratum theme, for a child that reads it.
Widget _themedHost(Widget child, {bool reduced = false}) => themedHost(
  MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: SizedBox(width: 400, height: 300, child: child),
  ),
);

/// Two taps at [at], 100 ms apart, by a pointer of [kind].
Future<void> _doubleTap(
  WidgetTester tester,
  Offset at, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  await tester.tapAt(at, kind: kind);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tapAt(at, kind: kind);
  await tester.pumpAndSettle();
}

/// A scrolling page in a web zoom under a tap handler that runs [onTap]: a
/// 100 px high horizontal [row] at the top, a 40 px high `Press` button at
/// the left of the next 50 px that runs [onPressed], then free space.
Widget _scrollPage({
  required VoidCallback onTap,
  VoidCallback? onPressed,
  ScrollController? page,
  ScrollController? row,
}) => _host(
  GestureDetector(
    onTap: onTap,
    child: StratumWebZoom(
      child: ListView(
        controller: page,
        children: [
          SizedBox(
            height: 100,
            child: ListView(
              controller: row,
              scrollDirection: Axis.horizontal,
              children: [
                for (var index = 0; index < 20; index++)
                  SizedBox(width: 100, child: Text('$index')),
              ],
            ),
          ),
          SizedBox(
            height: 50,
            child: Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: onPressed,
                child: const SizedBox(
                  width: 80,
                  height: 40,
                  child: Text('Press'),
                ),
              ),
            ),
          ),
          const SizedBox(height: 1000),
        ],
      ),
    ),
  ),
);

/// Two taps at [at], 100 ms apart, with no settling after the second.
Future<void> _startDoubleTap(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tapAt(at);
}

Finder get _viewer => find.byType(InteractiveViewer);

Matrix4 _transform(WidgetTester tester) => tester
    .widget<Transform>(
      find.descendant(of: _viewer, matching: find.byType(Transform)).first,
    )
    .transform;

double _scale(WidgetTester tester) => _transform(tester).getMaxScaleOnAxis();

/// The point of the app under the center of the 400 by 300 viewport.
Offset _sceneCenter(WidgetTester tester) =>
    _scenePoint(tester, const Offset(200, 150));

/// The point of the app under [viewportPoint], local to the viewport.
Offset _scenePoint(WidgetTester tester, Offset viewportPoint) =>
    MatrixUtils.transformPoint(
      Matrix4.inverted(_transform(tester)),
      viewportPoint,
    );

/// Two fingers that start 80 px apart and end [factor] times as far.
Future<void> _pinch(WidgetTester tester, double factor) async {
  final center = tester.getCenter(find.byType(StratumWebZoom));
  const half = 40.0;
  final a = await tester.startGesture(
    center - const Offset(half, 0),
    pointer: 1,
  );
  final b = await tester.startGesture(
    center + const Offset(half, 0),
    pointer: 2,
  );
  await tester.pump();
  for (var step = 1; step <= 10; step++) {
    final spread = half * (1 + (factor - 1) * step / 10);
    await a.moveTo(center - Offset(spread, 0));
    await b.moveTo(center + Offset(spread, 0));
    await tester.pump();
  }
  await a.up();
  await b.up();
  await tester.pumpAndSettle();
}

/// Two fingers that start 40 px apart, centered 20 px off the top-left
/// corner of the zoom, and end [factor] times as far.
Future<void> _cornerPinch(WidgetTester tester, double factor) async {
  final origin = tester.getTopLeft(find.byType(StratumWebZoom));
  final focal = origin + const Offset(40, 30);
  final a = await tester.startGesture(focal - const Offset(20, 0), pointer: 1);
  final b = await tester.startGesture(focal + const Offset(20, 0), pointer: 2);
  await tester.pump();
  for (var step = 1; step <= 10; step++) {
    final spread = 20.0 * (1 + (factor - 1) * step / 10);
    await a.moveTo(focal - Offset(spread, 0));
    await b.moveTo(focal + Offset(spread, 0));
    await tester.pump();
  }
  await a.up();
  await b.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the web branch is one pinch zoom with the '
      'limits, clipped to its bounds', (tester) async {
    await tester.pumpWidget(
      _host(const StratumWebZoom(child: SizedBox.expand())),
    );

    final viewer = tester.widget<InteractiveViewer>(_viewer);
    expect(viewer.minScale, 1.0);
    expect(viewer.maxScale, 2.5);
    expect(viewer.clipBehavior, Clip.hardEdge);
  });

  testWidgets('a pinch out zooms in up to 2.5', (tester) async {
    await tester.pumpWidget(
      _host(const StratumWebZoom(child: SizedBox.expand())),
    );

    await _pinch(tester, 5);
    expect(_scale(tester), closeTo(2.5, 0.01));

    await _pinch(tester, 2);
    expect(_scale(tester), closeTo(2.5, 0.01));
  });

  testWidgets('a maximum of 4 zooms in up to 4', (tester) async {
    await tester.pumpWidget(
      _host(const StratumWebZoom(maxScale: 4, child: SizedBox.expand())),
    );

    await _pinch(tester, 6);

    expect(_scale(tester), closeTo(4, 0.01));
  });

  testWidgets('a pinch in at the default minimum '
      'keeps the app at its own size', (tester) async {
    await tester.pumpWidget(
      _host(const StratumWebZoom(child: SizedBox.expand())),
    );

    await _pinch(tester, 0.5);

    expect(_scale(tester), 1.0);
  });

  testWidgets('a pan moves the view across the zoomed app', (tester) async {
    await tester.pumpWidget(
      _host(const StratumWebZoom(child: SizedBox.expand())),
    );
    await _pinch(tester, 2);
    final before = _transform(tester).getTranslation();

    await tester.drag(find.byType(StratumWebZoom), const Offset(-60, -40));
    await tester.pumpAndSettle();

    expect(_transform(tester).getTranslation(), isNot(before));
  });

  testWidgets('a one-finger pan over free space follows the finger from its '
      'first move', (tester) async {
    await tester.pumpWidget(
      _host(const StratumWebZoom(child: SizedBox.expand())),
    );
    await _pinch(tester, 2);
    final before = _transform(tester).getTranslation();

    final finger = await tester.startGesture(
      tester.getCenter(find.byType(StratumWebZoom)),
    );
    for (var step = 0; step < 5; step++) {
      await finger.moveBy(const Offset(-10, 0));
      await tester.pump();
    }

    final moved = _transform(tester).getTranslation() - before;
    expect(moved.x, closeTo(-50, 0.5));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a touch on free space stops a pan fling', (tester) async {
    await tester.pumpWidget(
      _host(const StratumWebZoom(child: SizedBox.expand())),
    );
    await _pinch(tester, 2);
    final center = tester.getCenter(find.byType(StratumWebZoom));
    await tester.flingFrom(center, const Offset(-60, 0), 600);
    await tester.pump(const Duration(milliseconds: 16));
    final flying = _transform(tester).getTranslation();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_transform(tester).getTranslation(), isNot(flying));

    final finger = await tester.startGesture(center);
    await tester.pump();
    final stopped = _transform(tester).getTranslation();
    await tester.pump(const Duration(milliseconds: 100));

    expect(_transform(tester).getTranslation(), stopped);
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a browser trackpad pinch zooms in', (tester) async {
    await tester.pumpWidget(
      _host(const StratumWebZoom(child: SizedBox.expand())),
    );

    await tester.sendEventToBinding(
      PointerScaleEvent(
        position: tester.getCenter(find.byType(StratumWebZoom)),
        kind: PointerDeviceKind.trackpad,
        scale: 1.5,
      ),
    );
    await tester.pump();

    expect(_scale(tester), closeTo(1.5, 0.01));
  });

  test('a maximum below the minimum asserts on the web too', () {
    for (final (min, max) in [(2.0, 1.0)]) {
      expect(
        () => StratumWebZoom(
          minScale: min,
          maxScale: max,
          child: const SizedBox(),
        ),
        throwsAssertionError,
      );
    }
  });

  group('new scale limits', () {
    Widget zoom({double minScale = 1, double maxScale = 2.5}) => StratumWebZoom(
      minScale: minScale,
      maxScale: maxScale,
      child: const SizedBox.expand(),
    );

    testWidgets('a maximum lowered below the zoom '
        'eases it back to the maximum, its center fixed', (tester) async {
      await tester.pumpWidget(_host(zoom()));
      await _pinch(tester, 2);
      final zoomed = _scale(tester);
      final center = _sceneCenter(tester);
      expect(zoomed, greaterThan(1.8));

      await tester.pumpWidget(_host(zoom(maxScale: 1.5)));
      await tester.pump(const Duration(milliseconds: 60));
      expect(_scale(tester), inExclusiveRange(1.5, zoomed));
      expect(_sceneCenter(tester), offsetMoreOrLessEquals(center));

      await tester.pumpAndSettle();
      expect(_scale(tester), 1.5);
      expect(_sceneCenter(tester), offsetMoreOrLessEquals(center));
    });

    testWidgets('a minimum raised above the zoom eases it up '
        'to the minimum, its center fixed', (tester) async {
      await tester.pumpWidget(_host(zoom()));
      final center = _sceneCenter(tester);

      await tester.pumpWidget(_host(zoom(minScale: 1.8)));
      await tester.pump(const Duration(milliseconds: 60));
      expect(_scale(tester), inExclusiveRange(1, 1.8));

      await tester.pumpAndSettle();
      expect(_scale(tester), 1.8);
      expect(_sceneCenter(tester), offsetMoreOrLessEquals(center));
    });

    testWidgets('under reduced motion the zoom jumps to the '
        'new limit', (tester) async {
      await tester.pumpWidget(_host(zoom(), reduced: true));
      await _pinch(tester, 2);
      final center = _sceneCenter(tester);

      await tester.pumpWidget(_host(zoom(maxScale: 1.5), reduced: true));

      expect(tester.hasRunningAnimations, isFalse);
      expect(_scale(tester), 1.5);
      expect(_sceneCenter(tester), offsetMoreOrLessEquals(center));
    });

    testWidgets('limits widened around the zoom leave it '
        'alone', (tester) async {
      await tester.pumpWidget(_host(zoom()));
      await _pinch(tester, 2);
      final zoomed = _scale(tester);

      await tester.pumpWidget(_host(zoom(minScale: 0.5, maxScale: 4)));

      expect(tester.hasRunningAnimations, isFalse);
      expect(_scale(tester), zoomed);
    });

    testWidgets('a maximum lowered past a corner zoom leaves no blank '
        'strip', (tester) async {
      await tester.pumpWidget(_host(zoom()));
      await _cornerPinch(tester, 2);

      await tester.pumpWidget(_host(zoom(maxScale: 1.5)));
      await tester.pumpAndSettle();

      final translation = _transform(tester).getTranslation();
      expect(_scale(tester), 1.5);
      expect(translation.x, inInclusiveRange(400 * (1 - 1.5), 0.0));
      expect(translation.y, inInclusiveRange(300 * (1 - 1.5), 0.0));
    });

    testWidgets('a pinch mid-ease shows its own scale, '
        'not the stale eased one', (tester) async {
      await tester.pumpWidget(_host(zoom()));
      await _pinch(tester, 2);

      await tester.pumpWidget(_host(zoom(maxScale: 1.5)));
      await tester.pump(const Duration(milliseconds: 20));
      expect(tester.hasRunningAnimations, isTrue);
      final start = _scale(tester);

      final center = tester.getCenter(find.byType(StratumWebZoom));
      const half = 40.0;
      final a = await tester.startGesture(
        center - const Offset(half, 0),
        pointer: 1,
      );
      final b = await tester.startGesture(
        center + const Offset(half, 0),
        pointer: 2,
      );
      await tester.pump();
      await a.moveTo(center - const Offset(half * 1.2, 0));
      await b.moveTo(center + const Offset(half * 1.2, 0));
      await tester.pump();

      expect(tester.hasRunningAnimations, isFalse);
      expect(_scale(tester), closeTo(clampDouble(start * 1.2, 1, 1.5), 0.01));

      await a.up();
      await b.up();
      await tester.pumpAndSettle();
      expect(_scale(tester), 1.5);
    });

    testWidgets('a rebuild with unchanged limits does not '
        'restart the ease', (tester) async {
      await tester.pumpWidget(_host(zoom()));
      await _pinch(tester, 2);

      await tester.pumpWidget(_host(zoom(maxScale: 1.5)));
      await tester.pump(const Duration(milliseconds: 30));
      final mid = _scale(tester);

      await tester.pumpWidget(_host(zoom(maxScale: 1.5)));
      await tester.pump(const Duration(milliseconds: 30));

      expect(_scale(tester), lessThan(mid));

      await tester.pumpAndSettle();
      expect(_scale(tester), 1.5);
    });

    testWidgets('a dispose mid-ease leaves no ticker and no '
        'exception', (tester) async {
      await tester.pumpWidget(_host(zoom()));
      await _pinch(tester, 2);

      await tester.pumpWidget(_host(zoom(maxScale: 1.5)));
      await tester.pump(const Duration(milliseconds: 30));

      await tester.pumpWidget(const SizedBox());

      expect(tester.takeException(), isNull);
    });

    testWidgets('a wheel notch mid-ease leaves the ease '
        'running on schedule', (tester) async {
      await tester.pumpWidget(_host(zoom()));
      await _pinch(tester, 2);
      final zoomed = _scale(tester);

      await tester.pumpWidget(_host(zoom(maxScale: 1.5)));
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(
        pointer.hover(tester.getCenter(find.byType(StratumWebZoom))),
      );
      for (var notch = 0; notch < 3; notch++) {
        await tester.sendEventToBinding(pointer.scroll(const Offset(0, -1)));
        await tester.pump(const Duration(milliseconds: 20));
      }

      // What an uninterrupted ease would show at the same 60 ms, so a
      // crawl (each notch restarting the curve at 0) reads far below it.
      final progress =
          const Duration(milliseconds: 60).inMicroseconds /
          _defaultEase.inMicroseconds;
      final expected =
          zoomed + (1.5 - zoomed) * Curves.easeInOutSine.transform(progress);
      expect(_scale(tester), closeTo(expected, 0.03));

      await tester.pumpAndSettle();
      expect(_scale(tester), 1.5);
    });
  });

  group('the mouse wheel', () {
    Future<void> wheel(
      WidgetTester tester,
      Offset delta, {
      PointerDeviceKind kind = PointerDeviceKind.mouse,
    }) async {
      final pointer = TestPointer(1, kind);
      await tester.sendEventToBinding(
        pointer.hover(tester.getCenter(find.byType(StratumWebZoom))),
      );
      await tester.sendEventToBinding(pointer.scroll(delta));
      await tester.pump();
    }

    Widget list(ScrollController controller) => _host(
      StratumWebZoom(
        child: ListView.builder(
          controller: controller,
          itemExtent: 50,
          itemCount: 100,
          itemBuilder: (_, index) => Text('$index'),
        ),
      ),
    );

    testWidgets('the wheel '
        'scrolls a list and the scale stays', (tester) async {
      final controller = ScrollController(initialScrollOffset: 100);
      addTearDown(controller.dispose);
      await tester.pumpWidget(list(controller));

      await wheel(tester, const Offset(0, -20));

      expect(_scale(tester), 1.0);
      expect(controller.offset, lessThan(100));
    });

    testWidgets('the wheel over content that does not scroll '
        'leaves the scale', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );

      await wheel(tester, const Offset(0, -20));

      expect(_scale(tester), 1.0);
    });

    testWidgets('zoomed in, the wheel scrolls the list and '
        'the scale stays', (tester) async {
      final controller = ScrollController(initialScrollOffset: 100);
      addTearDown(controller.dispose);
      await tester.pumpWidget(list(controller));
      await _pinch(tester, 2);
      final zoomed = _scale(tester);
      final offset = controller.offset;
      expect(zoomed, greaterThan(1.2));

      await wheel(tester, const Offset(0, 20));

      expect(_scale(tester), zoomed);
      expect(controller.offset, greaterThan(offset));
    });

    testWidgets('a wheel over a list already at its end leaves the scale', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(list(controller));

      await wheel(tester, const Offset(0, -20));

      expect(_scale(tester), 1.0);
      expect(controller.offset, 0);
    });

    testWidgets('a trackpad two-finger scroll over a zoomed app leaves the '
        'scale', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      await _pinch(tester, 2);
      final zoomed = _scale(tester);

      await wheel(
        tester,
        const Offset(0, 20),
        kind: PointerDeviceKind.trackpad,
      );

      expect(_scale(tester), zoomed);
    });
  });

  group('the double tap', () {
    testWidgets('pointer and drag: a double tap on free space zooms in about '
        'the tapped point', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      final origin = tester.getTopLeft(find.byType(StratumWebZoom));

      await _doubleTap(tester, origin + const Offset(100, 75));

      expect(_scale(tester), closeTo(2, 0.01));
      final scenePoint = MatrixUtils.transformPoint(
        Matrix4.inverted(_transform(tester)),
        const Offset(100, 75),
      );
      expect(scenePoint.dx, closeTo(100, 0.5));
      expect(scenePoint.dy, closeTo(75, 0.5));
    });

    testWidgets('a second tap that drifts fast under the touch slop still '
        'zooms in about the tapped point', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      final origin = tester.getTopLeft(find.byType(StratumWebZoom));
      const tapped = Offset(100, 75);
      await tester.tapAt(origin + tapped);
      await tester.pump(const Duration(milliseconds: 100));

      const start = Duration(seconds: 1);
      const step = Duration(milliseconds: 8);
      final finger = await tester.createGesture();
      await finger.down(origin + tapped, timeStamp: start);
      for (var moves = 1; moves <= 3; moves++) {
        await finger.moveBy(
          const Offset(2, 0),
          timeStamp: start + step * moves,
        );
      }
      await finger.up(timeStamp: start + step * 4);
      await tester.pumpAndSettle();

      expect(_scale(tester), closeTo(2, 0.01));
      final scenePoint = MatrixUtils.transformPoint(
        Matrix4.inverted(_transform(tester)),
        tapped,
      );
      expect(scenePoint.dx, closeTo(100, 0.5));
      expect(scenePoint.dy, closeTo(75, 0.5));
    });

    testWidgets('a double tap on a pressable surface presses it twice and '
        'leaves the scale', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _themedHost(
          StratumWebZoom(
            child: StratumInkWell(
              onTap: () => count++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      await _doubleTap(tester, tester.getCenter(find.byType(StratumInkWell)));

      expect(count, 2);
      expect(_scale(tester), 1.0);
    });

    testWidgets('a double tap on a gesture detector tap target leaves the '
        'scale', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _host(
          StratumWebZoom(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => count++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      await _doubleTap(tester, tester.getCenter(find.byType(StratumWebZoom)));

      expect(count, 2);
      expect(_scale(tester), 1.0);
    });

    testWidgets('a double tap on a double-tap target runs it once and leaves '
        'the scale', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _host(
          StratumWebZoom(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onDoubleTap: () => count++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      await _doubleTap(tester, tester.getCenter(find.byType(StratumWebZoom)));

      expect(count, 1);
      expect(_scale(tester), 1.0);
    });

    testWidgets('a double tap on a text field focuses it and leaves the '
        'scale', (tester) async {
      final field = FocusNode();
      addTearDown(field.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: Center(
              child: SizedBox(
                width: 400,
                height: 300,
                child: StratumWebZoom(
                  child: Center(
                    child: SizedBox(
                      width: 200,
                      child: TextField(focusNode: field),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await _doubleTap(tester, tester.getCenter(find.byType(TextField)));

      expect(field.hasFocus, isTrue);
      expect(_scale(tester), 1.0);
    });

    testWidgets('a double tap over a scrolling list zooms in', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumWebZoom(
            child: ListView.builder(
              itemExtent: 50,
              itemCount: 100,
              itemBuilder: (_, index) => Text('$index'),
            ),
          ),
        ),
      );

      await _doubleTap(tester, tester.getCenter(find.byType(StratumWebZoom)));

      expect(_scale(tester), closeTo(2, 0.01));
    });

    testWidgets('a second double tap returns to the minimum', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      final origin = tester.getTopLeft(find.byType(StratumWebZoom));

      await _doubleTap(tester, origin + const Offset(100, 75));
      expect(_scale(tester), closeTo(2, 0.01));
      await _doubleTap(tester, origin + const Offset(100, 75));

      expect(_scale(tester), closeTo(1, 0.01));
      final translation = _transform(tester).getTranslation();
      expect(translation.x, closeTo(0, 0.5));
      expect(translation.y, closeTo(0, 0.5));
    });

    testWidgets('after a pinch, a double tap returns to the minimum', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      await _pinch(tester, 2);
      expect(_scale(tester), greaterThan(1.5));

      await _doubleTap(tester, tester.getCenter(find.byType(StratumWebZoom)));

      expect(_scale(tester), closeTo(1, 0.01));
    });

    testWidgets('zoomed in over a list, a double tap returns to the '
        'minimum', (tester) async {
      final list = ScrollController();
      addTearDown(list.dispose);
      await tester.pumpWidget(
        _host(
          StratumWebZoom(
            child: ListView.builder(
              controller: list,
              itemExtent: 50,
              itemCount: 100,
              itemBuilder: (_, index) => Text('$index'),
            ),
          ),
        ),
      );
      await _pinch(tester, 2);
      expect(_scale(tester), greaterThan(1.2));

      await _doubleTap(tester, tester.getCenter(find.byType(StratumWebZoom)));

      expect(_scale(tester), closeTo(1, 0.01));
      expect(list.offset, 0);
    });

    testWidgets('with equal limits a double tap leaves the scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumWebZoom(
            minScale: 1,
            maxScale: 1,
            child: SizedBox.expand(),
          ),
        ),
      );

      await _startDoubleTap(
        tester,
        tester.getCenter(find.byType(StratumWebZoom)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));

      expect(tester.hasRunningAnimations, isFalse);
      expect(_scale(tester), 1.0);
    });

    testWidgets('a double tap eases to its scale over the default '
        'motion', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );

      await _startDoubleTap(
        tester,
        tester.getCenter(find.byType(StratumWebZoom)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));

      expect(tester.hasRunningAnimations, isTrue);
      expect(_scale(tester), inExclusiveRange(1, 2));

      await tester.pumpAndSettle();
      expect(_scale(tester), 2.0);
    });

    testWidgets('reduced motion: a double tap jumps to its scale at once, '
        'about the tapped point', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand()), reduced: true),
      );
      const tapped = Offset(100, 75);

      await _startDoubleTap(
        tester,
        tester.getTopLeft(find.byType(StratumWebZoom)) + tapped,
      );
      await tester.pump();

      expect(tester.hasRunningAnimations, isFalse);
      expect(_scale(tester), 2.0);
      expect(_scenePoint(tester, tapped), offsetMoreOrLessEquals(tapped));
    });

    testWidgets('reduced motion: under the platform setting a double tap '
        'jumps at once, about the tapped point', (tester) async {
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      const tapped = Offset(100, 75);

      await _startDoubleTap(
        tester,
        tester.getTopLeft(find.byType(StratumWebZoom)) + tapped,
      );
      await tester.pump();

      expect(tester.hasRunningAnimations, isFalse);
      expect(_scale(tester), 2.0);
      expect(_scenePoint(tester, tapped), offsetMoreOrLessEquals(tapped));
    });

    testWidgets('a pinch mid double-tap ease shows its own scale, not the '
        'stale eased one', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      await _startDoubleTap(
        tester,
        tester.getCenter(find.byType(StratumWebZoom)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      expect(tester.hasRunningAnimations, isTrue);
      final start = _scale(tester);

      final center = tester.getCenter(find.byType(StratumWebZoom));
      const half = 40.0;
      final a = await tester.startGesture(
        center - const Offset(half, 0),
        pointer: 1,
      );
      final b = await tester.startGesture(
        center + const Offset(half, 0),
        pointer: 2,
      );
      await tester.pump();
      await a.moveTo(center - const Offset(half * 1.2, 0));
      await b.moveTo(center + const Offset(half * 1.2, 0));
      await tester.pump();

      expect(tester.hasRunningAnimations, isFalse);
      expect(_scale(tester), closeTo(clampDouble(start * 1.2, 1, 2.5), 0.01));

      await a.up();
      await b.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a double tap mid-ease continues from the scale '
        'shown', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      await _pinch(tester, 2);
      await tester.pumpWidget(
        _host(const StratumWebZoom(maxScale: 1.5, child: SizedBox.expand())),
      );
      await tester.pump(_defaultEase ~/ 2);
      final shown = _scale(tester);
      expect(shown, inExclusiveRange(1.55, 1.95));
      final at = tester.getCenter(find.byType(StratumWebZoom));

      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 16));

      expect(_scale(tester), lessThanOrEqualTo(shown));
      expect(_scale(tester), greaterThan(shown - 0.05));

      await tester.pumpAndSettle();
      expect(_scale(tester), 1.0);
    });

    for (final (maxScale, settled) in [(3.0, 2.0), (1.5, 1.5)]) {
      testWidgets('a maximum of $maxScale mid double-tap ease lets it run on '
          'to $settled', (tester) async {
        Widget zoom(double maxScale) => _host(
          StratumWebZoom(maxScale: maxScale, child: const SizedBox.expand()),
        );
        await tester.pumpWidget(zoom(2.5));
        await _startDoubleTap(
          tester,
          tester.getCenter(find.byType(StratumWebZoom)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));

        await tester.pumpWidget(zoom(maxScale));
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.hasRunningAnimations, isTrue);

        await tester.pumpAndSettle();
        expect(_scale(tester), closeTo(settled, 1e-9));
      });
    }

    testWidgets('a double tap mid double-tap ease returns to the '
        'minimum', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      final at = tester.getCenter(find.byType(StratumWebZoom));
      await _startDoubleTap(tester, at);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      expect(_scale(tester), inExclusiveRange(1, 2));

      await _doubleTap(tester, at);

      expect(_scale(tester), 1.0);
    });

    testWidgets('a dispose mid double-tap ease leaves no ticker and no '
        'exception', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      await _startDoubleTap(
        tester,
        tester.getCenter(find.byType(StratumWebZoom)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));

      await tester.pumpWidget(const SizedBox());

      expect(tester.takeException(), isNull);
    });

    testWidgets('a raised minimum zooms out to that minimum about the tapped '
        'point', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumWebZoom(
            minScale: 1.2,
            maxScale: 3,
            child: SizedBox.expand(),
          ),
        ),
      );
      final origin = tester.getTopLeft(find.byType(StratumWebZoom));
      const tapped = Offset(100, 75);

      await _doubleTap(tester, origin + tapped);
      expect(_scale(tester), closeTo(2.4, 0.01));
      await _doubleTap(tester, origin + tapped);

      expect(_scale(tester), closeTo(1.2, 0.01));
      final scenePoint = MatrixUtils.transformPoint(
        Matrix4.inverted(_transform(tester)),
        tapped,
      );
      expect(scenePoint.dx, closeTo(100, 0.5));
      expect(scenePoint.dy, closeTo(75, 0.5));
    });

    for (final isButtonFirst in [true, false]) {
      final order = isButtonFirst ? 'the button first' : 'the free space first';
      testWidgets('a double tap split across a button and free space leaves '
          'the scale, $order', (tester) async {
        var count = 0;
        await tester.pumpWidget(
          _themedHost(
            StratumWebZoom(
              child: Center(
                child: StratumInkWell(
                  onTap: () => count++,
                  child: const SizedBox.square(dimension: 40),
                ),
              ),
            ),
          ),
        );
        final button = tester.getCenter(find.byType(StratumInkWell));
        final beside = button + const Offset(30, 0);

        await tester.tapAt(isButtonFirst ? button : beside);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tapAt(isButtonFirst ? beside : button);
        await tester.pumpAndSettle();

        expect(count, 1);
        expect(_scale(tester), 1.0);
      });
    }

    testWidgets('a double tap on free space inside a scrolling page zooms '
        'in', (tester) async {
      await tester.pumpWidget(
        _host(
          ListView(
            children: const [
              SizedBox(
                height: 300,
                child: StratumWebZoom(child: SizedBox.expand()),
              ),
              SizedBox(height: 300),
            ],
          ),
        ),
      );
      final origin = tester.getTopLeft(find.byType(StratumWebZoom));

      await _doubleTap(tester, origin + const Offset(100, 75));

      expect(_scale(tester), closeTo(2, 0.01));
    });

    testWidgets('over a gesture detector with no touch callback a double tap '
        'zooms in and a pan starts past the touch slop', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumWebZoom(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onSecondaryTap: () {},
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      final center = tester.getCenter(find.byType(StratumWebZoom));
      await _doubleTap(tester, center);
      expect(_scale(tester), closeTo(2, 0.01));
      final before = _transform(tester).getTranslation();

      const step = 10.0;
      final finger = await tester.startGesture(center);
      for (var moves = 0; moves < 5; moves++) {
        await finger.moveBy(const Offset(-step, 0));
        await tester.pump();
      }

      // The moves up to the first one past the touch slop never pan.
      final lost = (kTouchSlop / step).ceil() * step;
      final moved = _transform(tester).getTranslation() - before;
      expect(moved.x, closeTo(-(5 * step - lost), 0.5));
      await finger.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a tap on free space still reaches a tap handler around the '
        'zoom', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _host(
          GestureDetector(
            onTap: () => count++,
            child: const StratumWebZoom(child: SizedBox.expand()),
          ),
        ),
      );

      await tester.tap(find.byType(StratumWebZoom));
      await tester.pumpAndSettle();

      expect(count, 1);
    });

    testWidgets('a double tap on free space under a tap handler around the '
        'zoom zooms in', (tester) async {
      await tester.pumpWidget(
        _host(
          GestureDetector(
            onTap: () {},
            child: const StratumWebZoom(child: SizedBox.expand()),
          ),
        ),
      );

      await _doubleTap(tester, tester.getCenter(find.byType(StratumWebZoom)));

      expect(_scale(tester), closeTo(2, 0.01));
    });

    testWidgets('a double tap on free space under a selection area around the '
        'zoom zooms in', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SelectionArea(
            child: Center(
              child: SizedBox(
                width: 400,
                height: 300,
                child: StratumWebZoom(child: SizedBox.expand()),
              ),
            ),
          ),
        ),
      );

      await _doubleTap(tester, tester.getCenter(find.byType(StratumWebZoom)));

      expect(_scale(tester), closeTo(2, 0.01));
    });

    const spots = {
      'page': Offset(200, 250),
      'horizontal list': Offset(200, 50),
    };
    for (final MapEntry(key: name, value: spot) in spots.entries) {
      testWidgets(
        'a double tap on free space of a scrolling $name under a tap '
        'handler around the zoom zooms in, and the handler gets each tap',
        (tester) async {
          var taps = 0;
          await tester.pumpWidget(_scrollPage(onTap: () => taps++));
          final origin = tester.getTopLeft(find.byType(StratumWebZoom));

          await _doubleTap(tester, origin + spot);

          expect(_scale(tester), closeTo(2, 0.01));
          expect(taps, 2);
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.android,
          TargetPlatform.macOS,
        }),
      );
    }

    testWidgets('a double tap on a button in a scrolling page under a tap '
        'handler around the zoom presses it twice and leaves the scale', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _scrollPage(onTap: () {}, onPressed: () => presses++),
      );

      await _doubleTap(tester, tester.getCenter(find.text('Press')));

      expect(presses, 2);
      expect(_scale(tester), 1.0);
    });

    testWidgets(
      'a double tap on the shown scrollbar of a scrolling page under a tap '
      'handler around the zoom leaves the scale',
      (tester) async {
        final page = ScrollController();
        addTearDown(page.dispose);
        await tester.pumpWidget(_scrollPage(onTap: () {}, page: page));
        page.jumpTo(100);
        await tester.pump(const Duration(milliseconds: 300));
        final origin = tester.getTopLeft(find.byType(StratumWebZoom));

        await _doubleTap(tester, origin + const Offset(397, 150));

        expect(_scale(tester), 1.0);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('under a tap handler around the zoom, a vertical drag scrolls '
        'the page and a horizontal drag scrolls the list in it', (
      tester,
    ) async {
      final page = ScrollController();
      final row = ScrollController();
      addTearDown(page.dispose);
      addTearDown(row.dispose);
      await tester.pumpWidget(_scrollPage(onTap: () {}, page: page, row: row));
      final origin = tester.getTopLeft(find.byType(StratumWebZoom));

      await tester.dragFrom(
        origin + const Offset(200, 50),
        const Offset(-120, 0),
      );
      await tester.pumpAndSettle();
      await tester.dragFrom(
        origin + const Offset(200, 250),
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();

      expect(page.offset, greaterThan(0));
      expect(row.offset, greaterThan(0));
    });

    for (final isCupertino in [false, true]) {
      final name = isCupertino ? 'Cupertino slider' : 'slider';
      testWidgets('a double tap on the thumb of a $name in the child leaves '
          'the scale', (tester) async {
        void onChanged(double _) {}
        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              child: Center(
                child: SizedBox(
                  width: 400,
                  height: 300,
                  child: StratumWebZoom(
                    child: Center(
                      child: SizedBox(
                        width: 300,
                        child: isCupertino
                            ? CupertinoSlider(value: 0.5, onChanged: onChanged)
                            : Slider(value: 0.5, onChanged: onChanged),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await _doubleTap(
          tester,
          tester.getCenter(find.byType(isCupertino ? CupertinoSlider : Slider)),
        );

        expect(_scale(tester), 1.0);
      });
    }

    testWidgets('a double tap on a web zoom nested in another zooms only the '
        'inner one', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumWebZoom(
            child: Center(
              child: SizedBox(
                width: 200,
                height: 150,
                child: StratumWebZoom(child: SizedBox.expand()),
              ),
            ),
          ),
        ),
      );
      double scaleOf(int viewer) => tester
          .widget<Transform>(
            find
                .descendant(
                  of: _viewer.at(viewer),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .transform
          .getMaxScaleOnAxis();

      await _doubleTap(
        tester,
        tester.getCenter(find.byType(StratumWebZoom).last),
      );

      expect(scaleOf(0), 1.0);
      expect(scaleOf(1), closeTo(2, 0.01));
    });

    testWidgets('a single tap reaches a pressable surface with no added '
        'delay', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _themedHost(
          StratumWebZoom(
            child: StratumInkWell(
              onTap: () => count++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(StratumInkWell));
      await tester.pump();

      expect(count, 1);
    });

    testWidgets('a mouse double click leaves the scale and reaches the child '
        'twice', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        _themedHost(
          StratumWebZoom(
            child: StratumInkWell(
              onTap: () => count++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      final center = tester.getCenter(find.byType(StratumWebZoom));

      await _doubleTap(tester, center, kind: PointerDeviceKind.mouse);
      expect(count, 2);
      expect(_scale(tester), 1.0);

      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      await _doubleTap(tester, center, kind: PointerDeviceKind.mouse);
      expect(_scale(tester), 1.0);
    });

    testWidgets('a stylus double tap on free space zooms in', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );

      await _doubleTap(
        tester,
        tester.getCenter(find.byType(StratumWebZoom)),
        kind: PointerDeviceKind.stylus,
      );

      expect(_scale(tester), closeTo(2, 0.01));
    });

    testWidgets('a maximum below twice the minimum zooms to the '
        'maximum', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(maxScale: 1.5, child: SizedBox.expand())),
      );

      await _doubleTap(tester, tester.getCenter(find.byType(StratumWebZoom)));

      expect(_scale(tester), closeTo(1.5, 0.01));
    });

    testWidgets('target size: a double tap near a corner of the zoom zooms '
        'in', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      final origin = tester.getTopLeft(find.byType(StratumWebZoom));

      await _doubleTap(tester, origin + const Offset(4, 4));

      final translation = _transform(tester).getTranslation();
      expect(_scale(tester), closeTo(2, 0.01));
      expect(translation.x, inInclusiveRange(-400.0, 0.0));
      expect(translation.y, inInclusiveRange(-300.0, 0.0));
    });

    testWidgets('a second finger between the taps cancels the double '
        'tap', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      final at = tester.getCenter(find.byType(StratumWebZoom));

      await tester.tapAt(at, pointer: 1);
      await tester.pump(const Duration(milliseconds: 40));
      final a = await tester.startGesture(at, pointer: 2);
      final b = await tester.startGesture(at + const Offset(20, 0), pointer: 3);
      await tester.pump(const Duration(milliseconds: 20));
      await a.up();
      await b.up();
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(at, pointer: 4);
      await tester.pumpAndSettle();

      expect(_scale(tester), 1.0);
    });

    testWidgets('a drag then a tap is no double tap', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      final at = tester.getCenter(find.byType(StratumWebZoom));

      final drag = await tester.startGesture(at);
      await drag.moveBy(const Offset(kTouchSlop * 2, 0));
      await drag.up();
      await tester.tapAt(at);
      await tester.pumpAndSettle();

      expect(_scale(tester), 1.0);
    });

    testWidgets('two taps farther apart than the double-tap slop do not '
        'zoom', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      final origin = tester.getTopLeft(find.byType(StratumWebZoom));
      const first = Offset(100, 150);

      await tester.tapAt(origin + first);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(origin + first + const Offset(kDoubleTapSlop + 10, 0));
      await tester.pumpAndSettle();

      expect(_scale(tester), 1.0);
    });

    testWidgets('two taps slower than the double-tap timeout do not '
        'zoom', (tester) async {
      await tester.pumpWidget(
        _host(const StratumWebZoom(child: SizedBox.expand())),
      );
      final at = tester.getCenter(find.byType(StratumWebZoom));

      await tester.tapAt(at);
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 50));
      await tester.tapAt(at);
      await tester.pumpAndSettle();

      expect(_scale(tester), 1.0);
    });
  });

  group('the browser keys', () {
    for (final modifier in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      for (final key in [
        LogicalKeyboardKey.equal,
        LogicalKeyboardKey.minus,
        LogicalKeyboardKey.digit0,
      ]) {
        testWidgets('keyboard and focus: ${modifier.keyLabel} + '
            '${key.keyLabel} is left to the browser', (tester) async {
          final node = FocusNode();
          addTearDown(node.dispose);
          await tester.pumpWidget(
            _themedHost(
              StratumWebZoom(
                child: StratumInkWell(
                  focusNode: node,
                  onTap: () {},
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          );
          node.requestFocus();
          await tester.pump();

          await tester.sendKeyDownEvent(modifier);
          final handled = await tester.sendKeyEvent(key);
          await tester.sendKeyUpEvent(modifier);
          await tester.pumpAndSettle();

          expect(handled, isFalse);
          expect(_scale(tester), 1.0);
        });
      }
    }

    testWidgets('keyboard and focus: Tab goes straight to the child with no '
        'stop of its own', (tester) async {
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await tester.pumpWidget(
        _themedHost(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: Focus(
                autofocus: true,
                child: StratumWebZoom(
                  child: Column(
                    children: [
                      StratumInkWell(
                        focusNode: first,
                        onTap: () {},
                        child: const SizedBox(width: 40, height: 40),
                      ),
                      StratumInkWell(
                        focusNode: second,
                        onTap: () {},
                        child: const SizedBox(width: 40, height: 40),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(first.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(second.hasFocus, isTrue);
    });

    testWidgets('screen reader: the child reads unchanged under the '
        'zoom', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        final child = Semantics(label: 'map', child: const SizedBox.expand());
        await tester.pumpWidget(_themedHost(child));
        final bare = tester.getSemantics(find.bySemanticsLabel('map'));
        expect(bare, matchesSemantics(label: 'map'));

        await tester.pumpWidget(_themedHost(StratumWebZoom(child: child)));

        expect(
          tester.getSemantics(find.bySemanticsLabel('map')),
          matchesSemantics(label: 'map'),
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('it draws no control of its own', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _themedHost(const StratumWebZoom(child: SizedBox.expand())),
        );
        final zoom = find.byType(StratumWebZoom);

        expect(
          find.descendant(of: zoom, matching: find.byType(StratumInkWell)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: zoom,
            matching: find.byWidgetPredicate(
              (widget) => widget is Focus && widget.canRequestFocus,
            ),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: zoom,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Semantics && widget.properties.button == true,
            ),
          ),
          findsNothing,
        );
      } finally {
        handle.dispose();
      }
    });
  });

  testWidgets('a mouse drag that leans pulls a page that a drag closes', (
    tester,
  ) async {
    const ground = ValueKey('ground');
    await tester.pumpWidget(
      _themedHost(
        const StratumWebZoom(
          child: DragToClose(
            child: ColoredBox(
              key: ground,
              color: Color(0xFF00FF00),
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    final rest = tester.getTopLeft(find.byKey(ground)).dy;

    final mouse = await tester.startGesture(
      tester.getCenter(find.byKey(ground)),
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 100; i++) {
      await mouse.moveBy(const Offset(0.16, 0.8));
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(tester.getTopLeft(find.byKey(ground)).dy - rest, greaterThan(75));
    await mouse.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('pointer and drag: a mouse click that slips on a button at 1x '
      'presses it, and a mouse still pans a zoomed app', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      _themedHost(
        StratumWebZoom(
          child: Center(
            child: ElevatedButton(
              onPressed: () => presses++,
              child: const Text('Press'),
            ),
          ),
        ),
      ),
    );
    final center = tester.getCenter(find.byType(StratumWebZoom));
    Future<void> drag(Offset from, Offset move) async {
      final mouse = await tester.startGesture(
        from,
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 5; i++) {
        await mouse.moveBy(move / 5);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await mouse.up();
      await tester.pumpAndSettle();
    }

    for (final (index, slip) in const [
      Offset(3, 0),
      Offset(0, 3),
      Offset(15, 0),
      Offset(0, 15),
    ].indexed) {
      await drag(center, slip);
      expect(presses, index + 1, reason: '$slip');
    }

    await _doubleTap(tester, center - const Offset(150, 100));
    expect(_scale(tester), greaterThan(1));
    final before = _sceneCenter(tester);
    await drag(center - const Offset(150, 100), const Offset(-60, -40));
    final after = _sceneCenter(tester);
    expect(after.dx, greaterThan(before.dx));
    expect(after.dy, greaterThan(before.dy));
  });

  testWidgets('mouse cursor: the zoom adds no cursor, so a mouse over it shows '
      'the arrow, also while it pans, and a child keeps its own', (
    tester,
  ) async {
    const rowKey = ValueKey('cursor row');
    await tester.pumpWidget(
      _host(
        withCursorSentinel(
          const StratumWebZoom(
            child: Column(
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: SizedBox(key: rowKey, height: 100, width: 400),
                ),
                Expanded(child: SizedBox.expand()),
              ],
            ),
          ),
        ),
      ),
    );
    final origin = tester.getTopLeft(find.byType(StratumWebZoom));

    expect(
      await cursorAt(tester, origin + const Offset(200, 240)),
      sentinelCursor,
    );
    expect(
      await cursorAt(tester, tester.getCenter(find.byKey(rowKey))),
      SystemMouseCursors.click,
    );

    await _pinch(tester, 2);
    expect(_scale(tester), greaterThan(1.5));
    final before = _transform(tester).getTranslation();
    expect(
      await cursorWhileMouseDrags(
        tester,
        origin + const Offset(200, 240),
        const Offset(0, -30),
      ),
      sentinelCursor,
    );
    expect(_transform(tester).getTranslation(), isNot(before));
  });
}
