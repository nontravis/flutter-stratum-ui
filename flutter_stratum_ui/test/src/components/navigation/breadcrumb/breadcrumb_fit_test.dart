import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

List<double> _split(
  List<double> natural,
  double available, {
  double minMiddle = 20,
  double minEnds = 40,
}) => breadcrumbLabelWidths(
  natural: natural,
  available: available,
  minMiddle: minMiddle,
  minEnds: minEnds,
);

double _sum(List<double> widths) => widths.fold(0, (sum, width) => sum + width);

const _labels = [
  'Home',
  'Go',
  'Products catalog',
  'Running shoes',
  'Up',
  'Mountain trail runner',
];

Widget _bar({double? width}) => themedHost(
  SizedBox(
    width: width,
    child: StratumBreadcrumb(
      items: [
        for (final label in _labels)
          StratumBreadcrumbItem(label: label, onPressed: () {}),
      ],
    ),
  ),
);

RenderBreadcrumbFitRow _row(WidgetTester tester) =>
    tester.renderObject<RenderBreadcrumbFitRow>(find.byType(BreadcrumbFitRow));

RenderBox _outermost(WidgetTester tester) =>
    tester.renderObject<RenderBox>(find.byType(BreadcrumbFitBox));

/// The width the row has with every label at its floor, summed from the
/// widths the row was built with.
double _expectedLeast(WidgetTester tester) {
  final row = tester.widget<BreadcrumbFitRow>(find.byType(BreadcrumbFitRow));
  final lifts = [
    for (var n = 0; n < row.minWidths.length; n++)
      math.max(0.0, row.minWidths[n] - row.fixedWidths[n]),
  ];
  final floors = breadcrumbLabelFloors(
    natural: row.labelWidths,
    minMiddle: row.minMiddle,
    minEnds: row.minEnds,
    floorAtLeast: lifts,
  );
  final children = <RenderBox>[];
  _row(tester).visitChildren((child) => children.add(child as RenderBox));
  var sum = 0.0;
  for (final (index, child) in children.indexed) {
    if (index.isOdd) {
      sum += child.getMaxIntrinsicWidth(double.infinity);
      continue;
    }
    final n = index ~/ 2;
    sum += math.max(row.fixedWidths[n] + floors[n], row.minWidths[n]);
  }
  return sum;
}

void main() {
  group('breadcrumbLabelWidths', () {
    test('wide enough: every label keeps its natural width, also in a parent '
        'with no bound', () {
      expect(_split([100, 80, 100], 400), [100, 80, 100]);
      expect(_split([100, 80, 100], 280), [100, 80, 100]);
      expect(_split([100, 80, 100], double.infinity), [100, 80, 100]);
    });

    test('a little short: only the middle labels shrink, and the row fits '
        'exactly', () {
      final widths = _split([100, 80, 80, 100], 340);

      expect(widths.first, 100);
      expect(widths.last, 100);
      expect(widths[1], lessThan(80));
      expect(widths[2], lessThan(80));
      expect(_sum(widths), closeTo(340, 1e-9));
    });

    test('shorter: the middle labels stop at the minimum and never go below '
        'it, then the end labels shrink', () {
      final widths = _split([100, 80, 100], 200);

      expect(widths[1], 20);
      expect(widths.first, lessThan(100));
      expect(widths.last, lessThan(100));
      expect(widths.first, greaterThanOrEqualTo(40));
      expect(widths.last, greaterThanOrEqualTo(40));
      expect(_sum(widths), closeTo(200, 1e-9));
    });

    test('shortest: the minimums come back whatever the room', () {
      expect(_split([100, 80, 100], 100), [40, 20, 40]);
      expect(_split([100, 80, 100], 10), [40, 20, 40]);
    });

    test('a label already below its minimum keeps its natural width', () {
      expect(_split([30, 10, 30], 20), [30, 10, 30]);
    });

    test('one label shrinks to the end minimum alone', () {
      expect(_split([100], 60), [60]);
      expect(_split([100], 10), [40]);
    });

    test('two labels are both ends and shrink to the end minimum', () {
      expect(_split([100, 100], 120), [60, 60]);
      expect(_split([100, 100], 10), [40, 40]);
    });

    test('no labels give no widths', () {
      expect(_split([], 100), isEmpty);
    });
  });

  group('breadcrumbLabelFloors', () {
    List<double> floors(List<double> natural, {List<double>? floorAtLeast}) =>
        breadcrumbLabelFloors(
          natural: natural,
          minMiddle: 20,
          minEnds: 40,
          floorAtLeast: floorAtLeast,
        );

    test('middle labels floor at the middle minimum and the ends at the end '
        'minimum', () {
      expect(floors([100, 80, 80, 100]), [40, 20, 20, 40]);
    });

    test('a label below its floor keeps its natural width', () {
      expect(floors([30, 10, 30]), [30, 10, 30]);
    });

    test('a lift raises a floor but never above the natural width', () {
      expect(floors([100, 80, 100], floorAtLeast: [0, 50, 200]), [40, 50, 100]);
    });

    test('no labels give no floors', () {
      expect(floors([]), isEmpty);
    });
  });

  group('the breadcrumb widget', () {
    testWidgets('the least width is every label at its floor', (tester) async {
      await tester.pumpWidget(_bar());

      final least = _outermost(tester).getMinIntrinsicWidth(double.infinity);

      expect(least, closeTo(_expectedLeast(tester), 0.01));
      expect(
        least,
        lessThan(_outermost(tester).getMaxIntrinsicWidth(double.infinity)),
      );
    });

    testWidgets('the row scrolls only below its least width', (tester) async {
      await tester.pumpWidget(_bar());
      final least = _outermost(tester).getMinIntrinsicWidth(double.infinity);

      await tester.pumpWidget(_bar(width: least));
      expect(_row(tester).scrolls, isFalse);

      await tester.pumpWidget(_bar(width: least - 1));
      expect(_row(tester).scrolls, isTrue);
    });

    testWidgets('tap-target lifts count in the least width', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await tester.pumpWidget(_bar());
        final least = _outermost(tester).getMinIntrinsicWidth(double.infinity);
        expect(least, closeTo(_expectedLeast(tester), 0.01));

        await tester.pumpWidget(_bar(width: least));
        expect(_row(tester).scrolls, isFalse);

        await tester.pumpWidget(_bar(width: least - 1));
        expect(_row(tester).scrolls, isTrue);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('the least width counts an icon-only section', (tester) async {
      Widget bar({double? width}) => themedHost(
        SizedBox(
          width: width,
          child: StratumBreadcrumb(
            items: [
              StratumBreadcrumbItem(
                icon: const Icon(PhosphorIconsRegular.x),
                semanticLabel: 'Home',
                onPressed: () {},
              ),
              StratumBreadcrumbItem(label: 'Shop', onPressed: () {}),
              const StratumBreadcrumbItem(label: 'Shoes'),
            ],
          ),
        ),
      );
      await tester.pumpWidget(bar());
      final row = tester.widget<BreadcrumbFitRow>(
        find.byType(BreadcrumbFitRow),
      );
      expect(row.labelWidths.first, 0);
      final theme = StratumTheme.of(
        tester.element(find.byType(BreadcrumbFitRow)),
      );
      expect(
        row.fixedWidths.first,
        theme.space.xs2 * 2 +
            StratumBreadcrumbMetrics.of(WidgetSize.medium).icon,
      );

      final least = _outermost(tester).getMinIntrinsicWidth(double.infinity);
      expect(least, closeTo(_expectedLeast(tester), 0.01));

      await tester.pumpWidget(bar(width: least));
      expect(_row(tester).scrolls, isFalse);
      await tester.pumpWidget(bar(width: least - 1));
      expect(_row(tester).scrolls, isTrue);
    });

    testWidgets('the most width stays the natural width', (tester) async {
      tester.view.physicalSize = const Size(1600, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_bar());
      final row = _row(tester);
      final children = <RenderBox>[];
      row.visitChildren((child) => children.add(child as RenderBox));
      final natural = children.fold(
        0.0,
        (sum, child) => sum + child.getMaxIntrinsicWidth(double.infinity),
      );

      expect(
        _outermost(tester).getMaxIntrinsicWidth(double.infinity),
        closeTo(natural, 0.01),
      );

      await tester.pumpWidget(_bar(width: natural));
      expect(_row(tester).scrolls, isFalse);
      expect(_row(tester).size.width, closeTo(natural, 0.01));
    });
  });
}
