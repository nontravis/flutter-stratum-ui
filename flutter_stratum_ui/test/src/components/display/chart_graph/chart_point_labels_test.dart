import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_point_labels.dart';
import 'package:flutter_test/flutter_test.dart';

const _plot = Size(300, 200);
const _gap = 9.0;
const _words = Size(80, 20);

PointLabelBox _label(double x, double y, {Size text = _words}) =>
    PointLabelBox(dot: Offset(x, y), text: text);

List<PlacedPointLabel> _place(
  List<PointLabelBox> labels, {
  Size plot = _plot,
  List<Rect> taken = const [],
  List<Rect> avoided = const [],
}) => placePointLabels(
  labels,
  plot: plot,
  gap: _gap,
  dotRadius: 6.5,
  taken: taken,
  avoided: avoided,
);

/// The words of a label at ([x], [y]) above its dot.
Rect _above(double x, double y) =>
    Rect.fromLTWH(x - _words.width / 2, y - _gap - 20, _words.width, 20);

/// The words of a label at ([x], [y]) below its dot.
Rect _below(double x, double y) =>
    Rect.fromLTWH(x - _words.width / 2, y + _gap, _words.width, 20);

void main() {
  test("a label stands above its dot, or below it at the plot's top", () {
    final fits = _place([_label(150, 29)]).single;
    expect(fits.text, _above(150, 29));
    expect(fits.isAbove, isTrue);

    final atTop = _place([_label(150, 28)]).single;
    expect(atTop.text, _below(150, 28));
    expect(atTop.isAbove, isFalse);
  });

  test('at a side edge the words slide inward and the dot stays', () {
    final [start, end] = _place([_label(0, 100), _label(300, 100)]);

    expect(start.text, const Rect.fromLTWH(0, 71, 80, 20));
    expect(start.dot, const Offset(0, 100));
    expect(end.text, const Rect.fromLTWH(220, 71, 80, 20));
    expect(end.dot, const Offset(300, 100));
  });

  test('of two that overlap the later one goes to the other side', () {
    final [first, second] = _place([_label(100, 100), _label(150, 100)]);

    expect(first.text, _above(100, 100));
    expect(second.text, _below(150, 100));
    expect(second.isAbove, isFalse);
  });

  test('one that still overlaps, or meets a taken box, hides its words and '
      'keeps its dot', () {
    final crowded = _place([
      _label(100, 100),
      _label(120, 100),
      _label(140, 100),
    ]);
    expect(crowded[1].text, isNotNull);
    expect(crowded[2].text, isNull);
    expect(crowded[2].dot, const Offset(140, 100));

    final marker = _place(
      [_label(100, 100)],
      taken: const [Rect.fromLTWH(95, 60, 10, 80)],
    ).single;
    expect(marker.text, isNull);
    expect(marker.dot, const Offset(100, 100));
  });

  test('words with no room above or below hide rather than leave the plot', () {
    final placed = _place([_label(100, 20)], plot: const Size(300, 40)).single;

    expect(placed.text, isNull);
    expect(placed.dot, const Offset(100, 20));
  });

  test('the first in time keeps its words', () {
    final placed = _place([
      for (var i = 0; i < 6; i++) _label(100 + i * 5, 100),
    ]);

    expect(placed.first.text, _above(100, 100));
    expect(placed.skip(2).map((label) => label.text), everyElement(isNull));
  });

  test('points given out of order are placed in time order', () {
    final [later, earlier] = _place([_label(150, 100), _label(100, 100)]);

    expect(earlier.text, _above(100, 100));
    expect(later.text, _below(150, 100));
  });

  test('words under the dot of another label go to the other side, and stay '
      'when both sides hold one', () {
    final [moved, later] = _place([_label(100, 100), _label(130, 80)]);
    expect(moved.text, _below(100, 100));
    expect(later.text, _above(130, 80));

    final stays = _place([_label(100, 100), _label(130, 80), _label(135, 120)])
        .first;
    expect(stays.text, _above(100, 100));
  });

  test('words leave an avoided box for a clear side, and stay when both sides '
      'meet it', () {
    final moved = _place([_label(100, 100)], avoided: [_above(60, 100)]).single;
    expect(moved.text, _below(100, 100));

    final stays = _place(
      [_label(100, 100)],
      avoided: [_above(60, 100), _below(60, 100)],
    ).single;
    expect(stays.text, _above(100, 100));
  });
}
