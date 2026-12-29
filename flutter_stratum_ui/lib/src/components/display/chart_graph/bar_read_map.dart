import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_read_map.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:meta/meta.dart';

/// The bars of a bar chart, each one item over its whole place; a bar with a
/// down value is one item with two values.
@internal
class BarReadMap implements ChartReadMap {
  new({
    required this._bars,
    required this._color,
    required this._downColor,
    this._seriesLabel,
    this._downSeriesLabel,
  });

  final List<StratumBar> _bars;

  /// The colors of the values whose bar has none of its own.
  final ColorEnum _color;
  final ColorEnum _downColor;
  final String? _seriesLabel;
  final String? _downSeriesLabel;

  @override
  int get count => _bars.length;

  @override
  StratumChartPlace placeAt(int index) => StratumChartPlace.bar(index);

  @override
  int? indexOf(StratumChartPlace? place) => switch (place) {
    StratumChartBarPlace(:final index) when index >= 0 && index < count =>
      index,
    _ => null,
  };

  @override
  int? indexAt(Offset local, Size size) {
    if (count == 0 || size.width <= 0) return null;
    return (local.dx * count / size.width).floor().clamp(0, count - 1);
  }

  @override
  int? step(int? from, ChartReadStep step) => stepAlongRow(count, from, step);

  @override
  StratumChartHit hitOf(int index) {
    final bar = _bars[index];
    final downValue = bar.downValue;
    return StratumChartHit(
      place: placeAt(index),
      label: bar.label,
      values: [
        StratumChartHitValue(
          seriesIndex: 0,
          seriesLabel: _seriesLabel,
          index: index,
          value: downValue == null ? _finite(bar.value) : _amount(bar.value),
          color: bar.color ?? _color,
        ),
        if (downValue != null)
          StratumChartHitValue(
            seriesIndex: 1,
            seriesLabel: _downSeriesLabel,
            index: index,
            value: _amount(downValue),
            color: bar.downColor ?? _downColor,
          ),
      ],
    );
  }

  @override
  Rect bandOf(int index, Size size) {
    final width = size.width / count;
    return Rect.fromLTWH(index * width, 0, width, size.height);
  }

  @override
  Rect anchorOf(int index, Size size) => bandOf(index, size);

  @override
  StratumChartHit? hitOfSeries(int series) => null;

  num _finite(num value) => value.isFinite ? value : 0;

  /// [value] as the chart draws one of a pair, never below zero.
  num _amount(num value) => math.max(0, _finite(value));
}
