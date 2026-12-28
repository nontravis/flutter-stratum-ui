import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_point_label.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_point_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_mark_probe.dart';
import 'chart_painted_text.dart';
import 'chart_reading_probe.dart';

/// Ten days, each a tenth of the plot across.
const _dayCount = 10;
const _chartWidth = 400.0;

/// The room between a card and the line or the band beside it.
const _lineGap = 12.0;
const _bandGap = 4.0;

DateTime _day(int index) => DateTime(2026, 1, 1 + index);

StratumChartPlace _date(int index) => StratumChartPlace.date(_day(index));

StratumLineSeries _series(
  Map<int, num> values, {
  String? label = 'Sales',
  ColorEnum color = ColorEnum.brand,
  Map<int, String> pinned = const {},
}) => StratumLineSeries(
  label: label,
  color: color,
  points: [
    for (final MapEntry(key: day, :value) in values.entries)
      StratumLinePoint(
        date: _day(day),
        value: value,
        pinnedLabel: switch (pinned[day]) {
          final text? => StratumChartPointLabel(text: text),
          null => null,
        },
      ),
  ],
);

/// A rise by a third from the first day to the third, then a fall.
final StratumLineSeries _sales = _series({0: 3, 2: 4, 7: 2, 9: 3});

Widget _line({
  Key? key,
  List<StratumLineSeries>? series,
  StratumChartController? controller,
  StratumChartTooltip? tooltip = const StratumChartTooltip(),
  StratumChartLayout layout = StratumChartLayout.full,
  bool showHover = true,
  num? compareValue,
  String Function(num value)? formatValue,
  ValueChanged<StratumChartHit?>? onHeard,
  double width = _chartWidth,
}) => SizedBox(
  width: width,
  child: StratumLineChart(
    key: key,
    series: series ?? [_sales],
    from: _day(0),
    to: _day(_dayCount - 1),
    layout: layout,
    compareValue: compareValue,
    formatValue: formatValue,
    controller: controller,
    showHover: showHover,
    tooltip: tooltip,
    onHighlightChanged: onHeard,
  ),
);

Widget _bars(
  List<StratumBar> bars, {
  StratumChartController? controller,
  String? seriesLabel,
  String? downSeriesLabel,
}) => SizedBox(
  width: _chartWidth,
  child: StratumBarChart(
    bars: bars,
    from: _day(0),
    to: _day(_dayCount - 1),
    seriesLabel: seriesLabel,
    downSeriesLabel: downSeriesLabel,
    controller: controller,
  ),
);

StratumChartController _controller({StratumChartPlace? read}) {
  final controller = StratumChartController()..highlighted = read;
  addTearDown(controller.dispose);
  return controller;
}

final Finder _card = find.byType(ChartCard);

/// The lines of the card, top to bottom, its rows from the start on.
List<String> _texts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: _card, matching: find.byType(Text)),
  ))
    text.data!,
];

Color _colorOf(WidgetTester tester, String text) => tester
    .widget<Text>(find.descendant(of: _card, matching: find.text(text)))
    .style!
    .color!;

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.ancestor(of: _card, matching: find.byType(FadeTransition)).first,
    )
    .opacity
    .value;

/// The point of the plot over [day], half way down.
Offset _over(WidgetTester tester, double day, {Finder? chart}) {
  final plot = chartPlotRect(tester, chart: chart);
  return Offset(plot.left + plot.width * day / _dayCount, plot.center.dy);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// The chart with the card of day [day] shown at rest.
Future<StratumChartController> _pumpReading(
  WidgetTester tester,
  Widget Function(StratumChartController controller) chart, {
  int day = 2,
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  final controller = _controller(read: _date(day));
  await tester.pumpWidget(
    themedHost(chart(controller), theme: theme, textDirection: textDirection),
  );
  await tester.pumpAndSettle();
  return controller;
}

/// An app with a [navigator], [home] on its first page.
Widget _app(GlobalKey<NavigatorState> navigator, Widget home) =>
    StratumThemeApplication(
      themes: StratumThemeSet(light: fakeTheme),
      themeMode: ThemeMode.light,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Navigator(key: navigator, onGenerateRoute: (_) => _route(home)),
      ),
    );

Route<void> _route(Widget page) =>
    PageRouteBuilder<void>(pageBuilder: (_, _, _) => Center(child: page));

/// A page that holds the focus and adds each key it gets to [keys].
Widget _keyPage(List<LogicalKeyboardKey> keys, {required Widget child}) =>
    Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent) keys.add(event.logicalKey);
        return KeyEventResult.handled;
      },
      child: child,
    );

/// A finger reads a day on [first], then [second] comes under a mouse that
/// rests where the same day will be.
Future<TestGesture> _readUnderRestingMouse(
  WidgetTester tester,
  List<LogicalKeyboardKey> keys, {
  required Widget first,
  required Widget second,
}) async {
  const firstKey = Key('first slot');
  const secondKey = Key('second slot');
  Widget host({required bool showsSecond}) => themedHost(
    _keyPage(
      keys,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(key: firstKey, height: 280, child: first),
          SizedBox(
            key: secondKey,
            width: _chartWidth,
            height: 280,
            child: showsSecond ? second : null,
          ),
        ],
      ),
    ),
  );
  await tester.pumpWidget(host(showsSecond: true));
  final under = _over(tester, 2, chart: find.byKey(secondKey));
  await tester.pumpWidget(host(showsSecond: false));
  final mouse = await _mouse(tester);
  await mouse.moveTo(under);
  await tester.tapAt(_over(tester, 2, chart: find.byKey(firstKey)));
  await tester.pumpAndSettle();
  expect(_card, findsOneWidget);

  await tester.pumpWidget(host(showsSecond: true));
  await tester.pumpAndSettle();
  return mouse;
}

final _themes = <String, StratumThemeData>{
  'light': defaultThemeSet.light,
  'dark': defaultThemeSet.dark!,
  'high contrast light': defaultThemeSet.highContrastLight!,
  'high contrast dark': defaultThemeSet.highContrastDark!,
};

void main() {
  group('the card shows', () {
    testWidgets('the date, a row for each series, and the change', (
      tester,
    ) async {
      final controller = await _pumpReading(
        tester,
        (controller) => _line(controller: controller),
      );
      final colors = fakeTheme.color.text;
      expect(_texts(tester), ['Jan 3, 2026', 'Sales', '4', '+33.33%']);
      expect(_colorOf(tester, 'Jan 3, 2026'), colors.defaults.secondary);
      expect(_colorOf(tester, '+33.33%'), colors.color.positive);

      controller.highlighted = _date(7);
      await tester.pump();
      expect(_texts(tester), ['Jan 8, 2026', 'Sales', '2', '−33.33%']);
      expect(_colorOf(tester, '−33.33%'), colors.color.negative);

      controller.highlighted = _date(9);
      await tester.pump();
      expect(_texts(tester).last, '0.00%');
      expect(_colorOf(tester, '0.00%'), colors.defaults.primary);

      controller.highlighted = _date(0);
      await tester.pump();
      expect(_texts(tester), [
        'Jan 1, 2026',
        'Sales',
        '3',
      ], reason: 'the start has no change from itself');
    });

    testWidgets('of several series those with a value there, and no change', (
      tester,
    ) async {
      final controller = await _pumpReading(
        tester,
        (controller) => _line(
          series: [
            _sales,
            _series({2: 9}, label: 'Orders', color: ColorEnum.orange),
          ],
          controller: controller,
        ),
      );
      expect(_texts(tester), ['Jan 3, 2026', 'Sales', '4', 'Orders', '9']);
      Color? swatch(int index) => tester
          .widget<ContainerLayout>(
            find.byKey(const ValueKey('chart-card-swatch')).at(index),
          )
          .style
          ?.backgroundColor;
      expect(swatch(0), fakeTheme.color.icon.color[ColorEnum.brand]);
      expect(swatch(1), fakeTheme.color.icon.color[ColorEnum.orange]);

      controller.highlighted = _date(7);
      await tester.pump();
      expect(_texts(tester), ['Jan 8, 2026', 'Sales', '2']);
    });

    for (final (language, day, morning) in [
      ('en', 'Jan 3, 2026', '9:00'),
      ('th', '3 ม.ค. 2569', '09:00'),
    ]) {
      testWidgets('in $language the time of day when two points share a day, '
          'and the date alone when two lines share their dates', (
        tester,
      ) async {
        StratumLineSeries hours(List<DateTime> dates) => StratumLineSeries(
          color: ColorEnum.brand,
          points: [
            for (final date in dates) StratumLinePoint(date: date, value: 1),
          ],
        );
        final midnight = _day(2);
        final nine = midnight.add(const Duration(hours: 9));
        final controller = _controller(read: StratumChartPlace.date(nine));
        Widget host(List<StratumLineSeries> series) => themedHost(
          chartInLocale(
            language,
            _line(series: series, controller: controller),
          ),
        );
        await tester.pumpWidget(
          host([
            hours([midnight, nine]),
          ]),
        );
        await tester.pumpAndSettle();
        expect(_texts(tester).first, startsWith('$day $morning'));

        await tester.pumpWidget(
          host([
            hours([nine]),
            hours([nine]),
          ]),
        );
        await tester.pumpAndSettle();
        expect(_texts(tester).first, day);
      });
    }

    testWidgets("a bar's label at its head, and two rows for a two-way bar", (
      tester,
    ) async {
      final controller = _controller(read: const StratumChartPlace.bar(0));
      await tester.pumpWidget(
        themedHost(
          _bars(
            const [
              StratumBar(label: 'May', value: 7000, downValue: 4000),
              StratumBar(label: 'June', value: 5),
            ],
            seriesLabel: 'Income',
            downSeriesLabel: 'Expense',
            controller: controller,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_texts(tester), ['May', 'Income', '7,000', 'Expense', '4,000']);

      controller.highlighted = const StratumChartPlace.bar(1);
      await tester.pump();
      expect(_texts(tester), ['June', 'Income', '5']);
    });

    testWidgets('a series with no name by its dot and value', (tester) async {
      await _pumpReading(
        tester,
        (controller) => _line(
          series: [
            _series({0: 0, 2: 4}, label: null),
          ],
          controller: controller,
        ),
      );
      expect(_texts(tester), ['Jan 3, 2026', '4']);
      expect(find.byKey(const ValueKey('chart-card-swatch')), findsOneWidget);
    });

    testWidgets('the change from the compare value with no change marker '
        'shown', (tester) async {
      final controller = await _pumpReading(
        tester,
        (controller) => _line(controller: controller, compareValue: 2),
      );
      expect(_texts(tester).last, '+100.00%');

      controller.highlighted = _date(0);
      await tester.pump();
      expect(_texts(tester).last, '+50.00%');
    });

    testWidgets('the new values of the item at once, and the last ones while '
        'it fades out', (tester) async {
      final controller = await _pumpReading(
        tester,
        (controller) => _line(controller: controller),
      );
      await tester.pumpWidget(
        themedHost(
          _line(
            series: [
              _series({0: 3, 2: 6}),
            ],
            controller: controller,
          ),
        ),
      );
      expect(_texts(tester), ['Jan 3, 2026', 'Sales', '6', '+100.00%']);

      controller.highlighted = null;
      await tester.pump();
      expect(_texts(tester), ['Jan 3, 2026', 'Sales', '6', '+100.00%']);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
    });
  });

  group('the place of the card', () {
    testWidgets('is beside the item for a mouse on a full chart', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_line()));
      final plot = chartPlotRect(tester);
      final mouse = await _mouse(tester);

      await mouse.moveTo(_over(tester, 2));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(_card),
        offsetMoreOrLessEquals(
          Offset(_over(tester, 2).dx + _lineGap, plot.top),
        ),
      );

      await mouse.moveTo(_over(tester, 7));
      await tester.pump();
      expect(
        tester.getTopRight(_card),
        offsetMoreOrLessEquals(
          Offset(_over(tester, 7).dx - _lineGap, plot.top),
        ),
      );
    });

    testWidgets("keeps off a bar's band, not off its whole place", (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _bars(const [
            StratumBar(label: 'a', value: 1),
            StratumBar(label: 'b', value: 2),
          ], controller: _controller(read: const StratumChartPlace.bar(0))),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(_card).dx,
        moreOrLessEquals(paintedBand(tester)!.box.right + _bandGap),
      );
    });

    for (final (name, kind, layout) in [
      ('a finger', PointerDeviceKind.touch, StratumChartLayout.full),
      (
        'a mouse on a compact chart',
        PointerDeviceKind.mouse,
        StratumChartLayout.compact,
      ),
    ]) {
      testWidgets('is above the plot, centered on the item, for $name', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_line(layout: layout)));
        if (kind == PointerDeviceKind.touch) {
          await tester.tapAt(_over(tester, 7));
        } else {
          await (await _mouse(tester)).moveTo(_over(tester, 7));
        }
        await tester.pumpAndSettle();

        final card = tester.getRect(_card);
        expect(card.bottom, moreOrLessEquals(chartPlotRect(tester).top));
        expect(card.center.dx, moreOrLessEquals(_over(tester, 7).dx));
      });
    }

    testWidgets('mirrors in right-to-left text', (tester) async {
      await _pumpReading(
        tester,
        (controller) => _line(controller: controller),
        textDirection: TextDirection.rtl,
      );
      expect(
        tester.getTopRight(_card).dx,
        moreOrLessEquals(markedX(tester)! - _lineGap),
      );
    });

    testWidgets('has the whole width of the chart, its numbers too', (
      tester,
    ) async {
      final controller = _controller(read: _date(0));
      await tester.pumpWidget(
        themedHost(
          _line(controller: controller, layout: StratumChartLayout.full),
        ),
      );
      await tester.tapAt(_over(tester, 0));
      await tester.pumpAndSettle();

      final chart = tester.getRect(find.byType(StratumLineChart));
      expect(tester.getRect(_card).left, moreOrLessEquals(chart.left));
      expect(chartPlotRect(tester).left, greaterThan(chart.left));
    });
  });

  group('two charts on one controller', () {
    const first = Key('first');
    const second = Key('second');

    Future<TestGesture> readOnFirst(WidgetTester tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        themedHost(
          // A page with a focus, as Escape needs one to be heard.
          FocusScope(
            autofocus: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _line(key: first, controller: controller),
                _line(
                  key: second,
                  controller: controller,
                  series: [
                    _series({0: 1, 2: 8}, label: 'Orders'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 2, chart: find.byKey(first)));
      await tester.pumpAndSettle();
      return mouse;
    }

    testWidgets('show a card each, and neither closes the other', (
      tester,
    ) async {
      final mouse = await readOnFirst(tester);
      expect(_card, findsNWidgets(2));
      expect(_texts(tester), containsAll(['Sales', 'Orders']));

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
    });

    testWidgets('close both on Escape', (tester) async {
      await readOnFirst(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
    });

    testWidgets('stay open when a mouse on one takes over the item a finger '
        'read on the other, and leave Escape to the page once it left', (
      tester,
    ) async {
      final keys = <LogicalKeyboardKey>[];
      final controller = _controller();
      final mouse = await _readUnderRestingMouse(
        tester,
        keys,
        first: _line(controller: controller),
        second: _line(controller: controller),
      );
      expect(_card, findsNWidgets(2));

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(keys, [LogicalKeyboardKey.escape]);
    });
  });

  testWidgets('a card the app closes while it takes the place of another '
      'leaves Escape to the page', (tester) async {
    final keys = <LogicalKeyboardKey>[];
    final controller = _controller();
    await _readUnderRestingMouse(
      tester,
      keys,
      first: _line(
        onHeard: (hit) {
          if (hit == null) controller.highlighted = null;
        },
      ),
      second: _line(controller: controller),
    );
    expect(_card, findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(keys, [LogicalKeyboardKey.escape]);
  });

  group('no card shows', () {
    testWidgets('for a mouse with showHover off, while an item the app sets '
        'as read has its card', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(
        themedHost(_line(controller: controller, showHover: false)),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 2));
      await tester.pumpAndSettle();
      expect(_card, findsNothing);

      controller.selected = _date(7);
      await tester.pumpAndSettle();
      expect(_card, findsNothing, reason: 'nor for one that is only selected');

      controller.highlighted = _date(2);
      await tester.pumpAndSettle();
      expect(_texts(tester).first, 'Jan 3, 2026');
    });

    testWidgets('with a null tooltip, while the marks and the callback work', (
      tester,
    ) async {
      final heard = <StratumChartPlace?>[];
      Widget host(StratumChartTooltip? tooltip) => themedHost(
        _line(tooltip: tooltip, onHeard: (hit) => heard.add(hit?.place)),
      );
      await tester.pumpWidget(host(null));
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 2));
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      expect(markedX(tester), isNotNull);
      expect(heard, [_date(2)]);

      await tester.pumpWidget(host(const StratumChartTooltip()));
      await tester.pumpAndSettle();
      expect(_card, findsOneWidget);
      await tester.pumpWidget(host(null));
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
    });

    testWidgets('with no Overlay above the chart, and nothing throws', (
      tester,
    ) async {
      final controller = _controller(read: _date(2));
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: _line(controller: controller)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await (await _mouse(tester)).moveTo(_over(tester, 7));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(_card, findsNothing);
      expect(controller.highlighted, _date(7));
    });
  });

  testWidgets('an item that is only selected shows its card and leaves Escape '
      'to the page', (tester) async {
    final keys = <LogicalKeyboardKey>[];
    final controller = _controller()..selected = _date(2);
    await tester.pumpWidget(
      themedHost(_keyPage(keys, child: _line(controller: controller))),
    );
    await tester.pumpAndSettle();
    expect(_texts(tester).first, 'Jan 3, 2026');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(keys, [LogicalKeyboardKey.escape]);
    expect(_card, findsOneWidget);
  });

  group('a scroll view', () {
    testWidgets('and a rounded card around the chart do not cut it', (
      tester,
    ) async {
      const frame = Key('frame');
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            key: frame,
            width: _chartWidth,
            height: 400,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ListView(
                controller: scroll,
                children: [
                  _line(
                    controller: _controller(read: _date(2)),
                    layout: StratumChartLayout.compact,
                  ),
                  const SizedBox(height: 2000),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      scroll.jumpTo(40);
      await tester.pumpAndSettle();

      expect(
        tester.getRect(_card).top,
        lessThan(tester.getRect(find.byKey(frame)).top),
      );
      for (
        RenderObject? above = tester.renderObject(_card);
        above != null;
        above = above.parent
      ) {
        expect(above, isNot(isA<RenderClipRRect>()));
        expect(above, isNot(isA<RenderAbstractViewport>()));
      }
    });

    testWidgets('that moves the chart moves the card along, builds its slot '
        'no more, and hides it once the item is out of sight', (tester) async {
      var builds = 0;
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            height: 400,
            child: ListView(
              controller: scroll,
              children: [
                const SizedBox(height: 100),
                Center(
                  child: _line(
                    controller: _controller(read: _date(2)),
                    tooltip: StratumChartTooltip(
                      slotBuilder: (_, _) {
                        builds++;
                        return const SizedBox(height: 10);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final top = tester.getRect(_card).top;
      builds = 0;

      scroll.jumpTo(50);
      await tester.pump();
      await tester.pump();
      expect(tester.getRect(_card).top, moreOrLessEquals(top - 50));
      expect(builds, 0);

      scroll.jumpTo(380);
      await tester.pump();
      await tester.pump();
      expect(_card, findsNothing);

      scroll.jumpTo(50);
      await tester.pumpAndSettle();
      expect(_card, findsOneWidget);
    });
  });

  group('the app', () {
    testWidgets('words the date, the change, and the values, and hides the '
        'date or the change', (tester) async {
      final controller = _controller(read: _date(2));
      Widget host(StratumChartTooltip tooltip) => themedHost(
        _line(
          controller: controller,
          tooltip: tooltip,
          formatValue: (value) => '\$$value',
        ),
      );
      await tester.pumpWidget(
        host(
          StratumChartTooltip(
            formatDate: (date) => 'Day ${date.day}',
            formatChange: (percent) => 'up ${percent.round()}',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_texts(tester), ['Day 3', 'Sales', r'$4', 'up 33']);

      await tester.pumpWidget(
        host(const StratumChartTooltip(showDate: false, showChange: false)),
      );
      await tester.pumpAndSettle();
      expect(_texts(tester), ['Sales', r'$4']);
    });

    testWidgets('fills the slot for each item, and a builder that gives null '
        'shows none', (tester) async {
      final controller = await _pumpReading(
        tester,
        (controller) => _line(
          controller: controller,
          tooltip: StratumChartTooltip(
            slotBuilder: (context, hit) => hit.date == _day(2)
                ? Text('${hit.values.single.value} cups')
                : null,
          ),
        ),
      );
      expect(_texts(tester).last, '4 cups');
      final inner = tester.getRect(_card).deflate(1);
      expect(inner.contains(tester.getCenter(find.text('4 cups'))), isTrue);

      controller.highlighted = _date(7);
      await tester.pump();
      expect(_texts(tester).last, '−33.33%');
    });

    testWidgets('puts a control in the slot, which takes no tap and no focus, '
        'while a mouse over the card reads on', (tester) async {
      var taps = 0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        themedHost(
          _line(
            tooltip: StratumChartTooltip(
              slotBuilder: (_, _) => Focus(
                focusNode: focus,
                child: GestureDetector(
                  onTap: () => taps++,
                  child: const SizedBox(key: Key('control'), height: 40),
                ),
              ),
            ),
          ),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(_over(tester, 2));
      await tester.pumpAndSettle();
      final control = tester.getCenter(find.byKey(const Key('control')));

      focus.requestFocus();
      await tester.tapAt(control);
      await tester.pump();
      expect(taps, 0);
      expect(focus.hasFocus, isFalse);

      await mouse.moveTo(Offset(_over(tester, 7).dx, control.dy));
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(_card));
      await tester.pumpAndSettle();
      expect(markedX(tester), isNot(moreOrLessEquals(_over(tester, 7).dx)));
      expect(_card, findsOneWidget);
    });
  });

  group('the words pinned to the item', () {
    Widget chart(
      StratumChartController controller,
      Map<int, num> values,
      Map<int, String> pinned,
    ) => _line(
      series: [_series(values, pinned: pinned)],
      controller: controller,
    );

    testWidgets('come last when the chart hides them', (tester) async {
      final wide = 'w' * 20;
      final controller = await _pumpReading(
        tester,
        day: 5,
        (controller) => chart(
          controller,
          {0: 0, 3: 5, 4: 5, 5: 5, 9: 10},
          {3: '$wide 1', 4: '$wide 2', 5: '$wide 3'},
        ),
      );
      expect(find.byType(ChartPointWords), findsNWidgets(2));
      expect(_texts(tester).last, '$wide 3');

      controller.highlighted = _date(9);
      await tester.pump();
      expect(_texts(tester).last, isNot(contains(wide)));
    });

    testWidgets('come last when the card covers them on both sides', (
      tester,
    ) async {
      final wide = 'w' * 24;
      final controller = await _pumpReading(
        tester,
        day: 5,
        (controller) => chart(controller, {0: 0, 5: 9, 9: 1}, {5: wide}),
      );
      final words = tester.getRect(find.byType(ChartPointWords));
      expect(tester.getRect(_card).overlaps(words), isTrue);
      expect(_texts(tester).last, wide);

      controller.highlighted = _date(9);
      await tester.pump();
      expect(_texts(tester), isNot(contains(wide)));
    });

    testWidgets('that the card covers build its slot no more while a scroll '
        'moves the chart', (tester) async {
      var builds = 0;
      final wide = 'w' * 24;
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            height: 400,
            child: ListView(
              controller: scroll,
              children: [
                const SizedBox(height: 100),
                Center(
                  child: _line(
                    series: [
                      _series({0: 0, 5: 9, 9: 1}, pinned: {5: wide}),
                    ],
                    controller: _controller(read: _date(5)),
                    tooltip: StratumChartTooltip(
                      slotBuilder: (_, _) {
                        builds++;
                        return const SizedBox(height: 10);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_texts(tester).last, wide);
      builds = 0;

      scroll.jumpTo(50);
      await tester.pump();
      await tester.pump();
      expect(_texts(tester).last, wide);
      expect(builds, 0);
    });

    testWidgets('leave out those of another line that still show', (
      tester,
    ) async {
      final wide = 'w' * 24;
      final controller = _controller(read: _date(5));
      await tester.pumpWidget(
        themedHost(
          _line(
            series: [
              _series({0: 0, 5: 9}, pinned: {5: wide}),
              _series({0: 0, 5: 1}, label: 'Orders', pinned: {5: 'Refund'}),
            ],
            controller: controller,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_texts(tester).last, wide);
      expect(_texts(tester), isNot(contains('Refund')));
    });

    testWidgets('stay out of the card while they show', (tester) async {
      await _pumpReading(
        tester,
        day: 5,
        (controller) => chart(controller, {0: 0, 5: 1, 9: 10}, {5: 'Refund'}),
      );
      final words = tester.getRect(find.byType(ChartPointWords));
      expect(tester.getRect(_card).overlaps(words), isFalse);
      expect(_texts(tester), isNot(contains('Refund')));
    });
  });

  testWidgets('screen reader: the card adds no semantics', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = _controller();
    await tester.pumpWidget(
      themedHost(
        _line(
          controller: controller,
          tooltip: StratumChartTooltip(
            slotBuilder: (_, _) => const Text('detail'),
          ),
        ),
      ),
    );
    final before = chartReadingPoints(tester);

    controller.highlighted = _date(2);
    await tester.pumpAndSettle();
    expect(_card, findsOneWidget);
    expect(chartReadingPoints(tester), before);
    expect(find.bySemanticsLabel(RegExp('detail|33.33%')), findsNothing);
    handle.dispose();
  });

  testWidgets('a route popped under an open card leaves nothing on screen', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(_app(navigator, const SizedBox.expand()));
    navigator.currentState!.push(_route(_line()));
    await tester.pumpAndSettle();
    await (await _mouse(tester)).moveTo(_over(tester, 2));
    await tester.pumpAndSettle();
    expect(_card, findsOneWidget);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_card, findsNothing);
  });

  group('another tooltip that opens', () {
    late StratumOverlayController hint;

    Widget host({StratumChartController? controller}) => themedHost(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _line(controller: controller),
          AnchoredOverlay(
            controller: hint,
            side: StratumOverlaySide.bottom,
            overlayBuilder: (_, _, _) => const Text('hint'),
            child: const SizedBox(width: 40, height: 20),
          ),
        ],
      ),
    );

    setUp(() {
      hint = StratumOverlayController();
      addTearDown(hint.dispose);
    });

    testWidgets("takes the place of a card the chart's own input opened, and "
        'the item clears', (tester) async {
      await tester.pumpWidget(host());
      await (await _mouse(tester)).moveTo(_over(tester, 2));
      await tester.pumpAndSettle();

      hint.open();
      await tester.pumpAndSettle();
      expect(find.text('hint'), findsOneWidget);
      expect(_card, findsNothing);
      expect(markedX(tester), isNull);
    });

    testWidgets('leaves a card the app set', (tester) async {
      await tester.pumpWidget(host(controller: _controller(read: _date(2))));
      await tester.pumpAndSettle();

      hint.open();
      await tester.pumpAndSettle();
      expect(find.text('hint'), findsOneWidget);
      expect(_card, findsOneWidget);
    });
  });

  testWidgets("the fade lasts the theme's fast level", (tester) async {
    final controller = _controller();
    await tester.pumpWidget(
      themedHost(
        _line(controller: controller),
        theme: motionTheme(fast: const Duration(milliseconds: 400)),
      ),
    );
    controller.highlighted = _date(2);
    await tester.pump();
    await tester.pump();
    expect(_opacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 200));
    expect(_opacity(tester), closeTo(0.5, 0.01));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_opacity(tester), 1);

    controller.highlighted = _date(7);
    await tester.pump();
    expect(_opacity(tester), 1, reason: 'it jumps from item to item');
    expect(
      tester.getTopRight(_card).dx,
      moreOrLessEquals(markedX(tester)! - _lineGap),
    );

    controller.highlighted = null;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_opacity(tester), closeTo(0.5, 0.01));
    await tester.pump(const Duration(milliseconds: 201));
    await tester.pump();
    expect(_card, findsNothing);
  });

  testWidgets('reduced motion: the card shows and goes at once, in its place', (
    tester,
  ) async {
    final controller = _controller();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(800, 600),
          disableAnimations: true,
        ),
        child: themedHost(_line(controller: controller)),
      ),
    );
    controller.highlighted = _date(2);
    await tester.pump();
    final first = tester.getRect(_card);
    expect(_opacity(tester), 1);
    await tester.pumpAndSettle();
    expect(tester.getRect(_card), first);

    controller.highlighted = null;
    await tester.pump();
    expect(_card, findsNothing);
  });

  testWidgets('text scale: at twice the size the names wrap and the card '
      'grows', (tester) async {
    Future<Rect> cardAt(double scale) async {
      final controller = _controller(read: _date(2));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(800, 600),
            textScaler: TextScaler.linear(scale),
          ),
          child: themedHost(
            _line(
              width: 300,
              series: [
                _series({0: 3, 2: 1234567}, label: 'Sales of the north'),
              ],
              controller: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      return tester.getRect(_card);
    }

    final single = await cardAt(1);
    final twice = await cardAt(2);
    expect(twice.height, greaterThan(single.height * 2));
    expect(twice.width, lessThanOrEqualTo(300));
    for (final text in ['Sales of the north', '1,234,567']) {
      final box = tester.getRect(
        find.descendant(of: _card, matching: find.text(text)),
      );
      expect(twice.expandToInclude(box), twice, reason: text);
    }
  });

  testWidgets('contrast and labels: the text of the card reads on it', (
    tester,
  ) async {
    final theme = defaultThemeSet.light;
    await _pumpReading(
      tester,
      (controller) => _line(controller: controller),
      theme: theme,
    );
    expect(
      lowContrastText(
        theme.color.background.control.popover,
        within: _card,
        except: listedTextGaps(theme),
      ),
      isEmpty,
    );
  });

  testWidgets('contrast in every theme: text meets 4.5:1 and the row mark 3:1 '
      'but for the pairs listed', (tester) async {
    final misses = <String, String>{};
    for (final MapEntry(key: name, value: theme) in _themes.entries) {
      final fill = Color.alphaBlend(
        theme.color.background.control.popover,
        theme.color.background.defaults.normal,
      );
      final texts = theme.color.text;
      for (final (part, color, least) in [
        ('date', texts.defaults.secondary, 4.5),
        ('name and value', texts.defaults.primary, 4.5),
        ('rise', texts.color.positive, 4.5),
        ('fall', texts.color.negative, 4.5),
        for (final color in ColorEnum.values)
          ('mark ${color.name}', theme.color.icon.color[color]!, 3.0),
      ]) {
        final ratio = contrastRatio(Color.alphaBlend(color, fill), fill);
        if (ratio < least) misses['$name $part'] = ratio.toStringAsFixed(2);
      }
    }
    expect(misses, _faintPairs);
  });

  testWidgets('color-only meaning: a rise and a fall have a sign, and each '
      'mark a name beside it', (tester) async {
    final controller = await _pumpReading(
      tester,
      (controller) => _line(controller: controller),
    );
    expect(_texts(tester), containsAllInOrder(['Sales', '+33.33%']));
    controller.highlighted = _date(7);
    await tester.pump();
    expect(_texts(tester), containsAllInOrder(['Sales', '−33.33%']));
  });

  testWidgets('theme look: the card takes the colors of the theme', (
    tester,
  ) async {
    for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
      await _pumpReading(
        tester,
        (controller) => _line(controller: controller),
        theme: theme,
      );
      final card = Offset.zero & tester.getSize(_card);
      expect(
        tester.renderObject(_card),
        paints
          ..rrect(color: theme.shadow.level3.first.color)
          ..rrect(color: theme.shadow.level3.last.color)
          ..rrect(
            rrect: RRect.fromRectAndRadius(card, const Radius.circular(12)),
            color: theme.color.background.control.popover,
          ),
      );
      expect(
        _colorOf(tester, 'Jan 3, 2026'),
        theme.color.text.defaults.secondary,
      );
      expect(tester.getSize(_card).width, greaterThanOrEqualTo(128));
    }
  });
}

/// The pairs under their ratio on the card, in the colors the design draws.
const _faintPairs = {'light date': '3.98'};
