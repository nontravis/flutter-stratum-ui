import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_mark_probe.dart';

const _dayCount = 10;
const int _last = _dayCount - 1;

DateTime _day(int index) => DateTime(2026, 1, 1 + index);

StratumChartPlace _date(int index) => StratumChartPlace.date(_day(index));

/// What the app hears: the place of each item, null for a clear.
class _Heard {
  final List<StratumChartPlace?> places = [];

  void call(StratumChartHit? hit) => places.add(hit?.place);
}

Widget _line({
  Key? key,
  int count = _dayCount,
  ValueChanged<StratumChartHit?>? onHeard,
  StratumChartController? controller,
  StratumChartTooltip? tooltip = const StratumChartTooltip(),
  bool showHover = true,
  bool loading = false,
}) => SizedBox(
  width: 400,
  child: StratumLineChart(
    key: key,
    series: [
      StratumLineSeries(
        points: [
          for (var i = 0; i < count; i++)
            StratumLinePoint(date: _day(i), value: i + 1),
        ],
        color: ColorEnum.brand,
      ),
    ],
    from: _day(0),
    to: _day(count == 0 ? _last : count - 1),
    controller: controller,
    showHover: showHover,
    loading: loading,
    tooltip: tooltip,
    onHighlightChanged: onHeard,
  ),
);

Widget _bars({ValueChanged<StratumChartHit?>? onHeard}) => SizedBox(
  width: 400,
  child: StratumBarChart(
    bars: [
      for (var i = 0; i < _dayCount; i++) StratumBar(label: 'b$i', value: i),
    ],
    from: _day(0),
    to: _day(_last),
    onHighlightChanged: onHeard,
  ),
);

/// [child] on the one page of an app, with its default keys and focus.
Widget _app(Widget child, {TextDirection textDirection = TextDirection.ltr}) =>
    StratumThemeApplication(
      themes: StratumThemeSet(light: fakeTheme),
      themeMode: ThemeMode.light,
      child: WidgetsApp(
        color: const Color(0xFFFFFFFF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Directionality(
          textDirection: textDirection,
          child: Center(child: child),
        ),
      ),
    );

/// [child], with each key it leaves to the page added to [keys].
Widget _heardKeys(List<LogicalKeyboardKey> keys, {required Widget child}) =>
    Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent) keys.add(event.logicalKey);
        return KeyEventResult.ignored;
      },
      child: child,
    );

/// [chart] above a control that is the page's next Tab stop.
Widget _aboveNext(Widget chart, FocusNode next) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    chart,
    Focus(focusNode: next, child: const SizedBox(width: 40, height: 40)),
  ],
);

FocusNode _focusNode() {
  final node = FocusNode();
  addTearDown(node.dispose);
  return node;
}

StratumChartController _controller({StratumChartPlace? selected}) {
  final controller = StratumChartController(selected: selected);
  addTearDown(controller.dispose);
  return controller;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

Future<void> _tab(WidgetTester tester) => _press(tester, .tab);

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// The point of the plot over [day], half way down.
Offset _over(WidgetTester tester, double day, {Finder? chart}) {
  final plot = chartPlotRect(tester, chart: chart);
  return Offset(plot.left + plot.width * day / _dayCount, plot.center.dy);
}

/// The focus ring around the chart: its inner edge on screen, null when it is
/// see-through.
Rect? _ring(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(find.byType(StratumFocusBorder));
  final canvas = TestRecordingCanvas();
  box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
  final ring = [
    for (final call in canvas.invocations)
      if (call.invocation.memberName == #drawDRRect)
        call.invocation.positionalArguments,
  ].last;
  if ((ring[2] as Paint).color.a == 0) return null;
  return (ring[1] as RRect).outerRect.shift(box.localToGlobal(Offset.zero));
}

final Finder _card = find.byType(ChartCard);

void main() {
  for (final (name, chart) in [('line', _line()), ('bar', _bars())]) {
    testWidgets('keyboard and focus: Tab stops once at a $name chart, with the '
        "theme's ring around all of it", (tester) async {
      final next = _focusNode();
      await tester.pumpWidget(_app(_aboveNext(chart, next)));
      expect(_ring(tester), isNull);

      await _tab(tester);
      await tester.pumpAndSettle();
      expect(next.hasFocus, isFalse);
      final box = tester.getRect(find.byType(StratumFocusBorder));
      expect(_ring(tester)!.contains(box.topLeft), isTrue);
      expect(box.contains(chartPlotRect(tester).topLeft), isTrue);
      expect(box.height, greaterThan(chartPlotRect(tester).height));
      expect(markedX(tester), isNull, reason: 'the stop alone reads nothing');

      await _tab(tester);
      await tester.pumpAndSettle();
      expect(next.hasFocus, isTrue);
      expect(_ring(tester), isNull);
    });
  }

  testWidgets('a click shows no ring', (tester) async {
    await tester.pumpWidget(_app(_line()));
    await _tab(tester);
    await tester.pumpAndSettle();
    expect(_ring(tester), isNotNull);

    await tester.tapAt(_over(tester, 3), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(_ring(tester), isNull);
  });

  for (final (name, chart) in [
    ('loading', _line(loading: true)),
    ('empty', _line(count: 0)),
    ('unreadable', _line(showHover: false)),
  ]) {
    testWidgets('a chart that is $name is no Tab stop', (tester) async {
      final next = _focusNode();
      await tester.pumpWidget(_app(_aboveNext(chart, next)));
      await _tab(tester);
      expect(next.hasFocus, isTrue);
    });
  }

  for (final textDirection in TextDirection.values) {
    final isRtl = textDirection == TextDirection.rtl;
    // The first item stands on the left, or in right-to-left text on the right.
    final (onward, back) = isRtl
        ? (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight)
        : (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft);

    group('in ${textDirection.name} text', () {
      late _Heard heard;

      Future<void> pumpFocused(WidgetTester tester) async {
        heard = _Heard();
        await tester.pumpWidget(
          _app(_line(onHeard: heard.call), textDirection: textDirection),
        );
        await _tab(tester);
      }

      testWidgets('Left and Right go to the item on that side of the screen '
          'and stay at an end', (tester) async {
        await pumpFocused(tester);
        await _press(tester, onward);
        final first = markedX(tester)!;
        await _press(tester, onward);
        final second = markedX(tester)!;
        expect(second, isRtl ? lessThan(first) : greaterThan(first));

        await _press(tester, back);
        await _press(tester, back);
        expect(markedX(tester), first);
        expect(heard.places, [_date(0), _date(1), _date(0)]);

        await _press(tester, .end);
        await _press(tester, onward);
        expect(heard.places.skip(3), [_date(_last)]);
      });

      testWidgets('with nothing read the key that goes on takes the first item '
          'and the other one the last', (tester) async {
        await pumpFocused(tester);
        await _press(tester, onward);
        await _press(tester, .escape);
        await _press(tester, back);
        expect(heard.places, [_date(0), null, _date(_last)]);
      });

      testWidgets("Home and End take the first and the last in the data's "
          'order', (tester) async {
        await pumpFocused(tester);
        await _press(tester, .end);
        await _press(tester, .home);
        expect(heard.places, [_date(_last), _date(0)]);
      });
    });
  }

  testWidgets(
    'with no screen reader, Up, Down, Enter, Space, and an arrow with Alt go '
    'on to the page',
    (tester) async {
      final heard = _Heard();
      final keys = <LogicalKeyboardKey>[];
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        _app(
          Shortcuts(
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.arrowDown): ScrollIntent(
                direction: AxisDirection.down,
              ),
            },
            child: _heardKeys(
              keys,
              child: ListView(
                controller: scroll,
                children: [
                  Center(child: _line(onHeard: heard.call)),
                  const SizedBox(height: 4000),
                ],
              ),
            ),
          ),
        ),
      );
      await _tab(tester);
      keys.clear();

      const passed = [
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.space,
      ];
      for (final key in passed) {
        await _press(tester, key);
      }
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await _press(tester, .arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(keys, [
        ...passed,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.arrowRight,
      ]);
      expect(scroll.offset, greaterThan(0));
      expect(heard.places, isEmpty);

      // Down keeps scrolling once the chart is far out of sight.
      scroll.jumpTo(3000);
      await tester.pumpAndSettle();
      await _press(tester, .arrowDown);
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(3000));
    },
    semanticsEnabled: false,
  );

  for (final textDirection in TextDirection.values) {
    testWidgets('with a screen reader on, Up reads the next day and Down the '
        'one before, each staying at its end, in ${textDirection.name} text', (
      tester,
    ) async {
      final heard = _Heard();
      final keys = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        _app(
          _heardKeys(keys, child: _line(count: 2, onHeard: heard.call)),
          textDirection: textDirection,
        ),
      );
      await _tab(tester);
      keys.clear();

      for (final key in <LogicalKeyboardKey>[
        .arrowUp,
        .arrowUp,
        .arrowUp,
        .arrowDown,
        .arrowDown,
        .escape,
        .arrowDown,
      ]) {
        await _press(tester, key);
      }
      expect(heard.places, [_date(0), _date(1), _date(0), null, _date(1)]);
      expect(keys, isEmpty);
    });
  }

  group('Escape', () {
    for (final (name, tooltip) in [
      ('with a card', const StratumChartTooltip()),
      ('with no card', null),
    ]) {
      testWidgets('clears the item read, then the selected one, then goes on '
          'and closes the dialog, $name', (tester) async {
        final heard = _Heard();
        final controller = _controller(selected: _date(5));
        const page = Key('page');
        await tester.pumpWidget(_app(const SizedBox(key: page)));
        showGeneralDialog<void>(
          context: tester.element(find.byKey(page)),
          barrierDismissible: true,
          barrierLabel: 'Close',
          pageBuilder: (_, _, _) => Center(
            child: _line(
              controller: controller,
              tooltip: tooltip,
              onHeard: heard.call,
            ),
          ),
        ).ignore();
        await tester.pumpAndSettle();
        await _tab(tester);
        await _press(tester, .arrowRight);
        expect(controller.highlighted, _date(0));

        // A held key counts once.
        await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.escape);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(controller.highlighted, isNull);
        expect(controller.selected, _date(5));
        expect(heard.places, [_date(0), null]);

        await _press(tester, .escape);
        await tester.pumpAndSettle();
        expect(controller.selected, isNull);
        expect(find.byType(StratumLineChart), findsOneWidget);

        await _press(tester, .escape);
        await tester.pumpAndSettle();
        expect(find.byType(StratumLineChart), findsNothing);
      });
    }

    testWidgets('under a resting mouse: a rebuild and a move inside the item '
        'bring nothing back, and the next item reads', (tester) async {
      final heard = _Heard();
      Widget host() => _app(_line(onHeard: heard.call));
      await tester.pumpWidget(host());
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 3));
      await tester.pump();
      await _press(tester, .escape);
      expect(heard.places, [_date(3), null]);

      await tester.pumpWidget(host());
      await mouse.moveTo(_over(tester, 3.2));
      await tester.pump();
      expect(markedX(tester), isNull);

      await mouse.moveTo(_over(tester, 4));
      await tester.pump();
      expect(heard.places, [_date(3), null, _date(4)]);
    });
  });

  group('focus that leaves', () {
    for (final (name, leave) in <(String, Future<void> Function(WidgetTester))>[
      ('by Tab', _tab),
      (
        'by a click elsewhere',
        (tester) =>
            tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse),
      ),
      (
        'by the app',
        (tester) async => FocusManager.instance.primaryFocus!.unfocus(),
      ),
    ]) {
      testWidgets('clears what the keys read, $name, and the app hears null', (
        tester,
      ) async {
        final heard = _Heard();
        await tester.pumpWidget(
          _app(_aboveNext(_line(onHeard: heard.call), _focusNode())),
        );
        await _tab(tester);
        await _press(tester, .arrowRight);

        await leave(tester);
        await tester.pump();
        expect(markedX(tester), isNull);
        expect(heard.places, [_date(0), null]);
      });
    }

    testWidgets('leaves an item the mouse still rests on, until the mouse '
        'leaves too', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(
        _app(_aboveNext(_line(onHeard: heard.call), _focusNode())),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 1));
      await _tab(tester);
      await _press(tester, .arrowRight);
      await _press(tester, .arrowLeft);

      await _tab(tester);
      expect(markedX(tester), isNotNull);

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      expect(markedX(tester), isNull);
      expect(heard.places, [_date(1), _date(2), _date(1), null]);
    });

    testWidgets('leaves an item the app set', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        _app(_aboveNext(_line(controller: controller), _focusNode())),
      );
      await _tab(tester);
      await _press(tester, .arrowRight);
      controller.highlighted = _date(_last);
      await _press(tester, .arrowRight);

      await _tab(tester);
      expect(controller.highlighted, _date(_last));
    });
  });

  testWidgets('a mouse on a second chart takes over the item the keys read on '
      'the first: both cards stay, and the app of the first hears null', (
    tester,
  ) async {
    const second = Key('second');
    final firstHeard = _Heard();
    final secondHeard = _Heard();
    final keys = <LogicalKeyboardKey>[];
    final controller = _controller();
    await tester.pumpWidget(
      _app(
        _heardKeys(
          keys,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _line(controller: controller, onHeard: firstHeard.call),
              _line(
                key: second,
                controller: controller,
                onHeard: secondHeard.call,
              ),
            ],
          ),
        ),
      ),
    );
    await _tab(tester);
    await _press(tester, .home);
    await _press(tester, .arrowRight);
    final mouse = await _mouse(tester);
    await mouse.moveTo(_over(tester, 1, chart: find.byKey(second)));
    await tester.pumpAndSettle();
    expect(_card, findsNWidgets(2));
    expect(firstHeard.places, [_date(0), _date(1), null]);
    expect(secondHeard.places, [_date(1)]);

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(_card, findsNothing);
    expect(firstHeard.places, hasLength(3));
    expect(secondHeard.places, [_date(1), null]);
    keys.clear();
    await _press(tester, .escape);
    expect(keys, [LogicalKeyboardKey.escape]);
  });

  testWidgets('Escape clears an item the app set as read, and the app hears '
      'null once, also when it heard an item before', (tester) async {
    final heard = _Heard();
    final controller = _controller();
    await tester.pumpWidget(
      _app(_line(controller: controller, onHeard: heard.call)),
    );
    await _tab(tester);
    controller.highlighted = _date(2);
    await tester.pump();
    await _press(tester, .escape);
    expect(controller.highlighted, isNull);
    expect(heard.places, [null]);

    // The app takes over an item the keys read.
    heard.places.clear();
    await _press(tester, .home);
    controller.highlighted = _date(2);
    await tester.pump();
    await _press(tester, .escape);
    expect(heard.places, [_date(0), null]);

    // The app sets an item after the keys' own one was cleared.
    heard.places.clear();
    await _press(tester, .home);
    await _press(tester, .escape);
    controller.highlighted = _date(2);
    await tester.pump();
    await _press(tester, .escape);
    expect(heard.places, [_date(0), null, null]);
  });

  testWidgets('Escape on one chart clears the item a mouse reads on the other, '
      'whose app hears null, with no card on either', (tester) async {
    const second = Key('second');
    final firstHeard = _Heard();
    final secondHeard = _Heard();
    final controller = _controller();
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _line(
              controller: controller,
              tooltip: null,
              onHeard: firstHeard.call,
            ),
            _line(
              key: second,
              controller: controller,
              tooltip: null,
              onHeard: secondHeard.call,
            ),
          ],
        ),
      ),
    );
    await _tab(tester);
    await _press(tester, .home);
    final mouse = await _mouse(tester);
    await mouse.moveTo(_over(tester, 4, chart: find.byKey(second)));
    await tester.pump();
    await _press(tester, .escape);
    expect(controller.highlighted, isNull);

    await mouse.moveTo(Offset.zero);
    await _tab(tester);
    expect(firstHeard.places, [_date(0), null]);
    expect(secondHeard.places, [_date(4), null]);
  });

  testWidgets('a key gives no haptic tick', (tester) async {
    final calls = <String>[];
    void answer(Future<Object?> Function(MethodCall call)? handler) => tester
        .binding
        .defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, handler);
    answer((call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(() => answer(null));
    await tester.pumpWidget(_app(_line()));
    await _tab(tester);
    await _press(tester, .arrowRight);
    expect(markedX(tester), isNotNull);
    expect(calls, isNot(contains('HapticFeedback.vibrate')));
  });

  testWidgets('reading 365 dates by keys reaches the last one', (tester) async {
    const count = 365;
    final heard = _Heard();
    await tester.pumpWidget(_app(_line(count: count, onHeard: heard.call)));
    await _tab(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 1; i < count; i++) {
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowRight);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(heard.places, [for (var i = 0; i < count; i++) _date(i)]);
  });
}
