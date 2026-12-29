import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_card_placement.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_reader.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_test/flutter_test.dart';

/// A chart 400 wide with its plot 40 px in from the start side.
const _chart = Rect.fromLTRB(100, 200, 500, 468);
const _plot = Rect.fromLTRB(140, 220, 500, 440);
const _window = Rect.fromLTRB(0, 0, 800, 600);
const _card = Size(120, 60);
const _gap = 12.0;

/// A line's mark at [x], as tall as the plot.
Rect _lineAt(double x) => Rect.fromLTRB(x, _plot.top, x, _plot.bottom);

Offset _place(
  Rect anchor, {
  ChartCardPlace place = ChartCardPlace.beside,
  Rect chart = _chart,
  Rect plot = _plot,
  Rect safeArea = _window,
  Size card = _card,
  Rect? pinned,
  bool isRtl = false,
}) => placeChartCard(
  place: place,
  chart: chart,
  plot: plot,
  anchor: anchor,
  card: card,
  safeArea: safeArea,
  gap: _gap,
  pinned: pinned,
  isRtl: isRtl,
);

DateTime _day(int index) => DateTime(2026, 1, 1 + index);

/// Where the card of the item at [index] stands for a line over ten days.
Offset _placeOfDate(int index, List<int> days, StratumLineCurve curve) {
  final map = LineReadMap(
    series: [
      StratumLineSeries(
        points: [
          for (final day in days) StratumLinePoint(date: _day(day), value: 1),
        ],
        color: ColorEnum.brand,
      ),
    ],
    span: LineChartSpan.ofDays(_day(0), _day(9)),
    curve: curve,
  );
  return _place(map.anchorOf(index, _plot.size).shift(_plot.topLeft));
}

void main() {
  for (final source in ChartReadSource.values) {
    test('the place of a card for ${source.name}: above on a compact chart, '
        'and on a full one above for touch alone', () {
      expect(
        chartCardPlaceOf(source, StratumChartLayout.compact),
        ChartCardPlace.above,
      );
      expect(
        chartCardPlaceOf(source, StratumChartLayout.full),
        source == ChartReadSource.touch
            ? ChartCardPlace.above
            : ChartCardPlace.beside,
      );
    });
  }

  test('beside: on the end side in the first half and the start side in the '
      "second, at the plot's top", () {
    expect(_place(_lineAt(200)), Offset(200 + _gap, _plot.top));
    expect(_place(_lineAt(400)), Offset(400 - _gap - _card.width, _plot.top));
    expect(
      _place(_lineAt(_plot.center.dx)).dx,
      _plot.center.dx - _gap - _card.width,
      reason: 'the middle counts as the second half',
    );
    expect(
      _place(const Rect.fromLTRB(180, 220, 220, 440)),
      Offset(220 + _gap, _plot.top),
      reason: 'the gap runs from the side of a band',
    );
  });

  test('above: centered on the anchor, over the plot', () {
    expect(
      _place(_lineAt(300), place: ChartCardPlace.above),
      Offset(300 - _card.width / 2, _plot.top - _card.height),
    );
  });

  test('the half of the plot is that of the anchor', () {
    final x = _plot.left + _plot.width * 0.4;
    expect(
      _placeOfDate(1, [0, 4, 9], StratumLineCurve.step).dx,
      closeTo(x + _gap, 0.001),
      reason: 'a step that starts in the first half and ends in the second',
    );
    expect(
      _placeOfDate(0, [4, 9], StratumLineCurve.linear).dx,
      closeTo(x + _gap, 0.001),
      reason: 'the first of two dates, read from the start of the plot on',
    );
  });

  test("it stays inside the chart's width and the safe area", () {
    const above = ChartCardPlace.above;
    expect(_place(_lineAt(145), place: above).dx, _chart.left);
    expect(_place(_lineAt(495), place: above).dx, _chart.right - _card.width);
    expect(
      _place(_lineAt(200), safeArea: const Rect.fromLTRB(0, 0, 300, 600)).dx,
      300 - _card.width,
    );
    expect(
      _place(_lineAt(200), safeArea: const Rect.fromLTRB(0, 300, 800, 600)).dy,
      300,
      reason: 'the plot reaches above the window',
    );
  });

  test('with no room above the window it goes into the plot, on the side with '
      'more room', () {
    Offset at(double x, {Rect? safeArea}) => _place(
      _lineAt(x),
      place: ChartCardPlace.above,
      safeArea: safeArea ?? const Rect.fromLTRB(0, 161, 800, 600),
    );
    expect(at(250), Offset(250 + _gap, _plot.top));
    expect(at(350), Offset(350 - _gap - _card.width, _plot.top));
    expect(
      at(280, safeArea: const Rect.fromLTRB(0, 161, 420, 600)).dx,
      280 - _gap - _card.width,
      reason: 'the window cuts the room on the end side',
    );
  });

  test('a card that never covers the plot stands clear above it, else below, '
      'and with no room on either on the wider side', () {
    const low = Rect.fromLTRB(100, 200, 500, 208);
    double topIn(Rect safeArea) => _place(
      Rect.fromLTRB(300, low.top, 340, low.bottom),
      place: ChartCardPlace.aboveOrBelow,
      chart: low,
      plot: low,
      safeArea: safeArea,
    ).dy;
    final above = low.top - _gap - _card.height;
    expect(topIn(_window), above);
    expect(topIn(Rect.fromLTRB(0, above + 1, 800, 600)), low.bottom + _gap);
    expect(topIn(Rect.fromLTRB(0, above + 1, 800, 230)), above + 1);
  });

  test('it takes the other side of the item when it would cover the pinned '
      'words, and lies over them when both sides do', () {
    final onEnd = Offset(280 + _gap, _plot.top);
    final onStart = Offset(280 - _gap - _card.width, _plot.top);
    expect(
      _place(_lineAt(280), pinned: const Rect.fromLTRB(270, 230, 400, 250)),
      onStart,
    );
    expect(
      _place(_lineAt(280), pinned: const Rect.fromLTRB(200, 230, 400, 250)),
      onEnd,
    );
    expect(
      _place(_lineAt(280), pinned: const Rect.fromLTRB(270, 400, 400, 420)),
      onEnd,
      reason: 'words under the card are not covered',
    );
  });

  test('right to left mirrors the sides', () {
    const chart = Rect.fromLTRB(100, 200, 500, 468);
    const plot = Rect.fromLTRB(100, 220, 460, 440);
    Offset at(double x) =>
        _place(_lineAt(x), chart: chart, plot: plot, isRtl: true);
    expect(at(400).dx, 400 - _gap - _card.width, reason: 'the first half');
    expect(at(200).dx, 200 + _gap, reason: 'the second half');
    expect(at(plot.center.dx).dx, plot.center.dx + _gap);
  });

  test('a card wider than the chart starts at its start edge', () {
    const wide = Size(420, 60);
    expect(_place(_lineAt(300), card: wide).dx, _chart.left);
    expect(
      _place(_lineAt(300), card: wide, isRtl: true).dx,
      _chart.right - wide.width,
    );
  });
}
