import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _startHandle = Key('slider_track.handle.start');
const _endHandle = Key('slider_track.handle.end');

const List<Axis> _axes = [Axis.horizontal, Axis.vertical];

/// The app around a track: it holds the values and passes each new one back.
class _App {
  new({this.start, this.end = 50, this.showTooltip = true, this.valueText});

  double? start;
  double end;
  bool showTooltip;
  String Function(double value)? valueText;
  bool hasCallbacks = true;
  bool disabled = false;
  final List<String> log = [];
  late StateSetter _setState;

  Widget track({Axis axis = Axis.horizontal}) => StatefulBuilder(
    builder: (context, setState) {
      _setState = setState;
      return StratumDisabled(
        disabled: disabled,
        child: SliderTrack(
          axis: axis,
          scale: const SliderScale(min: 0, max: 100, step: 1),
          start: start,
          end: end,
          lengths: sliderTrackLengths(
            StratumSliderMetrics.of(WidgetSize.large),
          ),
          look: SliderTrackLook.of(fakeTheme.color, colored: true),
          length: 280,
          semanticLabel: 'Volume',
          valueText: valueText,
          showTooltip: showTooltip,
          onChanged: hasCallbacks ? _changed : null,
          onChangeEnd: hasCallbacks
              ? (start, end) => log.add('end $end')
              : null,
        ),
      );
    },
  );

  void change(VoidCallback update) => _setState(update);

  void _changed(double? newStart, double newEnd) {
    log.add('change $newEnd');
    _setState(() {
      start = newStart;
      end = newEnd;
    });
  }
}

/// [child] under the app's key shortcuts, with a Tab stop on either side.
Widget _keyed(Widget child) {
  Widget stop() => const Focus(child: SizedBox(width: 10, height: 10));
  return Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [stop(), child, stop()],
        ),
      ),
    ),
  );
}

Widget _host(
  Widget child, {
  Alignment alignment = Alignment.center,
  Duration? glide,
}) => themedHost(
  HitOnlyRegion(
    child: Align(alignment: alignment, child: _keyed(child)),
  ),
  theme: glide == null ? null : motionTheme(fast: glide),
);

/// An app whose button opens a dialog that holds the track of [app].
Widget _dialogApp(_App app) => StratumThemeApplication(
  themes: StratumThemeSet(light: fakeTheme),
  themeMode: ThemeMode.light,
  child: MaterialApp(
    home: Builder(
      builder: (context) => GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) =>
              Dialog(child: HitOnlyRegion(child: _keyed(app.track()))),
        ),
        child: const Text('open'),
      ),
    ),
  ),
);

/// The fill of the end handle.
Color? _color(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byKey(_endHandle),
        matching: find.byType(DecoratedBox),
      ),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .single
    .color;

Finder get _bubble => find.byType(StratumSimpleTooltip);

Rect _bubbleRect(WidgetTester tester) => tester.getRect(_bubble);

Rect _handleRect(WidgetTester tester, [Key handle = _endHandle]) =>
    tester.getRect(find.byKey(handle));

Offset _handle(WidgetTester tester, [Key handle = _endHandle]) =>
    _handleRect(tester, handle).center;

String? _bubbleText(WidgetTester tester) =>
    tester.widget<StratumSimpleTooltip>(_bubble).text;

/// A mouse that is on the screen and off every track.
Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(1, 599));
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _moveTo(
  WidgetTester tester,
  TestGesture gesture,
  Offset point,
) async {
  await gesture.moveTo(point);
  await tester.pumpAndSettle();
}

Future<void> _leave(WidgetTester tester, TestGesture mouse) =>
    _moveTo(tester, mouse, const Offset(1, 599));

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester) =>
    _press(tester, LogicalKeyboardKey.tab);

/// Tabs from the start of the page onto the first handle.
Future<void> _tabToHandle(WidgetTester tester) async {
  await _tab(tester);
  await _tab(tester);
}

Future<void> _escape(WidgetTester tester) =>
    _press(tester, LogicalKeyboardKey.escape);

/// A step along [axis] toward the maximum.
Offset _toward(Axis axis, double length) =>
    axis == Axis.horizontal ? Offset(length, 0) : Offset(0, -length);

/// The bubble sits over the handle, centered on it.
void _expectOver(WidgetTester tester, [Key handle = _endHandle]) {
  final bubble = _bubbleRect(tester);
  final box = _handleRect(tester, handle);
  expect(bubble.center.dx, moreOrLessEquals(box.center.dx, epsilon: 1));
  expect(bubble.bottom, lessThanOrEqualTo(box.top));
  expect(bubble.bottom, greaterThan(box.top - 8));
}

/// [track] on a page that records the presses that reach it.
Widget _overSurface(
  Widget track,
  List<String> presses, {
  Alignment alignment = Alignment.center,
}) => themedHost(
  GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => presses.add('tap'),
    onPanStart: (_) => presses.add('drag'),
    child: HitOnlyRegion(
      child: Align(alignment: alignment, child: track),
    ),
  ),
);

/// Moves [mouse] to [to] a pixel at a time, one frame each.
Future<void> _glideMouse(
  WidgetTester tester,
  TestGesture mouse,
  Offset from,
  Offset to,
) async {
  final steps = (to - from).distance.ceil();
  for (var step = 1; step <= steps; step++) {
    await mouse.moveTo(Offset.lerp(from, to, step / steps)!);
    await tester.pump();
    expect(_bubble, findsOneWidget, reason: 'at step $step of $steps');
  }
  await tester.pumpAndSettle();
}

/// A desktop, whose tap target ends short of the bubble.
final TargetPlatformVariant _desktop = TargetPlatformVariant.only(
  TargetPlatform.macOS,
);

void main() {
  testWidgets('no tooltip shows until it is turned on', (tester) async {
    final app = _App(showTooltip: false);
    await tester.pumpWidget(_host(app.track()));

    final mouse = await _mouse(tester);
    await _moveTo(tester, mouse, _handle(tester));
    expect(_bubble, findsNothing);
    await _leave(tester, mouse);

    await _tabToHandle(tester);
    expect(_bubble, findsNothing);

    final drag = await tester.startGesture(_handle(tester));
    await _moveTo(tester, drag, _handle(tester) + const Offset(40, 0));
    expect(app.end, isNot(50));
    expect(_bubble, findsNothing);
    await drag.up();
  });

  for (final axis in _axes) {
    testWidgets('each of the three ways in opens one bubble over the handle, '
        'on a ${axis.name} track', (tester) async {
      await tester.pumpWidget(_host(_App().track(axis: axis)));

      final mouse = await _mouse(tester);
      await _moveTo(tester, mouse, _handle(tester));
      expect(_bubble, findsOneWidget);
      _expectOver(tester);
      await _leave(tester, mouse);
      expect(_bubble, findsNothing);

      final drag = await tester.startGesture(_handle(tester));
      await _moveTo(tester, drag, _handle(tester) + _toward(axis, 40));
      expect(_bubble, findsOneWidget);
      _expectOver(tester);
      await drag.up();
      await tester.pumpAndSettle();
      expect(_bubble, findsNothing);

      // A new page, since the drag left the focus on the handle.
      await tester.pumpWidget(_host(const SizedBox()));
      await tester.pumpWidget(_host(_App().track(axis: axis)));
      await _tabToHandle(tester);
      await _press(tester, LogicalKeyboardKey.arrowUp);
      expect(_bubble, findsOneWidget);
      _expectOver(tester);
    });

    testWidgets('focus by a pointer opens none once the press ends, on a '
        '${axis.name} track', (tester) async {
      await tester.pumpWidget(_host(_App().track(axis: axis)));

      await tester.tapAt(_handle(tester) + _toward(axis, 40));
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus?.debugLabel, 'SliderTrack.end');
      expect(_bubble, findsNothing);
    });
  }

  testWidgets('the tooltip closes when hover, focus, and drag have all ended', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_App().track()));
    await _tabToHandle(tester);
    final mouse = await _mouse(tester);
    await _moveTo(tester, mouse, _handle(tester));
    await mouse.down(_handle(tester));
    await _moveTo(tester, mouse, _handle(tester) + const Offset(40, 0));
    await _press(tester, LogicalKeyboardKey.keyA);
    expect(_bubble, findsOneWidget);

    await mouse.up();
    await tester.pumpAndSettle();
    expect(_bubble, findsOneWidget, reason: 'hover and focus still run');

    await _leave(tester, mouse);
    expect(_bubble, findsOneWidget, reason: 'focus still runs');

    await _tab(tester);
    expect(_bubble, findsNothing);
  });

  for (final (name, valueText, before, after)
      in <(String, String Function(double)?, String, String)>[
        (
          'with a value text function',
          (v) => '${v.round()} lbs',
          '50 lbs',
          '75 lbs',
        ),
        ('with none', null, '50', '75'),
      ]) {
    testWidgets('the tooltip holds the value text and follows it, $name', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_App(valueText: valueText).track()));
      final middle = _handle(tester);
      final drag = await tester.startGesture(middle);
      await _moveTo(tester, drag, middle + const Offset(20, 0));
      await _moveTo(tester, drag, middle);
      expect(_bubbleText(tester), before);

      await _moveTo(tester, drag, middle + const Offset(65, 0));

      expect(_bubbleText(tester), after);
      expect(
        find.descendant(of: _bubble, matching: find.text(after)),
        findsOneWidget,
      );
      await drag.up();
    });
  }

  for (final axis in _axes) {
    testWidgets('the tooltip stays on the handle while it moves in a drag, on '
        'a ${axis.name} track', (tester) async {
      await tester.pumpWidget(_host(_App().track(axis: axis)));
      final drag = await tester.startGesture(_handle(tester));
      await _moveTo(tester, drag, _handle(tester) + _toward(axis, 30));
      _expectOver(tester);

      await drag.moveTo(_handle(tester) + _toward(axis, 60));
      await tester.pump();

      _expectOver(tester);
      await drag.up();
    });

    testWidgets('the tooltip stays on the handle while it moves after a key, '
        'on a ${axis.name} track', (tester) async {
      const glide = Duration(milliseconds: 400);
      await tester.pumpWidget(_host(_App().track(axis: axis), glide: glide));
      await _tabToHandle(tester);
      final from = _handle(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pump();
      await tester.pump(glide ~/ 2);

      final midway = _handle(tester);
      expect(midway, isNot(from));
      _expectOver(tester);
      await tester.pumpAndSettle();
      expect(_handle(tester), isNot(midway));
      _expectOver(tester);
    });
  }

  testWidgets('with no room above, it flips', (tester) async {
    await tester.pumpWidget(
      themedHost(
        HitOnlyRegion(
          child: Align(alignment: Alignment.topCenter, child: _App().track()),
        ),
      ),
    );

    final mouse = await _mouse(tester);
    await _moveTo(tester, mouse, _handle(tester));

    expect(
      _bubbleRect(tester).top,
      greaterThanOrEqualTo(_handleRect(tester).bottom),
    );
  });

  testWidgets('Escape keeps it closed until a new way in begins', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_App().track()));
    final mouse = await _mouse(tester);
    await _moveTo(tester, mouse, _handle(tester));

    await _escape(tester);
    expect(_bubble, findsNothing);

    await _moveTo(tester, mouse, _handle(tester) + const Offset(2, 0));
    expect(_bubble, findsNothing);

    await _leave(tester, mouse);
    await _moveTo(tester, mouse, _handle(tester));
    expect(_bubble, findsOneWidget);
  });

  testWidgets('Escape keeps it closed until a new way in begins, also where '
      'the key itself shows the focus ring', (tester) async {
    await tester.pumpWidget(_host(_App().track()));
    final mouse = await _mouse(tester);
    await _moveTo(tester, mouse, _handle(tester));
    await mouse.down(_handle(tester));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_bubble, findsOneWidget);

    await _escape(tester);

    expect(_bubble, findsNothing);
  });

  testWidgets('Escape closes the tooltip before the dialog around it', (
    tester,
  ) async {
    await tester.pumpWidget(_dialogApp(_App()));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await _tabToHandle(tester);
    expect(_bubble, findsOneWidget);

    await _escape(tester);
    expect(_bubble, findsNothing);
    expect(find.byType(Dialog), findsOneWidget);

    await _escape(tester);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('a screen reader reads no tooltip node', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(_App().track()));
    await _tabToHandle(tester);
    expect(_bubble, findsOneWidget);

    expect(find.semantics.byLabel('50'), findsNothing);
    expect(find.semantics.byValue('50'), findsOne);
    semantics.dispose();
  });

  testWidgets('a range shows one tooltip, on the handle in use', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_App(start: 20, end: 80).track()));
    final mouse = await _mouse(tester);
    await _moveTo(tester, mouse, _handle(tester, _startHandle));
    expect(_bubble, findsOneWidget);
    expect(_bubbleText(tester), '20');
    _expectOver(tester, _startHandle);

    await _tabToHandle(tester);
    await _tab(tester);

    expect(_bubble, findsOneWidget);
    expect(_bubbleText(tester), '80');
    _expectOver(tester);
  });

  for (final (name, stop) in <(String, void Function(_App app))>[
    ('disabled', (app) => app.disabled = true),
    ('without a callback', (app) => app.hasCallbacks = false),
  ]) {
    testWidgets('a track that is $name opens no tooltip', (tester) async {
      final app = _App();
      stop(app);
      await tester.pumpWidget(_host(app.track()));

      final mouse = await _mouse(tester);
      await _moveTo(tester, mouse, _handle(tester));
      expect(_bubble, findsNothing);
      await _leave(tester, mouse);

      final drag = await tester.startGesture(_handle(tester));
      await _moveTo(tester, drag, _handle(tester) + const Offset(40, 0));
      expect(_bubble, findsNothing);
      await drag.up();

      await _tabToHandle(tester);
      expect(_bubble, findsNothing);
    });
  }

  testWidgets('a track removed with its tooltip open during a hover leaves '
      'nothing behind', (tester) async {
    final app = _App();
    await tester.pumpWidget(_host(app.track()));
    final mouse = await _mouse(tester);
    final handle = _handle(tester);
    await _moveTo(tester, mouse, handle);
    expect(_bubble, findsOneWidget);

    await tester.pumpWidget(_host(const SizedBox()));
    await tester.pumpAndSettle();
    await _moveTo(tester, mouse, handle + const Offset(20, 0));

    expect(_bubble, findsNothing);
    expect(app.log, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a track removed with its tooltip open during a drag leaves '
      'nothing behind', (tester) async {
    final app = _App();
    await tester.pumpWidget(_host(app.track()));
    final drag = await tester.startGesture(_handle(tester));
    await _moveTo(tester, drag, _handle(tester) + const Offset(40, 0));
    expect(_bubble, findsOneWidget);
    final calls = app.log.length;

    await tester.pumpWidget(_host(const SizedBox()));
    await tester.pumpAndSettle();
    await drag.moveBy(const Offset(20, 0));
    await drag.up();
    await tester.pumpAndSettle();

    expect(_bubble, findsNothing);
    expect(app.log, hasLength(calls));
    expect(tester.takeException(), isNull);
  });

  for (final (name, axis, alignment) in const [
    ('on a horizontal track', Axis.horizontal, Alignment.center),
    ('on a vertical track', Axis.vertical, Alignment.center),
    ('flipped below the handle', Axis.horizontal, Alignment.topCenter),
  ]) {
    testWidgets('the bubble stays open while the mouse is on it, $name', (
      tester,
    ) async {
      await tester.pumpWidget(
        _overSurface(_App().track(axis: axis), [], alignment: alignment),
      );
      final mouse = await _mouse(tester);
      final handle = _handle(tester);
      await _moveTo(tester, mouse, handle);
      final idle = _bubbleRect(tester);
      // A vertical track runs on under the middle of its bubble, so the mouse
      // rests by the side edge, where only the bubble can hold it.
      final rest = axis == Axis.vertical
          ? idle.centerRight - const Offset(2, 0)
          : idle.center;

      await _glideMouse(tester, mouse, handle, rest);

      expect(_bubble, findsOneWidget);
      await _leave(tester, mouse);
      expect(_bubble, findsNothing);
    }, variant: _desktop);

    testWidgets('a press on the bubble reaches the widget below, $name', (
      tester,
    ) async {
      final app = _App();
      final presses = <String>[];
      await tester.pumpWidget(
        _overSurface(app.track(axis: axis), presses, alignment: alignment),
      );
      final mouse = await _mouse(tester);
      final handle = _handle(tester);
      await _moveTo(tester, mouse, handle);
      final center = _bubbleRect(tester).center;
      await _glideMouse(tester, mouse, handle, center);

      await mouse.down(center);
      await mouse.up();
      await tester.pumpAndSettle();
      await tester.dragFrom(center, const Offset(60, 0));
      await tester.pumpAndSettle();

      // A vertical track runs on under its bubble, so it takes the tap.
      final isOverTrack = axis == Axis.vertical;
      expect(presses, [if (!isOverTrack) 'tap', 'drag']);
      expect(app.log, isOverTrack ? isNotEmpty : isEmpty);
    }, variant: _desktop);
  }

  testWidgets('the bubble adds no hover color to the handle', (tester) async {
    await tester.pumpWidget(_host(_App().track()));
    final mouse = await _mouse(tester);
    final idle = _color(tester);
    final handle = _handle(tester);
    await _moveTo(tester, mouse, handle);
    expect(_color(tester), isNot(idle));

    await _glideMouse(tester, mouse, handle, _bubbleRect(tester).center);

    expect(_color(tester), idle);
  }, variant: _desktop);

  testWidgets('a range keeps the bubble on its handle while the mouse is on '
      'it, also over the other handle', (tester) async {
    await tester.pumpWidget(
      _host(_App(start: 46, end: 54).track(axis: Axis.vertical)),
    );
    final mouse = await _mouse(tester);
    final handle = _handle(tester, _startHandle);
    await _moveTo(tester, mouse, handle);
    expect(_bubbleText(tester), '46');

    await _glideMouse(tester, mouse, handle, _bubbleRect(tester).center);

    expect(_bubbleText(tester), '46');
  });

  testWidgets('after Escape a range stays closed until the mouse leaves the '
      'track', (tester) async {
    await tester.pumpWidget(_host(_App(start: 20, end: 80).track()));
    final mouse = await _mouse(tester);
    await _moveTo(tester, mouse, _handle(tester, _startHandle));
    await _escape(tester);

    await _moveTo(tester, mouse, _handle(tester));
    expect(_bubble, findsNothing);

    await _leave(tester, mouse);
    await _moveTo(tester, mouse, _handle(tester));
    expect(_bubbleText(tester), '80');
  });

  testWidgets('after Escape under a resting mouse, a focus or a drag that '
      'begins anew still opens the bubble', (tester) async {
    await tester.pumpWidget(_host(_App(start: 20, end: 80).track()));
    final mouse = await _mouse(tester);
    await _moveTo(tester, mouse, _handle(tester, _startHandle));
    await _escape(tester);

    await _tabToHandle(tester);
    await _tab(tester);
    expect(_bubbleText(tester), '80');

    await _escape(tester);
    await mouse.down(_handle(tester, _startHandle));
    await _moveTo(
      tester,
      mouse,
      _handle(tester, _startHandle) + const Offset(30, 0),
    );
    expect(_bubble, findsOneWidget);
    await mouse.up();
  });

  testWidgets('an empty value text opens no bubble, so Escape closes the '
      'dialog at once', (tester) async {
    await tester.pumpWidget(_dialogApp(_App(valueText: (_) => '')));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await _tabToHandle(tester);
    expect(_bubble, findsNothing);

    await _escape(tester);

    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('a value text that turns empty closes the open bubble', (
    tester,
  ) async {
    final app = _App(valueText: (_) => 'low');
    await tester.pumpWidget(_dialogApp(app));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await _tabToHandle(tester);
    expect(_bubble, findsOneWidget);

    app.change(() => app.valueText = (_) => '');
    await tester.pumpAndSettle();
    expect(_bubble, findsNothing);
    await _escape(tester);

    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('turning the tooltip off closes it, and turning it on again '
      'opens it over the handle still in use', (tester) async {
    final app = _App();
    await tester.pumpWidget(_host(app.track()));
    await _tabToHandle(tester);
    expect(_bubble, findsOneWidget);

    app.change(() => app.showTooltip = false);
    await tester.pumpAndSettle();
    expect(_bubble, findsNothing);

    app.change(() => app.showTooltip = true);
    await tester.pumpAndSettle();
    expect(_bubble, findsOneWidget);
    _expectOver(tester);
  });

  testWidgets(
    'with motion reduced, a bubble closed under the mouse leaves no hover '
    'behind',
    (tester) async {
      await tester.pumpWidget(
        themedHost(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: HitOnlyRegion(child: Center(child: _keyed(_App().track()))),
          ),
        ),
      );
      await _tabToHandle(tester);
      final mouse = await _mouse(tester);
      final handle = _handle(tester);
      await _moveTo(tester, mouse, handle);
      await _glideMouse(tester, mouse, handle, _bubbleRect(tester).center);
      await _escape(tester);
      await _leave(tester, mouse);

      await _tab(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _tab(tester);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(_bubble, findsOneWidget);
      await _tab(tester);

      expect(_bubble, findsNothing);
    },
    variant: _desktop,
  );
}
