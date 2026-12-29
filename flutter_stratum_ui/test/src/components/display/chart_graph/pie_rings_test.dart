import 'dart:math' as math;
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_detail.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_pie_center.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/engine/donut_plot.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_painted_text.dart';
import 'chart_reading_probe.dart';

const _travel = StratumPieSlice(
  label: 'Travel',
  value: 7200,
  color: ColorEnum.teal,
  parts: [
    StratumChartPart(label: 'Fuel', value: 4320),
    StratumChartPart(label: 'Train', value: 2880),
  ],
);
const _bills = StratumPieSlice(
  label: 'Bills',
  value: 4800,
  color: ColorEnum.violet,
);

StratumPieSlice _food({List<StratumChartPart> eatingOut = const []}) =>
    StratumPieSlice(
      label: 'Food',
      value: 12000,
      color: ColorEnum.blue,
      icon: const Icon(Icons.restaurant),
      parts: [
        const StratumChartPart(label: 'Groceries', value: 6000),
        StratumChartPart(label: 'Eating out', value: 4080, parts: eatingOut),
        const StratumChartPart(label: 'Coffee', value: 1920),
      ],
    );

/// 24,000 in all. The parts of Food and of Travel stand in a second ring, and
/// Bills has none. Food, Groceries, Eating out, Coffee, Travel, Fuel, Train,
/// Bills are the items in outline order.
final List<StratumPieSlice> _twoRings = [_food(), _travel, _bills];

/// [_twoRings] with Eating out split once more.
final List<StratumPieSlice> _threeRings = [
  _food(
    eatingOut: const [
      StratumChartPart(label: 'Restaurants', value: 2400),
      StratumChartPart(label: 'Delivery', value: 1680),
    ],
  ),
  _travel,
  _bills,
];

const _side = 350.0;

/// The middle of each ring as its distance from the center: the rings run from
/// 175 to 147, from 138.95 to 110.95, and from 102.9 to 74.9.
const _ringMiddles = [161.0, 125.0, 89.0];

/// Degrees near the middle of each item, clockwise from three o'clock.
const _nearGroceries = 45.0;
const _nearRestaurants = 108.0;
const _nearEatingOut = 120.0;
const _nearFuel = 210.0;
const _nearBills = 324.0;

const _foodPlace = StratumChartPlace.slice(0);
const _groceries = StratumChartPlace.slice(0, part: 0);
const _eatingOut = StratumChartPlace.slice(0, part: 1);
const _restaurants = StratumChartPlace.slice(0, part: 1, subpart: 0);
const _travelPlace = StratumChartPlace.slice(1);
const _fuel = StratumChartPlace.slice(1, part: 0);
const _billsPlace = StratumChartPlace.slice(2);

class _Heard {
  final List<StratumChartPlace?> places = [];

  void call(StratumChartHit? hit) => places.add(hit?.place);
}

Widget _pie(
  List<StratumPieSlice> slices, {
  StratumChartController? controller,
  StratumPieDetail detail = StratumPieDetail.center,
  ValueChanged<StratumChartHit?>? onHeard,
  ValueChanged<StratumChartHit?>? onPicked,
}) => StratumPieChart(
  slices: slices,
  customSize: _side,
  controller: controller,
  detail: detail,
  onHighlightChanged: onHeard,
  onSelectionChanged: onPicked,
);

/// [child] on the one page of an app, with its default keys and focus.
Widget _app(
  Widget child, {
  StratumThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) => StratumThemeApplication(
  themes: StratumThemeSet(light: theme ?? fakeTheme),
  themeMode: ThemeMode.light,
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

final Finder _subject = find.byType(StratumPieChart);
final Finder _card = find.byType(ChartCard);

/// The slices drawn, ring by ring from the outer one, each with its color.
List<(Path, Color)> _drawn(WidgetTester tester) {
  final slices = <(Path, Color)>[];
  expect(
    tester.renderObject(
      find.descendant(
        of: find.byType(DonutPlot),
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

/// The point at [degrees] and [radius] from the center of the plot, moved
/// [across] px clockwise off that line.
Offset _on(double degrees, double radius, {double across = 0}) {
  final angle = degrees * math.pi / 180;
  return const Offset(_side / 2, _side / 2) +
      Offset.fromDirection(angle, radius) +
      Offset.fromDirection(angle + math.pi / 2, across);
}

/// The index in [_drawn] of the slice at a point of the plot, or null for none.
int? _sliceAt(WidgetTester tester, Offset point) {
  final index = _drawn(tester).indexWhere((slice) => slice.$1.contains(point));
  return index < 0 ? null : index;
}

/// The items drawn in full, as indexes in [_drawn]; the others are at 40 %.
Set<int> _lit(WidgetTester tester) {
  final lit = <int>{};
  for (final (index, (_, color)) in _drawn(tester).indexed) {
    if (color.a > 0.99) {
      lit.add(index);
    } else {
      expect(color.a, closeTo(0.4, 0.001));
    }
  }
  return lit;
}

/// The point of the page at [degrees] in the middle of [ring].
Offset _over(WidgetTester tester, double degrees, int ring) =>
    tester.getTopLeft(_subject) + _on(degrees, _ringMiddles[ring]);

Future<void> _tap(WidgetTester tester, Offset at) async {
  await tester.tapAt(at);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

StratumChartController _controller({
  StratumChartPlace? highlighted,
  StratumChartPlace? selected,
}) {
  final controller = StratumChartController(selected: selected)
    ..highlighted = highlighted;
  addTearDown(controller.dispose);
  return controller;
}

List<String?> _textsIn(WidgetTester tester, Finder parent) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: parent, matching: find.byType(Text)),
  ))
    text.data,
];

final Map<String, StratumThemeData> _themes = {
  'light': defaultThemeSet.light,
  'dark': defaultThemeSet.dark!,
  'high-contrast light': defaultThemeSet.highContrastLight!,
  'high-contrast dark': defaultThemeSet.highContrastDark!,
};

void main() {
  group('the rings', () {
    testWidgets('the outer ring holds the categories and each ring inward the '
        'parts', (tester) async {
      await tester.pumpWidget(_app(_pie(_threeRings)));

      expect(_drawn(tester), hasLength(10));
      for (final (degrees, slices) in [
        (_nearGroceries, [0, 3, null]),
        (_nearRestaurants, [0, 4, 8]),
        (138.0, [0, 4, 9]),
        (165.0, [0, 5, null]),
        (_nearFuel, [1, 6, null]),
        (265.0, [1, 7, null]),
        (_nearBills, [2, null, null]),
      ]) {
        expect(
          [
            for (final radius in _ringMiddles)
              _sliceAt(tester, _on(degrees, radius)),
          ],
          slices,
          reason: '$degrees',
        );
      }
      for (final (radius, slice) in [
        (174.5, 0),
        (147.5, 0),
        (146.5, null),
        (139.4, null),
        (138.5, 4),
        (111.4, 4),
        (110.5, null),
        (103.4, null),
        (102.4, 8),
        (75.4, 8),
        (74.4, null),
      ]) {
        expect(_sliceAt(tester, _on(108, radius)), slice, reason: '$radius');
      }
    });

    testWidgets('the edges of a category and of its outer parts lie half a gap '
        'from one line through the center', (tester) async {
      await tester.pumpWidget(_app(_pie(_twoRings)));

      // Half of 2.3 % of the side is 4.025 px.
      for (final degrees in [180.0, 288.0]) {
        for (final radius in _ringMiddles.take(2)) {
          bool isDrawn(double across) =>
              _sliceAt(tester, _on(degrees, radius, across: across)) != null;
          final reason = 'at $degrees, $radius from the center';
          expect(isDrawn(-3.9), isFalse, reason: reason);
          expect(isDrawn(-4.15), isTrue, reason: reason);
          // Bills has no part beside the last one of Travel.
          final hasNext = degrees == 180 || radius == _ringMiddles.first;
          expect(isDrawn(3.9), isFalse, reason: reason);
          expect(isDrawn(4.15), hasNext, reason: reason);
        }
      }
    });

    testWidgets('a part too thin for the gap on the third ring narrows it on '
        'every ring, so the edges stay on one line', (tester) async {
      await tester.pumpWidget(
        _app(
          _pie([
            StratumPieSlice(
              label: 'Food',
              value: 40,
              color: ColorEnum.blue,
              parts: [
                const StratumChartPart(label: 'Groceries', value: 39),
                StratumChartPart(
                  label: 'Snacks',
                  value: 1,
                  parts: List.filled(
                    10,
                    const StratumChartPart(label: 'Snack', value: 0.1),
                  ),
                ),
              ],
            ),
            const StratumPieSlice(
              label: 'Bills',
              value: 60,
              color: ColorEnum.violet,
            ),
          ]),
        ),
      );

      // Each snack draws 3 of 129 parts, which leaves a gap of 7.51 px at the
      // outer edge of the third ring, less than 2.3 % of the side.
      const endOfFood = 360 * 69 / 129;
      for (final radius in _ringMiddles) {
        bool isDrawn(double across) =>
            _sliceAt(tester, _on(endOfFood, radius, across: across)) != null;
        expect(isDrawn(-3.65), isFalse, reason: '$radius from the center');
        expect(isDrawn(-3.87), isTrue, reason: '$radius from the center');
      }
    });

    testWidgets('a fourth level stops a debug build', (tester) async {
      await tester.pumpWidget(
        _app(
          _pie([
            _food(
              eatingOut: const [
                StratumChartPart(
                  label: 'Restaurants',
                  value: 4080,
                  parts: [StratumChartPart(label: 'Lunch', value: 4080)],
                ),
              ],
            ),
          ]),
        ),
      );

      expect(tester.takeException(), isAssertionNaming('Restaurants'));
    });

    testWidgets('a present pie with no parts draws as before', (tester) async {
      await tester.pumpWidget(
        _app(
          _pie(const [
            StratumPieSlice(label: 'a', value: 3, color: ColorEnum.blue),
            StratumPieSlice(label: 'b', value: 1, color: ColorEnum.teal),
          ]),
        ),
      );

      expect(_drawn(tester), hasLength(2));
      for (final (radius, slice) in [
        (174.5, 0),
        (140.5, 0),
        (139.5, null),
        (125.0, null),
      ]) {
        expect(_sliceAt(tester, _on(90, radius)), slice, reason: '$radius');
      }
      // Half of 3 % of the side is 5.25 px.
      expect(_sliceAt(tester, _on(270, 157, across: 5.1)), isNull);
      expect(_sliceAt(tester, _on(270, 157, across: 5.4)), 1);
    });
  });

  group('the pointer', () {
    testWidgets('it reads the item in the ring under it, and an item with no '
        'parts over the empty place inside it', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(_app(_pie(_threeRings, onHeard: heard.call)));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      for (final (degrees, radius, place) in [
        (_nearRestaurants, 161.0, _foodPlace),
        (_nearRestaurants, 125.0, _eatingOut),
        (_nearRestaurants, 89.0, _restaurants),
        (_nearGroceries, 89.0, _groceries),
        (_nearFuel, 125.0, _fuel),
        (_nearBills, 161.0, _billsPlace),
        // The gap between two rings belongs to the nearer one, here at 142.975
        // and at 106.925 px from the center.
        (_nearRestaurants, 143.3, _foodPlace),
        (_nearRestaurants, 142.6, _eatingOut),
        (_nearRestaurants, 107.3, _eatingOut),
        (_nearRestaurants, 106.6, _restaurants),
        (_nearRestaurants, 74.0, null),
        (_nearBills, 125.0, _billsPlace),
        (_nearBills, 74.0, null),
        (_nearBills, 80.0, _billsPlace),
      ]) {
        await mouse.moveTo(tester.getTopLeft(_subject) + _on(degrees, radius));
        await tester.pumpAndSettle();
        expect(heard.places.last, place, reason: '$degrees at $radius');
      }
    });

    testWidgets("a click on a part selects it, and the callback's place names "
        'both indexes', (tester) async {
      final picked = _Heard();
      await tester.pumpWidget(_app(_pie(_threeRings, onPicked: picked.call)));

      await _tap(tester, _over(tester, _nearEatingOut, 1));
      await _tap(tester, _over(tester, _nearRestaurants, 2));
      await _tap(tester, tester.getCenter(_subject));
      await _tap(tester, _over(tester, _nearRestaurants, 2));
      expect(picked.places, [_eatingOut, _restaurants, null]);
    });

    testWidgets('right-to-left text mirrors every ring', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(
        _app(
          _pie(_twoRings, onHeard: heard.call),
          direction: TextDirection.rtl,
        ),
      );
      await _tap(tester, _over(tester, 180 - _nearFuel, 1));
      expect(heard.places, [_fuel]);
    });
  });

  group('the look', () {
    testWidgets('a read part lights itself, its category, and its own parts', (
      tester,
    ) async {
      final controller = _controller();
      await tester.pumpWidget(_app(_pie(_threeRings, controller: controller)));
      // Food, Travel, Bills; Groceries, Eating out, Coffee, Fuel, Train;
      // Restaurants, Delivery.
      for (final (place, lit) in [
        (_eatingOut, {0, 4, 8, 9}),
        (_foodPlace, {0, 3, 4, 5, 8, 9}),
        (_restaurants, {0, 4, 8}),
        (_billsPlace, {2}),
      ]) {
        controller
          ..highlighted = place
          ..selected = null;
        await tester.pumpAndSettle();
        expect(_lit(tester), lit, reason: 'read $place');
        controller
          ..highlighted = null
          ..selected = place;
        await tester.pumpAndSettle();
        expect(_lit(tester), lit, reason: 'selected $place');
      }
    });

    testWidgets('a selected part alone grows, and fades when another group is '
        'read', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(_app(_pie(_threeRings, controller: controller)));
      // 1.1 % of the side is 3.85 px, and half the gap to the next ring 4.025.
      const inner = [147.0, 110.95, 74.9];
      List<int> grownRings() => [
        for (final (ring, edge) in inner.indexed)
          if (_sliceAt(tester, _on(_nearRestaurants, edge - 3.7)) != null) ring,
      ];
      for (final (ring, place) in [
        (0, _foodPlace),
        (1, _eatingOut),
        (2, _restaurants),
      ]) {
        controller
          ..selected = place
          ..highlighted = null;
        await tester.pumpAndSettle();
        expect(grownRings(), [ring]);
        expect(
          _sliceAt(tester, _on(_nearRestaurants, inner[ring] - 4)),
          isNull,
        );
        expect(_sliceAt(tester, _on(_nearFuel, 147 - 3.7)), isNull);
        expect(_sliceAt(tester, _on(_nearFuel, 110.95 - 3.7)), isNull);

        controller.highlighted = _billsPlace;
        await tester.pumpAndSettle();
        expect(grownRings(), [ring]);
        expect(_lit(tester), {2});
      }
    });

    testWidgets('contrast in every theme: the shades of the parts keep the '
        'look of the design, under 3 to 1 for the pairs listed', (
      tester,
    ) async {
      final full = <String, Map<String, String>>{};
      final faded = <String, String>{};
      for (final MapEntry(key: name, value: theme) in _themes.entries) {
        final page = theme.color.background.defaults.normal;
        final misses = full[name] = {};
        var palest = double.infinity;
        var strongest = 0.0;
        for (final color in ColorEnum.values) {
          await tester.pumpWidget(
            _app(
              _pie([
                StratumPieSlice(
                  label: 'All',
                  value: 3,
                  color: color,
                  parts: const [
                    StratumChartPart(
                      label: 'A',
                      value: 1,
                      parts: [
                        StratumChartPart(label: 'D', value: 0.25),
                        StratumChartPart(label: 'E', value: 0.25),
                        StratumChartPart(label: 'F', value: 0.25),
                        StratumChartPart(label: 'G', value: 0.25),
                      ],
                    ),
                    StratumChartPart(label: 'B', value: 1),
                    StratumChartPart(label: 'C', value: 1),
                  ],
                ),
              ]),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          final shades = {
            for (final (_, shade) in _drawn(tester).skip(1)) shade,
          };
          double ratioOf(Color shade) =>
              contrastRatio(Color.alphaBlend(shade, page), page);
          final faint = [
            for (final shade in shades)
              if (ratioOf(shade) < 3) ratioOf(shade).toStringAsFixed(2),
          ]..sort();
          if (faint.isNotEmpty) misses[color.name] = faint.reversed.join(' ');
          for (final shade in shades) {
            final ratio = ratioOf(shade.withValues(alpha: 0.4));
            palest = math.min(palest, ratio);
            strongest = math.max(strongest, ratio);
          }
        }
        faded[name] =
            '${palest.toStringAsFixed(2)} to ${strongest.toStringAsFixed(2)}';
      }
      expect(full, _faintShades);
      expect(faded, _fadedShades);
    });
  });

  group('the name', () {
    testWidgets("the center names the part alone, with its category's icon in "
        "the part's shade", (tester) async {
      await tester.pumpWidget(
        _app(_pie(_twoRings, controller: _controller(highlighted: _eatingOut))),
      );
      await tester.pumpAndSettle();

      final center = find.byType(ChartPieCenter);
      expect(
        _textsIn(tester, center),
        unorderedEquals(['Eating out', '4,080', '17%']),
      );
      final icon = find.descendant(of: center, matching: find.byType(Icon));
      final color = IconTheme.of(tester.element(icon)).color;
      expect(color, isSameColorAs(_drawn(tester)[4].$2));
      expect(color, isNot(isSameColorAs(_drawn(tester)[0].$2)));
      expect(_card, findsNothing);
    });

    testWidgets('the card has one row, its dot in the shade of the part', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _pie(
            _threeRings,
            detail: StratumPieDetail.tooltip,
            controller: _controller(highlighted: _restaurants),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_textsIn(tester, _card), ['Restaurants', '2,400']);
      final mark = tester.widget<ContainerLayout>(
        find.byKey(const ValueKey('chart-card-swatch')),
      );
      expect(mark.style!.backgroundColor, isSameColorAs(_drawn(tester)[8].$2));
      final card = tester.getRect(_card);
      expect(card.center.dx, closeTo(_over(tester, 108, 2).dx, 0.2));
      expect(card.bottom, closeTo(tester.getRect(_subject).top, 0.01));
    });
  });

  testWidgets('an entry shows its category hovered while a part is read or '
      'picked, and selected only when the category itself is; a click on it '
      'selects the category in place of the part', (tester) async {
    final picked = _Heard();
    final controller = _controller();
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _pie(_twoRings, controller: controller, onPicked: picked.call),
            for (final (index, slice) in _twoRings.indexed)
              StratumChartLegend(
                label: slice.label,
                color: slice.color,
                controller: controller,
                place: StratumChartPlace.slice(index),
              ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    Finder entry(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(StratumChartLegend),
    );
    bool hasFill(String label, Color fill) => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: entry(label),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<StyleDecoration>()
        .any((look) => look.color == fill);
    Tristate selectedState(String label) => tester
        .getSemantics(find.bySemanticsLabel(label))
        .flagsCollection
        .isSelected;
    final state = fakeTheme.color.state;

    controller.highlighted = _eatingOut;
    await tester.pumpAndSettle();
    expect(hasFill('Food', state.hover), isTrue);
    expect(selectedState('Food'), Tristate.isFalse);

    controller.highlighted = null;
    await _tap(tester, _over(tester, _nearEatingOut, 1));
    controller.highlighted = null;
    await tester.pumpAndSettle();
    expect(hasFill('Food', state.hover), isTrue);
    expect(selectedState('Food'), Tristate.isFalse);

    await _tap(tester, tester.getCenter(entry('Food')));
    expect(picked.places, [_eatingOut, _foodPlace]);
    expect(hasFill('Food', state.press), isTrue);
    expect(selectedState('Food'), Tristate.isTrue);
  });

  group('keys and screen reader', () {
    testWidgets('Up and Down move between the rings and never scroll the page, '
        'and Left and Right go along one, past an empty place', (tester) async {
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
            child: _pie(_twoRings, onHeard: heard.call),
          ),
        ),
      );
      await _press(tester, .tab);
      left.clear();
      for (final key in <LogicalKeyboardKey>[
        .arrowDown,
        .arrowUp,
        .arrowDown,
        .arrowDown,
        .arrowRight,
        .arrowRight,
        .arrowRight,
        .arrowUp,
        .arrowRight,
        .arrowDown,
        .home,
      ]) {
        await _press(tester, key);
      }
      expect(heard.places, [
        _foodPlace,
        _groceries,
        _eatingOut,
        const StratumChartPlace.slice(0, part: 2),
        _fuel,
        _travelPlace,
        _billsPlace,
        _foodPlace,
      ]);
      expect(left, isEmpty);
    }, semanticsEnabled: false);

    testWidgets('screen reader: each item reads the names down to it, its '
        'value, and its share, in outline order', (tester) async {
      await tester.pumpWidget(_app(_pie(_threeRings)));
      const words = [
        'Food, 12,000, 50%',
        'Food, Groceries, 6,000, 25%',
        'Food, Eating out, 4,080, 17%',
        'Food, Eating out, Restaurants, 2,400, 10%',
        'Food, Eating out, Delivery, 1,680, 7%',
        'Food, Coffee, 1,920, 8%',
        'Travel, 7,200, 30%',
        'Travel, Fuel, 4,320, 18%',
        'Travel, Train, 2,880, 12%',
        'Bills, 4,800, 20%',
      ];
      expect(chartReadingPoints(tester), words);
      // Half the gap to the next ring belongs to the item: 0 to 90 degrees.
      expect(
        chartReadingRect(tester, words[1]),
        rectMoreOrLessEquals(
          tester.getCenter(_subject) & const Size.square(142.975),
          epsilon: 0.01,
        ),
      );

      for (final label in words.take(4)) {
        tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
          chartReaderNode(tester)!.id,
          SemanticsAction.increase,
        );
        await tester.pumpAndSettle();
        expect(chartReaderNode(tester)!.value, label);
      }
    });

    testWidgets('screen reader: runs past 32 items keep the outline order', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _pie([
            for (var index = 0; index < 11; index++)
              StratumPieSlice(
                label: 'c$index',
                value: 2,
                color: ColorEnum.blue,
                parts: const [
                  StratumChartPart(label: 'a', value: 1),
                  StratumChartPart(label: 'b', value: 1),
                ],
              ),
          ]),
        ),
      );

      final nodes = chartReadingPoints(tester);
      expect(nodes, hasLength(32));
      expect(nodes.last, 'c10, a, 1, 5%, c10, b, 1, 5%');
      expect(
        nodes.join(', '),
        [
          for (var index = 0; index < 11; index++)
            'c$index, 2, 9%, c$index, a, 1, 5%, c$index, b, 1, 5%',
        ].join(', '),
      );
    });
  });

  group('data', () {
    testWidgets('new data moves the parts inside their category on the normal '
        'motion', (tester) async {
      final theme = motionTheme(normal: const Duration(milliseconds: 400));
      StratumPieSlice all(double value) => StratumPieSlice(
        label: 'All',
        value: value,
        color: ColorEnum.blue,
        parts: [
          StratumChartPart(label: 'A', value: value / 4),
          StratumChartPart(label: 'B', value: value * 3 / 4),
        ],
      );
      const rest = StratumPieSlice(
        label: 'Rest',
        value: 5,
        color: ColorEnum.red,
      );
      await tester.pumpWidget(_app(_pie([all(5), rest]), theme: theme));
      await tester.pumpWidget(_app(_pie([all(15), rest]), theme: theme));
      await tester.pump(const Duration(milliseconds: 200));

      // Midway All is 10 of 15, 240 degrees, and A 60 of them.
      for (final (degrees, outer, inner) in [
        (55.0, 0, 2),
        (65.0, 0, 3),
        (237.0, 0, 3),
        (243.0, 1, null),
      ]) {
        expect(_sliceAt(tester, _on(degrees, _ringMiddles[0])), outer);
        expect(_sliceAt(tester, _on(degrees, _ringMiddles[1])), inner);
      }
      await tester.pumpAndSettle();
      expect(_sliceAt(tester, _on(265, _ringMiddles[1])), 3);
    });

    testWidgets('new data with another depth adds or drops a ring at once, and '
        'a part that is gone clears', (tester) async {
      final heard = _Heard();
      final picked = _Heard();
      final theme = motionTheme(normal: const Duration(seconds: 5));
      Widget host(List<StratumPieSlice> slices) => _app(
        _pie(slices, onHeard: heard.call, onPicked: picked.call),
        theme: theme,
      );
      await tester.pumpWidget(host(_threeRings));
      await _tap(tester, _over(tester, _nearRestaurants, 2));
      expect(heard.places, [_restaurants]);
      expect(picked.places, [_restaurants]);

      await tester.pumpWidget(host(_twoRings));
      expect(_drawn(tester), hasLength(8));
      await tester.pumpAndSettle();
      expect(heard.places, [_restaurants, null]);
      expect(picked.places, [_restaurants, null]);
      expect(_lit(tester), hasLength(8));

      await tester.pumpWidget(host([_bills, _food().copyWith(parts: [])]));
      expect(_drawn(tester), hasLength(2));
      expect(_sliceAt(tester, _on(45, 141)), 0);
      expect(_sliceAt(tester, _on(95, 141)), 0);
      expect(_sliceAt(tester, _on(110, 141)), 1);

      await tester.pumpWidget(host(_twoRings));
      expect(_drawn(tester), hasLength(8));
    });
  });
}

/// The shades of each color under 3 to 1 on the page, in the colors the design
/// draws, the strongest first.
const _faintShades = {
  'light': {
    'gray': '2.60 1.24',
    'brand': '2.64 1.81 1.42',
    'blue': '2.64 1.81 1.42',
    'red': '2.89 1.92 1.45',
    'green': '2.22 1.40 1.21',
    'amber': '1.71 1.45 1.24',
    'violet': '2.85 1.86 1.39',
    'teal': '2.42 1.48 1.26',
    'orange': '2.89 2.38 1.71 1.36',
    'yellow': '1.92 1.33 1.16',
    'lime': '1.95 1.30 1.17',
    'emerald': '2.47 1.94 1.52 1.28',
    'cyan': '2.37 1.44 1.24',
    'sky': '2.71 2.18 1.67 1.33',
    'indigo': '2.01 1.49',
    'purple': '2.79 1.78 1.37',
    'fuchsia': '2.59 1.77 1.37',
    'pink': '2.76 1.82 1.39',
    'rose': '2.86 1.92 1.42',
  },
  'dark': {
    'gray': '1.72',
    'brand': '2.60 2.01 1.71',
    'blue': '2.60 2.01 1.71',
    'red': '2.76 2.12 1.77',
    'green': '2.49 1.96',
    'amber': '2.50 1.96',
    'violet': '2.43 1.93 1.61',
    'teal': '2.35 1.89',
    'orange': '2.41 1.88',
    'yellow': '2.59 2.05',
    'lime': '2.52 2.02',
    'emerald': '2.33 1.84',
    'cyan': '2.46 1.94',
    'sky': '2.36 1.87',
    'indigo': '2.75 1.77 1.55',
    'purple': '2.51 2.00 1.62',
    'fuchsia': '2.83 2.12 1.76',
    'pink': '2.25 1.83',
    'rose': '2.94 2.24 1.85',
  },
  'high-contrast light': {
    'gray': '2.60 1.24',
    'brand': '2.64 1.81 1.42',
    'blue': '2.64 1.42',
    'red': '2.89 1.92 1.45',
    'green': '2.22 1.40 1.21',
    'amber': '1.71 1.45 1.24',
    'violet': '2.85 1.86 1.39',
    'teal': '2.42 1.48 1.26',
    'orange': '2.89 2.38 1.71 1.36',
    'yellow': '1.92 1.33 1.16',
    'lime': '1.95 1.30 1.17',
    'emerald': '2.47 1.94 1.52 1.28',
    'cyan': '2.37 1.44 1.24',
    'sky': '2.71 2.18 1.67 1.33',
    'indigo': '2.01 1.49',
    'purple': '2.79 1.78 1.37',
    'fuchsia': '2.59 1.77 1.37',
    'pink': '2.76 1.82 1.39',
    'rose': '2.86 1.92 1.42',
  },
  'high-contrast dark': {
    'gray': '1.72',
    'brand': '2.60 2.01 1.71',
    'blue': '2.60 1.71',
    'red': '2.76 2.12 1.77',
    'green': '2.49 1.96',
    'amber': '2.50 1.96',
    'violet': '2.43 1.93 1.61',
    'teal': '2.35 1.89',
    'orange': '2.41 1.88',
    'yellow': '2.59 2.05',
    'lime': '2.52 2.02',
    'emerald': '2.33 1.84',
    'cyan': '2.46 1.94',
    'sky': '2.36 1.87',
    'indigo': '2.75 1.77 1.55',
    'purple': '2.51 2.00 1.62',
    'fuchsia': '2.83 2.12 1.76',
    'pink': '2.25 1.83',
    'rose': '2.94 2.24 1.85',
  },
};

/// The palest and the strongest shade on the page while faded.
const _fadedShades = {
  'light': '1.07 to 1.84',
  'dark': '1.14 to 2.30',
  'high-contrast light': '1.07 to 1.84',
  'high-contrast dark': '1.14 to 2.30',
};
