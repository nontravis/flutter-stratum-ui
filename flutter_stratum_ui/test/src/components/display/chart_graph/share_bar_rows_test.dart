import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'chart_painted_text.dart';
import 'chart_reading_probe.dart';
import 'share_bar_probe.dart';

const _travel = StratumShare(
  label: 'Travel',
  value: 7200,
  color: ColorEnum.teal,
  parts: [
    StratumChartPart(label: 'Fuel', value: 4320),
    StratumChartPart(label: 'Train', value: 2880),
  ],
);
const _bills = StratumShare(
  label: 'Bills',
  value: 4800,
  color: ColorEnum.violet,
);

StratumShare _food({List<StratumChartPart> eatingOut = const []}) =>
    StratumShare(
      label: 'Food',
      value: 12000,
      color: ColorEnum.blue,
      parts: [
        const StratumChartPart(label: 'Groceries', value: 6000),
        StratumChartPart(label: 'Eating out', value: 4080, parts: eatingOut),
        const StratumChartPart(label: 'Coffee', value: 1920),
      ],
    );

/// 24,000 in all. The parts of Food and of Travel stand in a second row, and
/// Bills has none.
final List<StratumShare> _twoRows = [_food(), _travel, _bills];

/// [_twoRows] with Eating out split once more.
final List<StratumShare> _threeRows = [
  _food(
    eatingOut: const [
      StratumChartPart(label: 'Restaurants', value: 2400),
      StratumChartPart(label: 'Delivery', value: 1680),
    ],
  ),
  _travel,
  _bills,
];

const _barWidth = 300.0;

/// The left edge and the width of each item of [_twoRows], in outline order.
const _spans = [
  (0.0, 146.0),
  (0.0, 69.0),
  (73.0, 46.92),
  (123.92, 22.08),
  (150.0, 87.6),
  (150.0, 50.16),
  (204.16, 33.44),
  (241.6, 58.4),
];
const _nearEatingOut = 96.0;
const _nearFuel = 175.0;
const _nearBills = 270.0;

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

Widget _bar(
  List<StratumShare> shares, {
  WidgetSize? size,
  double? customHeight,
  StratumChartController? controller,
  bool loading = false,
  ValueChanged<StratumChartHit?>? onHeard,
  ValueChanged<StratumChartHit?>? onPicked,
}) => SizedBox(
  width: _barWidth,
  child: StratumShareBar(
    shares: shares,
    size: size,
    customHeight: customHeight,
    controller: controller,
    loading: loading,
    onHighlightChanged: onHeard,
    onSelectionChanged: onPicked,
  ),
);

/// [child] on the one page of an app, with its default keys and focus.
Widget _app(
  Widget child, {
  StratumThemeData? theme,
  TextDirection direction = TextDirection.ltr,
  Alignment alignment = Alignment.center,
}) => StratumThemeApplication(
  themes: StratumThemeSet(light: theme ?? fakeTheme),
  themeMode: ThemeMode.light,
  child: HitOnlyRegion(
    child: WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: Directionality(
        textDirection: direction,
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Align(alignment: alignment, child: child),
        ),
      ),
    ),
  ),
);

final Finder _subject = find.byType(StratumShareBar);
final Finder _card = find.byType(ChartCard);

List<Rect> _boxes(WidgetTester tester) => [
  for (final (part, _) in shareBarParts(tester)) part.outerRect,
];

/// The items drawn in full, in outline order; the others are at 40 %.
Set<int> _lit(WidgetTester tester) {
  final lit = <int>{};
  for (final (index, (_, color)) in shareBarParts(tester).indexed) {
    if (color.a > 0.99) {
      lit.add(index);
    } else {
      expect(color.a, closeTo(0.4, 0.001));
    }
  }
  return lit;
}

/// The point [x] px from the bar's left end and [y] px below its top.
Offset _at(WidgetTester tester, double x, double y) =>
    tester.getTopLeft(_subject) + Offset(x, y);

Future<void> _tap(WidgetTester tester, double x, double y) async {
  await tester.tapAt(_at(tester, x, y));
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

void main() {
  group('the rows', () {
    testWidgets('two and three rows are 20, 36, and 68 px and 32, 56, and '
        '104 px high', (tester) async {
      for (final (shares, size, height, row, radius) in [
        (_twoRows, WidgetSize.small, 20.0, 8.0, 4.0),
        (_twoRows, null, 36.0, 16.0, 6.0),
        (_twoRows, WidgetSize.large, 68.0, 32.0, 8.0),
        (_threeRows, WidgetSize.small, 32.0, 8.0, 4.0),
        (_threeRows, WidgetSize.medium, 56.0, 16.0, 6.0),
        (_threeRows, WidgetSize.large, 104.0, 32.0, 8.0),
      ]) {
        await tester.pumpWidget(_app(_bar(shares, size: size)));

        expect(tester.getSize(_subject), Size(_barWidth, height));
        for (final (part, _) in shareBarParts(tester)) {
          expect(part.height, closeTo(row, 0.001));
          expect(part.top % (row + 4), closeTo(0, 0.001));
          expect(part.tlRadius, Radius.circular(radius));
        }
      }
    });

    testWidgets('a custom height is that of the whole bar, and each row takes '
        'the corner of its own height', (tester) async {
      for (final (height, row, radius) in [
        (19.0, 7.5, 4.0),
        (40.0, 18.0, 6.0),
        (70.0, 33.0, 8.0),
        // A gap is never higher than a row.
        (9.0, 3.0, 4.0),
      ]) {
        await tester.pumpWidget(_app(_bar(_twoRows, customHeight: height)));

        expect(tester.getSize(_subject).height, height);
        final (food, _) = shareBarParts(tester).first;
        final (groceries, _) = shareBarParts(tester)[1];
        expect(food.height, closeTo(row, 0.001));
        expect(food.tlRadius, Radius.circular(radius), reason: '$height');
        expect(groceries.bottom, closeTo(height, 0.001));
      }
    });

    testWidgets('the edges of a category and of its outer parts stand on one '
        'line, from the right in right-to-left text', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(_app(_bar(_twoRows), direction: direction));

        final isRtl = direction == TextDirection.rtl;
        for (final (index, box) in _boxes(tester).indexed) {
          final (start, width) = _spans[index];
          final left = isRtl ? _barWidth - start - width : start;
          expect(box.left, closeTo(left, 0.001), reason: '$direction $index');
          expect(box.width, closeTo(width, 0.001));
        }
      }
    });

    testWidgets('more than six parts in one parent stop a debug build, and one '
        'part does not', (tester) async {
      List<StratumChartPart> many(int count) => [
        for (var i = 0; i < count; i++)
          StratumChartPart(label: '$i', value: 12 / count),
      ];
      StratumShare share(List<StratumChartPart> parts) => StratumShare(
        label: 'Food',
        value: 12,
        color: ColorEnum.blue,
        parts: parts,
      );
      StratumShare deep(List<StratumChartPart> parts) => share([
        StratumChartPart(label: 'Eating out', value: 12, parts: parts),
      ]);

      for (final sound in [share(many(1)), share(many(6)), deep(many(6))]) {
        await tester.pumpWidget(_app(_bar([sound])));
        expect(tester.takeException(), isNull);
      }
      for (final (crowded, name) in [
        (share(many(7)), 'Food'),
        (deep(many(7)), 'Eating out'),
      ]) {
        await tester.pumpWidget(_app(_bar([crowded])));
        expect(tester.takeException(), isAssertionNaming('"$name" has 7'));
      }
    });

    testWidgets('a fourth level stops a debug build', (tester) async {
      const deepest = StratumChartPart(
        label: 'Lunch',
        value: 4080,
        parts: [StratumChartPart(label: 'Noodles', value: 4080)],
      );
      await tester.pumpWidget(
        _app(
          _bar([
            _food(eatingOut: const [deepest]),
          ]),
        ),
      );
      expect(tester.takeException(), isAssertionNaming('3 levels at most'));
    });
  });

  group('the pointer', () {
    testWidgets('it reads the item under it in the nearer row, and over the '
        'empty place of an item with no parts that item', (tester) async {
      final heard = _Heard();
      await tester.pumpWidget(_app(_bar(_threeRows, onHeard: heard.call)));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      // The rows run from 0 to 16, 20 to 36, and 40 to 56 px.
      for (final (x, y, place) in [
        (_nearFuel, 17.5, _travelPlace),
        (_nearFuel, 18.5, _fuel),
        (_nearFuel, 50.0, _fuel),
        (_nearBills, 5.0, _billsPlace),
        (_nearBills, 50.0, _billsPlace),
        (_nearEatingOut, 37.5, _eatingOut),
        (80.0, 38.5, _restaurants),
        (70.9, 25.0, _groceries),
        (71.1, 25.0, _eatingOut),
      ]) {
        await mouse.moveTo(Offset.zero);
        heard.places.clear();
        await mouse.moveTo(_at(tester, x, y));
        await tester.pumpAndSettle();
        expect(heard.places, [place], reason: '$x, $y');
      }
    });

    testWidgets(
      'what the strip has above belongs to the top row and what it '
      'has below to the last, and a bar higher than the target has no strip',
      (tester) async {
        final heard = _Heard();
        // 20 px in a strip of 48 leave 14 on each side.
        await tester.pumpWidget(
          _app(_bar(_twoRows, size: WidgetSize.small, onPicked: heard.call)),
        );
        await _tap(tester, _nearEatingOut, -14.5);
        await _tap(tester, _nearEatingOut, 34.5);
        expect(heard.places, isEmpty);
        await _tap(tester, _nearEatingOut, -13.5);
        await _tap(tester, _nearEatingOut, 33.5);
        expect(heard.places, [_foodPlace, _eatingOut]);

        heard.places.clear();
        await tester.pumpWidget(_app(_bar(_threeRows, onPicked: heard.call)));
        await _tap(tester, _nearEatingOut, -0.5);
        await _tap(tester, _nearEatingOut, 56.5);
        expect(heard.places, isEmpty);
        await _tap(tester, _nearEatingOut, 0.5);
        expect(heard.places, [_foodPlace]);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  });

  group('the look', () {
    testWidgets('a read part lights its category and its own parts', (
      tester,
    ) async {
      final controller = _controller();
      await tester.pumpWidget(_app(_bar(_threeRows, controller: controller)));
      // Food, Groceries, Eating out, Restaurants, Delivery, Coffee, Travel,
      // Fuel, Train, Bills.
      for (final (place, lit) in [
        (_eatingOut, {0, 2, 3, 4}),
        (_foodPlace, {0, 1, 2, 3, 4, 5}),
        (_restaurants, {0, 2, 3}),
        (_billsPlace, {9}),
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

    testWidgets('a selected part in any row is 2 px taller above and below and '
        'never touches the next row', (tester) async {
      final controller = _controller();
      await tester.pumpWidget(_app(_bar(_threeRows, controller: controller)));
      final atRest = _boxes(tester);
      for (final (index, place) in [
        (0, _foodPlace),
        (2, _eatingOut),
        (3, _restaurants),
      ]) {
        // Another item read fades the selected one, which stays taller.
        controller
          ..selected = place
          ..highlighted = _billsPlace;
        await tester.pumpAndSettle();
        expect(_boxes(tester), [
          for (final (other, box) in atRest.indexed)
            if (other == index)
              Rect.fromLTRB(box.left, box.top - 2, box.right, box.bottom + 2)
            else
              box,
        ]);
      }

      controller.selected = _foodPlace;
      await tester.pumpWidget(
        _app(_bar(_twoRows, customHeight: 9, controller: controller)),
      );
      final [food, groceries, ...] = _boxes(tester);
      expect(food.bottom, lessThan(groceries.top));
    });

    testWidgets('contrast in every theme: the shades of the parts keep the '
        'look of the design, under 3 to 1 for the palest', (tester) async {
      // The palest of all colors, in full and faded.
      const palest = {
        'light': (1.16, 1.07),
        'dark': (1.55, 1.14),
        'high-contrast light': (1.16, 1.07),
        'high-contrast dark': (1.55, 1.14),
      };
      final themes = {
        'light': defaultThemeSet.light,
        'dark': defaultThemeSet.dark!,
        'high-contrast light': defaultThemeSet.highContrastLight!,
        'high-contrast dark': defaultThemeSet.highContrastDark!,
      };
      final measured = <String, (double, double)>{};
      for (final MapEntry(key: name, value: theme) in themes.entries) {
        final page = theme.color.background.defaults.normal;
        Future<double> worst(StratumChartPlace? selected) async {
          var lowest = double.infinity;
          for (final color in ColorEnum.values) {
            await tester.pumpWidget(
              _app(
                _bar([
                  const StratumShare(
                    label: 'Rest',
                    value: 1,
                    color: ColorEnum.blue,
                  ),
                  StratumShare(
                    label: 'All',
                    value: 3,
                    color: color,
                    parts: const [
                      StratumChartPart(label: 'A', value: 1),
                      StratumChartPart(label: 'B', value: 1),
                      StratumChartPart(
                        label: 'C',
                        value: 1,
                        parts: [
                          StratumChartPart(label: 'D', value: 0.5),
                          StratumChartPart(label: 'E', value: 0.5),
                        ],
                      ),
                    ],
                  ),
                ], controller: _controller(selected: selected)),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();
            for (final (_, shade) in shareBarParts(tester).skip(2)) {
              final ratio = contrastRatio(Color.alphaBlend(shade, page), page);
              if (ratio < lowest) lowest = ratio;
            }
          }
          return lowest;
        }

        measured[name] = (await worst(null), await worst(_foodPlace));
      }
      for (final MapEntry(key: name, value: (full, faded)) in palest.entries) {
        final (fullNow, fadedNow) = measured[name]!;
        expect(fullNow, closeTo(full, 0.01), reason: '$measured');
        expect(fadedNow, closeTo(faded, 0.01), reason: name);
      }
    });
  });

  group('the card and the legend', () {
    for (final (side, alignment) in [
      ('above the top row', Alignment.center),
      ('below the last one with no room above', Alignment.topCenter),
    ]) {
      testWidgets('the card stands $side, covers no row, and names the part '
          'alone in its own shade', (tester) async {
        final controller = _controller(highlighted: _fuel);
        await tester.pumpWidget(
          _app(_bar(_twoRows, controller: controller), alignment: alignment),
        );
        await tester.pumpAndSettle();

        final card = tester.getRect(_card);
        final bar = tester.getRect(_subject);
        if (alignment == Alignment.center) {
          expect(card.bottom, lessThanOrEqualTo(bar.top - 2));
        } else {
          expect(card.top, greaterThanOrEqualTo(bar.bottom + 2));
        }
        expect(card.center.dx, closeTo(bar.left + 150 + 50.16 / 2, 0.01));
        expect(
          [
            for (final text in tester.widgetList<Text>(
              find.descendant(of: _card, matching: find.byType(Text)),
            ))
              text.data,
          ],
          ['Fuel', '4,320'],
        );
        final mark = tester.widget<ContainerLayout>(
          find.byKey(const ValueKey('chart-card-swatch')),
        );
        final (_, shade) = shareBarParts(tester)[5];
        expect(mark.style!.backgroundColor, isSameColorAs(shade));

        if (alignment == Alignment.center) return;
        // A top row part has rows under it, which the card must clear too.
        controller.highlighted = _travelPlace;
        await tester.pumpAndSettle();

        expect(tester.getRect(_card).top, greaterThanOrEqualTo(bar.bottom + 2));
      });
    }

    testWidgets("the entry of a part's category looks hovered while the part "
        'is read or selected, and a click on it selects the category', (
      tester,
    ) async {
      final picked = _Heard();
      final controller = _controller();
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _bar(_twoRows, controller: controller, onPicked: picked.call),
              const SizedBox(height: 100),
              for (final (index, share) in _twoRows.indexed)
                StratumChartLegend(
                  label: share.label,
                  color: share.color,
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
      double opacity(String label) =>
          tester
              .widgetList<Opacity>(
                find.descendant(
                  of: entry(label),
                  matching: find.byType(Opacity),
                ),
              )
              .firstOrNull
              ?.opacity ??
          1;
      final state = fakeTheme.color.state;
      void expectFoodHovered() {
        expect(hasFill('Food', state.hover), isTrue);
        expect(opacity('Food'), 1);
        expect(opacity('Travel'), closeTo(0.4, 0.001));
        expect(
          tester
              .getSemantics(find.bySemanticsLabel('Food'))
              .flagsCollection
              .isSelected,
          Tristate.isFalse,
        );
      }

      controller.highlighted = _eatingOut;
      await tester.pumpAndSettle();
      expectFoodHovered();

      controller.highlighted = null;
      await _tap(tester, _nearEatingOut, 30);
      controller.highlighted = null;
      await tester.pumpAndSettle();
      expectFoodHovered();

      await tester.tap(entry('Food'));
      await tester.pumpAndSettle();
      expect(picked.places, [_eatingOut, _foodPlace]);
      expect(hasFill('Food', state.press), isTrue);
    });
  });

  group('keys and screen reader', () {
    testWidgets('Up and Down move between the rows, and Left and Right along '
        'one, past an empty place', (tester) async {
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
            child: _bar(_twoRows, onHeard: heard.call),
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
    });

    testWidgets('screen reader: each item reads the names down to it, its '
        'value, and its share, in outline order', (tester) async {
      await tester.pumpWidget(_app(_bar(_threeRows)));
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
      final boxes = _boxes(tester);
      final origin = tester.getTopLeft(_subject);
      for (final (index, label) in words.indexed) {
        expect(
          chartReadingRect(tester, label),
          rectMoreOrLessEquals(boxes[index].shift(origin), epsilon: 0.01),
        );
      }

      for (final label in words.take(4)) {
        tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
          chartReaderNode(tester)!.id,
          SemanticsAction.increase,
        );
        await tester.pumpAndSettle();
        expect(chartReaderNode(tester)!.value, label);
      }
    });
  });

  group('data', () {
    testWidgets("loading shows one shimmer for each row the parts' depth "
        'makes, and one with no shares', (tester) async {
      for (final (shares, rows, height) in [
        (_threeRows, 3, 56.0),
        (_twoRows, 2, 36.0),
        (const <StratumShare>[], 1, 16.0),
      ]) {
        await tester.pumpWidget(_app(_bar(shares, loading: true)));

        final shimmer = find.byType(SkeletonShape);
        final bar = tester.getRect(_subject);
        expect(bar.height, height);
        expect(
          [
            for (var row = 0; row < shimmer.evaluate().length; row++)
              tester.getRect(shimmer.at(row)),
          ],
          [
            for (var row = 0; row < rows; row++)
              Rect.fromLTWH(bar.left, bar.top + row * 20, _barWidth, 16),
          ],
        );
        expect(chartReadingLabel(tester), 'Loading');
      }
    });

    testWidgets('new data moves the parts inside their category on the normal '
        'motion', (tester) async {
      final theme = motionTheme(normal: const Duration(milliseconds: 400));
      StratumShare all(double value) => StratumShare(
        label: 'All',
        value: value,
        color: ColorEnum.blue,
        parts: [
          StratumChartPart(label: 'A', value: value / 4),
          StratumChartPart(label: 'B', value: value * 3 / 4),
        ],
      );
      const rest = StratumShare(label: 'Rest', value: 5, color: ColorEnum.red);
      await tester.pumpWidget(_app(_bar([all(5), rest]), theme: theme));
      expect(_boxes(tester).first.width, 148);

      await tester.pumpWidget(_app(_bar([all(15), rest]), theme: theme));
      await tester.pump(const Duration(milliseconds: 200));
      final [category, first, second, _] = _boxes(tester);
      expect(category.width, inExclusiveRange(149, 221));
      expect(first.left, category.left);
      expect(second.right, closeTo(category.right, 0.001));
      await tester.pumpAndSettle();
      expect(_boxes(tester).first.width, closeTo(222, 0.001));
    });

    testWidgets('new data with another depth shows its rows at once, a custom '
        'height holds, and a part that is gone clears', (tester) async {
      final heard = _Heard();
      final theme = motionTheme(normal: const Duration(seconds: 5));
      Widget host(List<StratumShare> shares) => _app(
        _bar(shares, customHeight: 56, onHeard: heard.call),
        theme: theme,
      );
      await tester.pumpWidget(host(_threeRows));
      await _tap(tester, 80, 50);
      expect(heard.places, [_restaurants]);

      await tester.pumpWidget(host(_twoRows));
      expect(_boxes(tester), hasLength(8));
      expect(_boxes(tester).first.height, 26);
      expect(tester.getSize(_subject).height, 56);
      await tester.pumpAndSettle();
      expect(heard.places, [_restaurants, null]);

      await tester.pumpWidget(host(const [_bills]));
      expect(_boxes(tester).single.height, 56);
    });
  });
}
