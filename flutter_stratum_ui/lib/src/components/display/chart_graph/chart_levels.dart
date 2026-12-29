import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:meta/meta.dart';

/// The most levels a chart draws: the categories, their parts, and the parts
/// of those.
const _maxDepth = 3;

/// How far the parts may miss their item's value, as a share of that value.
const _tolerance = 1e-6;

/// The shades the parts of a category take before they start again.
@internal
const chartPartShades = 3;

/// A main category as either chart gives it.
@internal
class ChartCategory {
  const new({
    required this.label,
    required this.value,
    required this.color,
    this.parts = const [],
  });

  final String label;
  final num value;
  final ColorEnum color;
  final List<StratumChartPart> parts;
}

/// One drawn category or part.
@internal
class ChartLevelItem {
  const new({
    required this.place,
    required this.level,
    required this.parent,
    required this.children,
    required this.names,
    required this.value,
    required this.share,
    required this.drawn,
    required this.color,
    required this.shade,
    required this.step,
  });

  /// Its indexes as the app gave them, dropped parts counted.
  final StratumChartSlicePlace place;

  /// Its index among the items it stands with: the categories, or the parts of
  /// its parent.
  int get indexInParent => place.subpart ?? place.part ?? place.index;

  /// 0 is the outer ring or the top row.
  final int level;

  /// The index of the item it is a part of, null for a category.
  final int? parent;

  /// The indexes of its drawn parts.
  final List<int> children;

  /// The labels from the category down to this item.
  final List<String> names;

  final num value;

  /// Its true share of the whole chart, from 0 to 1.
  final double share;

  /// The share of its parent it draws over, from 0 to 1; of the whole chart
  /// for a category.
  final double drawn;

  /// The color of its category.
  final ColorEnum color;

  /// Which shade of [color] its part of the category takes, from 0; 0 for the
  /// category itself.
  final int shade;

  /// Its order among the drawn parts of a part, from 0; 0 on the levels above.
  final int step;
}

/// The drawn items, in outline order: a category, its first part and what
/// that holds, its next part, then the next category.
@internal
class ChartLevels {
  /// A debug build stops on a fourth level and on parts that miss their
  /// item's value.
  factory of(List<ChartCategory> categories) {
    assert(_faultIn(categories) == null, _faultIn(categories));
    return ChartLevels.unchecked(categories);
  }

  /// The levels as a release build makes them: a fourth level is dropped, and
  /// parts that miss their item's value share its room among themselves.
  @visibleForTesting
  new unchecked(List<ChartCategory> categories)
    : items = List.unmodifiable(_LevelsBuilder(categories).build());

  final List<ChartLevelItem> items;

  late final List<List<int>> _levels = [
    for (var level = 0; level < _maxDepth; level++)
      List.unmodifiable([
        for (final (index, item) in items.indexed)
          if (item.level == level) index,
      ]),
  ];

  /// From 1 to 3; 1 with no item.
  int get depth => math.max(1, _levels.where((row) => row.isNotEmpty).length);

  /// The indexes on [level], along the ring or the row.
  List<int> itemsOn(int level) => _levels[level];

  /// What stays in full color while [index] is read: it, every one above, and
  /// every one below.
  Set<int> litBy(int index) => {..._above(index), index, ..._below(index)};

  /// The item [step] leads to from the item [from], null for nothing read; the
  /// result is null when these levels have no use for the step.
  int? step(int? from, ChartReadStep step) {
    if (items.isEmpty) return null;
    return switch (step) {
      ChartReadStep.up || ChartReadStep.down when depth == 1 => null,
      ChartReadStep.up when from != null => items[from].parent ?? from,
      ChartReadStep.down when from != null =>
        items[from].children.firstOrNull ?? from,
      ChartReadStep.up || ChartReadStep.down => itemsOn(0).first,
      ChartReadStep.next ||
      ChartReadStep.previous => stepAlongRow(items.length, from, step),
      ChartReadStep.left ||
      ChartReadStep.right ||
      ChartReadStep.first ||
      ChartReadStep.last => _alongLevel(from, step),
    };
  }

  int? _alongLevel(int? from, ChartReadStep step) {
    final row = itemsOn(from == null ? 0 : items[from].level);
    final position = from == null ? null : row.indexOf(from);
    final target = stepAlongRow(row.length, position, step);
    return target == null ? null : row[target];
  }

  Iterable<int> _above(int index) sync* {
    for (var at = items[index].parent; at != null; at = items[at].parent) {
      yield at;
    }
  }

  Iterable<int> _below(int index) sync* {
    for (final child in items[index].children) {
      yield child;
      yield* _below(child);
    }
  }
}

/// Lists the items of [_categories] depth first, which is the outline order.
class _LevelsBuilder {
  new(this._categories)
    : _wholes = [for (final category in _categories) _wholeOf(category)];

  final List<ChartCategory> _categories;

  /// Each category as a part, so one split serves every level.
  final List<StratumChartPart> _wholes;

  final List<ChartLevelItem> _items = [];

  late final double _total = _sumOf(_wholes, _drawnIn(_wholes));

  List<ChartLevelItem> build() {
    _addAll(_wholes, parent: null);
    return _items;
  }

  /// Adds the drawn [parts] of the item [parent], each with what it holds, and
  /// gives their indexes.
  List<int> _addAll(List<StratumChartPart> parts, {required int? parent}) {
    final drawn = _drawnIn(parts);
    final sum = _sumOf(parts, drawn);
    return [
      for (final (order, index) in drawn.indexed)
        _add(
          parts[index],
          index: index,
          order: order,
          drawn: parts[index].value / sum,
          parent: parent,
        ),
    ];
  }

  /// Adds [part], the one at [index] among its siblings and at [order] among
  /// those drawn, and gives its index.
  int _add(
    StratumChartPart part, {
    required int index,
    required int order,
    required double drawn,
    required int? parent,
  }) {
    final own = _items.length;
    final above = parent == null ? null : _items[parent];
    final level = above == null ? 0 : above.level + 1;
    final place = _placeOf(index, above?.place);
    final children = <int>[];
    _items.add(
      ChartLevelItem(
        place: place,
        level: level,
        parent: parent,
        children: UnmodifiableListView(children),
        names: List.unmodifiable([...?above?.names, part.label]),
        value: part.value,
        share: part.value / _total,
        drawn: drawn,
        color: _categories[place.index].color,
        shade: switch (level) {
          0 => 0,
          1 => order % chartPartShades,
          _ => above!.shade,
        },
        step: level < 2 ? 0 : order,
      ),
    );
    if (level + 1 < _maxDepth) {
      children.addAll(_addAll(part.parts, parent: own));
    }
    return own;
  }

  StratumChartSlicePlace _placeOf(int index, StratumChartSlicePlace? above) =>
      switch (above) {
        null => StratumChartSlicePlace(index),
        StratumChartSlicePlace(index: final category, part: null) =>
          StratumChartSlicePlace(category, part: index),
        StratumChartSlicePlace(index: final category, :final part) =>
          StratumChartSlicePlace(category, part: part, subpart: index),
      };
}

StratumChartPart _wholeOf(ChartCategory category) => StratumChartPart(
  label: category.label,
  value: category.value,
  parts: category.parts,
);

/// The indexes of the [parts] with a finite value above zero; none when their
/// sum overflows, which no split can hold.
List<int> _drawnIn(List<StratumChartPart> parts) {
  final counted = _countedIn(parts);
  return _sumOf(parts, counted).isFinite ? counted : const [];
}

List<int> _countedIn(List<StratumChartPart> parts) => [
  for (final (index, part) in parts.indexed)
    if (part.value.isFinite && part.value > 0) index,
];

double _sumOf(List<StratumChartPart> parts, List<int> indexes) =>
    indexes.fold(0, (sum, index) => sum + parts[index].value);

/// What a debug build stops on in [categories], or null when they are sound.
String? _faultIn(List<ChartCategory> categories) =>
    _faultAmong([for (final category in categories) _wholeOf(category)], 0);

String? _faultAmong(List<StratumChartPart> items, int level) {
  for (final index in _drawnIn(items)) {
    final fault = _faultOf(items[index], level);
    if (fault != null) return fault;
  }
  return null;
}

String? _faultOf(StratumChartPart item, int level) {
  final counted = _countedIn(item.parts);
  if (counted.isEmpty) return null;
  if (level + 1 == _maxDepth) {
    return 'A chart draws $_maxDepth levels at most, but "${item.label}" on '
        'the last one has parts of its own.';
  }
  final sum = _sumOf(item.parts, counted);
  if ((sum - item.value).abs() > item.value * _tolerance) {
    return 'The parts of "${item.label}" add up to $sum, not to its value '
        '${item.value}.';
  }
  return _faultAmong(item.parts, level + 1);
}
