import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_levels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar_widths.dart';
import 'package:meta/meta.dart';

/// The parts of a share bar, each one item over its width and half the gap on
/// each side.
@internal
class ShareReadMap implements ChartReadMap {
  new(ChartLevels levels)
    : items = [for (final index in levels.itemsOn(0)) levels.items[index]];

  /// The parts drawn, from the start side.
  final List<ChartLevelItem> items;

  @override
  int get count => items.length;

  @override
  StratumChartPlace placeAt(int index) => items[index].place;

  @override
  int? indexOf(StratumChartPlace? place) {
    final index = items.indexWhere((item) => item.place == place);
    return index < 0 ? null : index;
  }

  @override
  int? indexAt(Offset local, Size size) {
    if (count == 0 || size.width <= 0) return null;
    final split = _splitAt(size.width);
    var end = -split.gap / 2;
    for (final (index, width) in split.widths.indexed) {
      end += width + split.gap;
      if (local.dx < end) return index;
    }
    return count - 1;
  }

  @override
  int? step(int? from, ChartReadStep step) => stepAlongRow(count, from, step);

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
          index: item.place.index,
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
    final reach = _splitAt(size.width).gap / 2;
    return Rect.fromLTRB(
      index == 0 ? 0 : part.left - reach,
      0,
      index == count - 1 ? size.width : part.right + reach,
      size.height,
    );
  }

  @override
  Rect anchorOf(int index, Size size) => boxesOn(size)[index];

  /// Where each part stands at rest on a bar of [size], from the start side.
  List<Rect> boxesOn(Size size) {
    final split = _splitAt(size.width);
    var start = 0.0;
    final boxes = <Rect>[];
    for (final width in split.widths) {
      boxes.add(Rect.fromLTWH(start, 0, width, size.height));
      start += width + split.gap;
    }
    return boxes;
  }

  @override
  StratumChartHit? hitOfSeries(int series) => null;

  ShareBarWidths _splitAt(double width) =>
      shareBarWidths([for (final item in items) item.drawn], width);
}
