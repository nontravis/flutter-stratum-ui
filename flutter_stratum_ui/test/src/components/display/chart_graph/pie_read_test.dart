import 'dart:math' as math;
import 'dart:ui' show SemanticsAction, SemanticsHitTestBehavior, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_detail.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_marks.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_layer.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/donut_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';
import 'chart_painted_text.dart';
import 'chart_reading_probe.dart';

/// 24,000 in all: the slices start at 0, 180, and 288 degrees, clockwise from
/// three o'clock.
const _slices = [
  StratumPieSlice(label: 'Food', value: 12000, color: ColorEnum.blue),
  StratumPieSlice(label: 'Travel', value: 7200, color: ColorEnum.teal),
  StratumPieSlice(label: 'Bills', value: 4800, color: ColorEnum.violet),
];

/// The degrees in the middle of each slice.
const _middles = [90.0, 234.0, 324.0];

/// The side of the ring, whose hole ends 160 px from its center.
const _side = 400.0;
const _innerRadius = 160.0;
const _middleRadius = 180.0;

const StratumChartPlace _food = StratumChartPlace.slice(0);
const StratumChartPlace _travel = StratumChartPlace.slice(1);
const StratumChartPlace _bills = StratumChartPlace.slice(2);

/// What the app hears: the place of each slice, null for a clear.
class _Heard {
  final List<StratumChartPlace?> places = [];

  void call(StratumChartHit? hit) => places.add(hit?.place);
}

/// A pie that names its slices in the card.
Widget _pie({
  Key? key,
  List<StratumPieSlice> slices = _slices,
  double side = _side,
  String? periodLabel,
  String? readerLabel,
  String Function(num value)? formatValue,
  StratumChartController? controller,
  StratumChartTooltip? tooltip = const StratumChartTooltip(),
  bool showHover = true,
  bool loading = false,
  ValueChanged<StratumChartHit?>? onHeard,
  ValueChanged<StratumChartHit?>? onPicked,
}) => StratumPieChart(
  key: key,
  slices: slices,
  customSize: side,
  periodLabel: periodLabel,
  readerLabel: readerLabel,
  formatValue: formatValue,
  controller: controller,
  detail: StratumPieDetail.tooltip,
  tooltip: tooltip,
  showHover: showHover,
  loading: loading,
  onHighlightChanged: onHeard,
  onSelectionChanged: onPicked,
);

/// [child] on the one page of an app, with its default keys and focus.
Widget _app(
  Widget child, {
  StratumThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  bool isHighContrast = false,
}) => StratumThemeApplication(
  themes: isHighContrast
      ? defaultThemeSet
      : StratumThemeSet(light: theme ?? fakeTheme),
  themeMode: ThemeMode.light,
  highContrast: isHighContrast
      ? StratumHighContrastMode.on
      : StratumHighContrastMode.off,
  child: WidgetsApp(
    color: const Color(0xFFFFFFFF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: Directionality(
      textDirection: direction,
      child: Center(child: child),
    ),
  ),
);

Finder get _subject => find.byType(StratumPieChart);
final Finder _card = find.byType(ChartCard);

/// The lines of the card, top to bottom, its row from the start on.
List<String> _texts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: _card, matching: find.byType(Text)),
  ))
    text.data!,
];

/// The slices [chart] draws, each with its color.
List<(Path, Color)> _drawn(WidgetTester tester, {Finder? chart}) {
  final slices = <(Path, Color)>[];
  expect(
    tester.renderObject(
      find.descendant(
        of: find.descendant(
          of: chart ?? _subject,
          matching: find.byType(DonutPlot),
        ),
        matching: find.byType(CustomPaint),
      ),
    ),
    paints..everything((method, arguments) {
      if (method == #drawPath) {
        slices.add((arguments[0] as Path, (arguments[1] as Paint).color));
      }
      return true;
    }),
  );
  return slices;
}

List<double> _alphas(WidgetTester tester, {Finder? chart}) => [
  for (final (_, color) in _drawn(tester, chart: chart)) color.a,
];

/// Every slice but the one at [lit] faded; none for null.
Matcher _isLit(int? lit) => equals([
  for (var index = 0; index < _slices.length; index++)
    closeTo(lit == null || index == lit ? 1 : 0.4, 0.001),
]);

/// The indexes of the slices that reach 1.1% of the side, 4.4 px, into the
/// hole, and no farther.
List<int> _grown(WidgetTester tester) {
  Offset into(int index, double depth) =>
      const Offset(_side / 2, _side / 2) +
      Offset.fromDirection(
        _middles[index] * math.pi / 180,
        _innerRadius - depth,
      );
  final grown = <int>[];
  for (final (index, (path, _)) in _drawn(tester).indexed) {
    expect(path.contains(into(index, 4.6)), isFalse);
    if (path.contains(into(index, 4.2))) grown.add(index);
  }
  return grown;
}

/// The point over the middle of the slice at [index], in left-to-right text.
Offset _over(
  WidgetTester tester,
  int index, {
  double radius = _middleRadius,
  Finder? chart,
}) =>
    tester.getCenter(chart ?? _subject) +
    Offset.fromDirection(_middles[index] * math.pi / 180, radius);

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _rest(WidgetTester tester, TestGesture mouse, Offset at) async {
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
}

Future<void> _tapAt(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _act(
  WidgetTester tester,
  SemanticsNode node,
  SemanticsAction action,
) async {
  tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
    node.id,
    action,
  );
  await tester.pumpAndSettle();
}

SemanticsNode _sliceNode(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

StratumChartController _controller({StratumChartPlace? selected}) {
  final controller = StratumChartController(selected: selected);
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  group('the look', () {
    testWidgets('a read slice stays full and the others fade to 40 %; a '
        'selected one also grows inward by 1.1 % of the side', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(_app(_pie(controller: controller)));
      expect(_alphas(tester), _isLit(null));

      final mouse = await _mouse(tester);
      await _rest(tester, mouse, _over(tester, 1));
      expect(_alphas(tester), _isLit(1));
      expect(_grown(tester), isEmpty);

      await _rest(tester, mouse, Offset.zero);
      expect(_alphas(tester), _isLit(null));

      controller.selected = _travel;
      await tester.pumpAndSettle();
      expect(_alphas(tester), _isLit(1));
      expect(_grown(tester), [1]);

      // Another one read decides what is lit, and the selected keeps its shape.
      await _rest(tester, mouse, _over(tester, 2));
      expect(_alphas(tester), _isLit(2));
      expect(_grown(tester), [1]);
    });

    testWidgets('the only slice reads with no fade', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(
        _app(_pie(slices: [_slices.first], onHeard: heard.call)),
      );
      await _tapAt(tester, _over(tester, 2));
      expect(heard.places, [_food]);
      expect(_alphas(tester), [1]);
      expect(_texts(tester), ['Food', '12,000']);
    });

    testWidgets('the slices fade on the fast motion, which a rebuild does not '
        'start over', (tester) async {
      final theme = motionTheme(
        fast: const Duration(milliseconds: 400),
        normal: const Duration(seconds: 5),
      );
      final controller = _controller();
      Widget host() => _app(_pie(controller: controller), theme: theme);
      await tester.pumpWidget(host());
      controller.highlighted = _food;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(_alphas(tester)[1], closeTo(0.7, 0.01));
      await tester.pumpWidget(host());
      await tester.pump(const Duration(milliseconds: 201));
      expect(_alphas(tester), _isLit(0));
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion the fade and '
          'the growth show after one frame', (tester) async {
        final controller = _controller();
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: const Size(800, 600),
              disableAnimations: app,
              reduceMotion: platform,
            ),
            child: _app(
              _pie(controller: controller),
              theme: motionTheme(fast: const Duration(milliseconds: 400)),
            ),
          ),
        );
        controller
          ..highlighted = _food
          ..selected = _travel;
        await tester.pump();
        expect(_alphas(tester), _isLit(0));
        expect(_grown(tester), [1]);
      });
    }

    testWidgets('color-only meaning: under high contrast a selected slice is '
        'thicker, and the card names it', (tester) async {
      await tester.pumpWidget(
        _app(
          _pie(controller: _controller(selected: _travel)),
          isHighContrast: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(_grown(tester), [1]);
      expect(_texts(tester), ['Travel', '7,200']);
    });

    test('contrast in every theme: a faded slice keeps the opacity of the '
        'design, under 3 to 1 for the palest color', () {
      final palest = {
        for (final (name, theme) in [
          ('light', defaultThemeSet.light),
          ('dark', defaultThemeSet.dark!),
          ('high-contrast light', defaultThemeSet.highContrastLight!),
          ('high-contrast dark', defaultThemeSet.highContrastDark!),
        ])
          name: [
            for (final color in ColorEnum.values)
              contrastRatio(
                Color.alphaBlend(
                  theme.color.icon.color[color]!.withValues(
                    alpha: chartFadedOpacity,
                  ),
                  theme.color.background.defaults.normal,
                ),
                theme.color.background.defaults.normal,
              ),
          ].reduce(math.min),
      };
      expect(palest, {
        'light': closeTo(1.52, 0.01),
        'dark': closeTo(1.94, 0.01),
        'high-contrast light': closeTo(1.52, 0.01),
        'high-contrast dark': closeTo(1.94, 0.01),
      });
    });
  });

  group('the card', () {
    testWidgets('names the period, when given, then the slice with its dot, '
        'name, and value', (tester) async {
      final controller = _controller()..highlighted = _travel;
      await tester.pumpWidget(
        _app(
          _pie(
            controller: controller,
            periodLabel: 'March 2026',
            formatValue: (value) => '\$$value',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_texts(tester), ['March 2026', 'Travel', r'$7200']);
      expect(find.byKey(const ValueKey('chart-card-swatch')), findsOneWidget);

      await tester.pumpWidget(_app(_pie(controller: controller)));
      await tester.pumpAndSettle();
      expect(_texts(tester), ['Travel', '7,200']);

      await tester.pumpWidget(
        _app(_pie(controller: controller, tooltip: null)),
      );
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      expect(_alphas(tester), _isLit(1));
    });

    final reads =
        <String, Future<void> Function(WidgetTester, StratumChartController)>{
          'a mouse': (tester, _) async =>
              _rest(tester, await _mouse(tester), _over(tester, 1)),
          'a finger': (tester, _) => _tapAt(tester, _over(tester, 1)),
          'a key': (tester, _) async {
            await _press(tester, .tab);
            await _press(tester, .home);
            await _press(tester, .arrowRight);
          },
          'a reader': (tester, _) async {
            await _act(tester, chartReaderNode(tester)!, .increase);
            await _act(tester, chartReaderNode(tester)!, .increase);
          },
          'the app': (tester, controller) async {
            controller.highlighted = _travel;
            await tester.pumpAndSettle();
          },
          'a picked slice': (tester, controller) async {
            controller.selected = _travel;
            await tester.pumpAndSettle();
          },
        };
    for (final MapEntry(key: name, value: read) in reads.entries) {
      testWidgets('stands above the ring, centered on the middle of the slice, '
          'for $name', (tester) async {
        final controller = _controller();
        await tester.pumpWidget(_app(_pie(controller: controller)));
        await read(tester, controller);
        final card = tester.getRect(_card);
        expect(card.center.dx, closeTo(_over(tester, 1).dx, 0.01));
        expect(card.bottom, closeTo(tester.getRect(_subject).top, 0.01));
      });
    }

    testWidgets('shows inside a scroll view, with the middle of the slice in '
        'sight', (tester) async {
      await tester.pumpWidget(
        _app(ListView(children: [Center(child: _pie())])),
      );
      await _tapAt(tester, _over(tester, 1));
      expect(_card, findsOneWidget);
    });
  });

  testWidgets('right to left reads the slice under the finger and turns the '
      'keys around', (tester) async {
    final heard = _Heard();
    await tester.pumpWidget(
      _app(
        _pie(onHeard: heard.call, controller: _controller()),
        direction: TextDirection.rtl,
      ),
    );
    // Travel, on the upper left in left-to-right text, is on the upper right.
    final center = tester.getCenter(_subject);
    final mirrored = Offset(
      2 * center.dx - _over(tester, 1).dx,
      _over(tester, 1).dy,
    );
    await _tapAt(tester, mirrored);
    expect(heard.places, [_travel]);
    expect(tester.getCenter(_card).dx, closeTo(mirrored.dx, 0.01));

    await _tapAt(tester, const Offset(5, 5));
    heard.places.clear();
    await _press(tester, .tab);
    await _press(tester, .arrowLeft);
    await _press(tester, .arrowLeft);
    await _press(tester, .escape);
    await _press(tester, .arrowRight);
    expect(heard.places, [_food, _travel, null, _bills]);
  });

  group('pointers', () {
    testWidgets('pointer and drag: a tap reads what a sideways drag does, and '
        "reaches the app's own parent", (tester) async {
      final heard = _Heard();
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GestureDetector(
            onTap: () => taps++,
            child: _pie(onHeard: heard.call),
          ),
        ),
      );
      final finger = await tester.startGesture(
        _over(tester, 1) - const Offset(30, 0),
      );
      await finger.moveBy(const Offset(25, 0));
      await finger.moveTo(_over(tester, 1));
      await finger.up();
      await tester.pumpAndSettle();
      expect(heard.places, [_travel]);
      expect(taps, 0);

      await _tapAt(tester, const Offset(5, 5));
      await _tapAt(tester, _over(tester, 1));
      expect(heard.places, [_travel, null, _travel]);
      expect(taps, 1);
    });

    testWidgets('a click picks the slice and the same again clears it; one on '
        'the hole changes nothing, and no parent hears a tap', (tester) async {
      final picked = _Heard();
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GestureDetector(
            onTap: () => taps++,
            child: _pie(onPicked: picked.call),
          ),
        ),
      );
      await _tapAt(tester, _over(tester, 2));
      await _tapAt(tester, tester.getCenter(_subject));
      expect(picked.places, [_bills]);
      expect(_grown(tester), [2]);
      await _tapAt(tester, _over(tester, 2));
      expect(picked.places, [_bills, null]);
      expect(taps, 0);
    });

    testWidgets('mouse cursor: a chart that can be picked shows the clickable '
        'cursor, one that only reads the arrow', (tester) async {
      MouseCursor? cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
      await tester.pumpWidget(_app(_pie(onPicked: (_) {})));
      final mouse = await _mouse(tester);
      await _rest(tester, mouse, _over(tester, 1));
      MouseCursor given() => tester
          .widget<MouseRegion>(
            find
                .descendant(
                  of: find.byType(ChartReadLayer),
                  matching: find.byType(MouseRegion),
                )
                .first,
          )
          .cursor;
      expect(given(), WidgetStateMouseCursor.adaptiveClickable);
      expect(
        cursor(),
        WidgetStateMouseCursor.adaptiveClickable.resolve(const {}),
      );
      await tester.pumpWidget(_app(_pie()));
      await _rest(tester, mouse, _over(tester, 2));
      expect(given(), SystemMouseCursors.basic);
      expect(cursor(), SystemMouseCursors.basic);
    });

    testWidgets('target size: a slice thinner than the target is reached by '
        'the keys and by the adjustable node', (tester) async {
      const sliver = StratumChartPlace.slice(1);
      final heard = _Heard();
      await tester.pumpWidget(
        _app(
          _pie(
            slices: const [
              StratumPieSlice(label: 'Most', value: 99, color: ColorEnum.blue),
              StratumPieSlice(label: 'Sliver', value: 1, color: ColorEnum.red),
            ],
            side: 250,
            onHeard: heard.call,
          ),
        ),
      );
      final (path, _) = _drawn(tester).last;
      expect(path.getBounds().shortestSide, lessThan(24));

      await _press(tester, .tab);
      await _press(tester, .end);
      await _press(tester, .escape);
      expect(heard.places, [sliver, null]);

      await _act(tester, chartReaderNode(tester)!, .increase);
      await _act(tester, chartReaderNode(tester)!, .increase);
      expect(heard.places.last, sliver);
      expect(chartReaderNode(tester)!.value, 'Sliver, 1, 1%');
    });
  });

  testWidgets("an entry tied to a slice lights it, and picks it by the pie's "
      'callback', (tester) async {
    final read = _Heard();
    final picked = _Heard();
    final controller = _controller();
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _pie(
              controller: controller,
              onHeard: read.call,
              onPicked: picked.call,
            ),
            StratumChartLegend(
              label: 'Travel',
              color: ColorEnum.teal,
              controller: controller,
              place: _travel,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final entry = find.descendant(
      of: find.byType(StratumChartLegend),
      matching: find.text('Travel'),
    );
    final mouse = await _mouse(tester);
    await _rest(tester, mouse, tester.getCenter(entry));
    expect(_alphas(tester), _isLit(1));
    expect(read.places, [_travel]);

    await _tapAt(tester, tester.getCenter(entry));
    expect(picked.places, [_travel]);
    expect(_grown(tester), [1]);
  });

  group('keys', () {
    testWidgets('keyboard and focus: Tab reaches the chart as one stop and '
        'draws the ring around it', (tester) async {
      await tester.pumpWidget(_app(_pie()));
      expect(focusRingAlpha(tester, _subject), 0);
      await _press(tester, .tab);
      expect(focusRingAlpha(tester, _subject), greaterThan(0));
      expect(focusRingIsInside(tester, _subject), isFalse);
    });

    testWidgets('Home and End read the ends, Enter picks the slice read, and '
        'Escape clears it, then the pick', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      await tester.pumpWidget(
        _app(_pie(onHeard: read.call, onPicked: picked.call)),
      );
      await _press(tester, .tab);
      await _press(tester, .end);
      await _press(tester, .home);
      await _press(tester, .enter);
      expect(read.places, [_bills, _food]);
      expect(picked.places, [_food]);
      await _press(tester, .escape);
      await _press(tester, .escape);
      expect(read.places, [_bills, _food, null]);
      expect(picked.places, [_food, null]);
    });

    testWidgets('Up, Down, and an unused Enter go on', (tester) async {
      final heard = _Heard();
      final left = <LogicalKeyboardKey>[];
      await tester.pumpWidget(
        _app(
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent) left.add(event.logicalKey);
              return KeyEventResult.ignored;
            },
            child: _pie(onHeard: heard.call),
          ),
        ),
      );
      await _press(tester, .tab);
      await _press(tester, .home);
      left.clear();
      const passed = <LogicalKeyboardKey>[.arrowUp, .arrowDown, .enter];
      for (final key in passed) {
        await _press(tester, key);
      }
      expect(left, passed);
      expect(heard.places, [_food]);
    }, semanticsEnabled: false);

    testWidgets('focus that leaves clears the slice the keys read, and the '
        'selected one stays', (tester) async {
      final heard = _Heard();
      final next = FocusNode();
      addTearDown(next.dispose);
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _pie(
                controller: _controller(selected: _food),
                onHeard: heard.call,
              ),
              Focus(focusNode: next, child: const SizedBox(height: 40)),
            ],
          ),
        ),
      );
      await _press(tester, .tab);
      await _press(tester, .end);
      expect(_alphas(tester), _isLit(2));
      await _press(tester, .tab);
      expect(next.hasFocus, isTrue);
      expect(heard.places, [_bills, null]);
      expect(_alphas(tester), _isLit(0));
    });

    testWidgets('with showHover off nothing reads; with a selection callback '
        'the keys move the lit slice and Enter picks it, with no card', (
      tester,
    ) async {
      final read = _Heard();
      final picked = _Heard();
      await tester.pumpWidget(_app(_pie(showHover: false, onHeard: read.call)));
      await _tapAt(tester, _over(tester, 1));
      await _press(tester, .tab);
      await _press(tester, .home);
      expect(_alphas(tester), _isLit(null));
      expect(chartReaderNode(tester), isNull);

      await tester.pumpWidget(
        _app(_pie(showHover: false, onHeard: read.call, onPicked: picked.call)),
      );
      await _press(tester, .tab);
      await _press(tester, .end);
      expect(_alphas(tester), _isLit(2));
      expect(_grown(tester), isEmpty);
      await _press(tester, .enter);
      expect(picked.places, [_bills]);
      expect(_grown(tester), [2]);
      expect(read.places, isEmpty);
      expect(_card, findsNothing);
    });
  });

  group('screen reader:', () {
    testWidgets("the adjustable node speaks Food, 12,000, 50%, and a slice's "
        'own node selects it and says selected', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      await tester.pumpWidget(
        _app(
          _pie(
            readerLabel: 'Spending',
            onHeard: read.call,
            onPicked: picked.call,
          ),
        ),
      );
      SemanticsNode reader() => chartReaderNode(tester)!;
      expect(reader().label, 'Spending');
      expect(reader().value, 'Food to Bills');
      await _act(tester, reader(), .increase);
      expect(reader().value, 'Food, 12,000, 50%');
      expect(read.places, [_food]);
      await _act(tester, reader(), .tap);
      expect(reader().flagsCollection.isSelected, Tristate.isTrue);

      SemanticsNode travel() => _sliceNode(tester, 'Travel, 7,200, 30%');
      expect(travel().flagsCollection.isButton, isTrue);
      expect(travel().flagsCollection.isSelected, Tristate.isFalse);
      await _act(tester, travel(), .tap);
      expect(travel().flagsCollection.isSelected, Tristate.isTrue);
      expect(picked.places, [_food, _travel]);
    });

    testWidgets('the nodes of the slices leave every pointer to the chart', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_pie(onPicked: (_) {})));
      for (final label in [
        'Food, 12,000, 50%',
        'Travel, 7,200, 30%',
        'Bills, 4,800, 20%',
      ]) {
        expect(
          _sliceNode(tester, label).getSemanticsData().hitTestBehavior,
          SemanticsHitTestBehavior.transparent,
        );
      }
    });

    testWidgets('past 32 slices a node of a run neither selects nor says '
        'selected', (tester) async {
      await tester.pumpWidget(
        _app(
          _pie(
            slices: [
              for (var index = 0; index < 33; index++)
                StratumPieSlice(
                  label: 's$index',
                  value: 1,
                  color: ColorEnum.red,
                ),
            ],
            onPicked: (_) {},
          ),
        ),
      );
      final run = _sliceNode(tester, 's31, 1, 3%, s32, 1, 3%');
      expect(run.flagsCollection.isButton, isFalse);
      expect(run.flagsCollection.isSelected, Tristate.none);
      expect(run.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    });
  });

  group('data', () {
    testWidgets('new data without the slice clears it, read or selected, and '
        'the app hears null', (tester) async {
      final read = _Heard();
      final picked = _Heard();
      Widget host(num travel) => _app(
        _pie(
          slices: [
            _slices.first,
            StratumPieSlice(
              label: 'Travel',
              value: travel,
              color: ColorEnum.teal,
            ),
            _slices.last,
          ],
          onHeard: read.call,
          onPicked: picked.call,
        ),
      );
      await tester.pumpWidget(host(7200));
      await _tapAt(tester, _over(tester, 1));
      await tester.pumpWidget(host(7201));
      await tester.pumpAndSettle();
      expect(read.places, [_travel]);
      expect(_texts(tester), ['Travel', '7,201']);

      await tester.pumpWidget(host(0));
      await tester.pumpAndSettle();
      expect(read.places, [_travel, null]);
      expect(picked.places, [_travel, null]);
      expect(_alphas(tester), [1, 1]);
      expect(_card, findsNothing);
    });

    testWidgets('an empty or loading ring reads nothing and is no stop', (
      tester,
    ) async {
      final heard = _Heard();
      for (final (slices, loading) in [
        (_slices, true),
        (const <StratumPieSlice>[], false),
      ]) {
        var taps = 0;
        await tester.pumpWidget(
          _app(
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: _pie(
                slices: slices,
                loading: loading,
                onHeard: heard.call,
                onPicked: heard.call,
              ),
            ),
          ),
        );
        await tester.tapAt(_over(tester, 1));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(taps, 1);
        expect(heard.places, isEmpty);
        expect(focusRingAlpha(tester, _subject), 0);
        expect(chartReaderNode(tester), isNull);
      }
    });
  });

  test('an empty period or reader label asserts', () {
    expect(
      () => StratumPieChart(slices: const [], periodLabel: ''),
      throwsAssertionError,
    );
    expect(
      () => StratumPieChart(slices: const [], readerLabel: ''),
      throwsAssertionError,
    );
  });
}
