import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_place.freezed.dart';

/// One item of a chart. Charts and legends mean the same item by equal places.
@valueModel
sealed class StratumChartPlace with _$StratumChartPlace {
  /// The moment [date] on a line chart, read across all its lines.
  ///
  /// - [date]: the exact moment of a point; its day alone finds only a point at
  ///   midnight
  const factory date(DateTime date) = StratumChartDatePlace;

  /// The bar at [index] in the order the app gave.
  const factory bar(int index) = StratumChartBarPlace;

  /// The main category at [index] in the order the app gave.
  ///
  /// - [part]: the index of one of its parts; null means the whole category
  /// - [subpart]: the index of a part of that [part], which it needs
  @Assert(
    'part != null || subpart == null',
    'StratumChartPlace.slice needs a part for its subpart.',
  )
  const factory slice(int index, {int? part, int? subpart}) =
      StratumChartSlicePlace;

  /// The whole line at [index] in the order the app gave.
  const factory series(int index) = StratumChartSeriesPlace;
}
