import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_widths.dart';
import 'package:meta/meta.dart';

/// The parts of a share bar in outline order, each one item over its box and
/// half the gap on each side.
@internal
class ShareReadMap implements ChartReadMap {
  const new(this.levels);

  final ChartLevels levels;

  /// The parts drawn: a category, its first part and what that holds, its next
  /// part, then the next category.
  List<ChartLevelItem> get items => levels.items;

  /// How many rows the bar has.
  int get rows => levels.depth;

  @override
  int get count => items.length;

  @override
  StratumChartPlace placeAt(int index) => items[index].place;

  @override
  int? indexOf(StratumChartPlace? place) {
    final index = items.indexWhere((item) => item.place == place);
    return index < 0 ? null : index;
  }

  /// Over the empty place below an item with no parts it is that item.
  @override
  int? indexAt(Offset local, Size size) {
    if (count == 0 || size.isEmpty) return null;
    final split = shareRowWidths(levels, size.width);
    int nearest(List<int> row) => row.firstWhere((index) {
      final span = split.items[index];
      return local.dx < span.start + span.width + split.gap / 2;
    }, orElse: () => row.last);
    var index = nearest(levels.itemsOn(0));
    for (var below = _rowAt(local.dy, size.height); below > 0; below--) {
      final children = items[index].children;
      if (children.isEmpty) break;
      index = nearest(children);
    }
    return index;
  }

  int _rowAt(double y, double height) {
    final gap = shareRowGap(height, rows);
    final pitch = shareRowHeight(height, rows) + gap;
    return ((y + gap / 2) / pitch).floor().clamp(0, rows - 1);
  }

  @override
  int? step(int? from, ChartReadStep step) => levels.step(from, step);

  @override
  StratumChartHit hitOf(int index) {
    final item = items[index];
    final name = item.names.last;
    return StratumChartHit(
      place: item.place,
      label: name,
      values: [
        StratumChartHitValue(
          seriesIndex: 0,
          seriesLabel: name,
          index: item.indexInParent,
          value: item.value,
          color: item.color,
          share: item.share,
        ),
      ],
    );
  }

  @override
  Rect bandOf(int index, Size size) {
    final part = anchorOf(index, size);
    final item = items[index];
    final across = shareRowWidths(levels, size.width).gap / 2;
    final down = shareRowGap(size.height, rows) / 2;
    final isLowest = item.children.isEmpty;
    return Rect.fromLTRB(
      math.max(0, part.left - across),
      item.level == 0 ? 0 : part.top - down,
      math.min(size.width, part.right + across),
      isLowest ? size.height : part.bottom + down,
    );
  }

  @override
  Rect anchorOf(int index, Size size) => boxesOn(size)[index];

  /// Where each part stands on a bar of [size], from the start side: at rest,
  /// or drawn over the shares [drawn] of its parent while it moves.
  List<Rect> boxesOn(Size size, {List<double>? drawn}) {
    final height = shareRowHeight(size.height, rows);
    final pitch = height + shareRowGap(size.height, rows);
    final spans = shareRowWidths(levels, size.width, drawn: drawn).items;
    return [
      for (final (index, span) in spans.indexed)
        Rect.fromLTWH(
          span.start,
          items[index].level * pitch,
          span.width,
          height,
        ),
    ];
  }

  @override
  StratumChartHit? hitOfSeries(int series) => null;
}
