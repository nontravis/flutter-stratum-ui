/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_chart_tooltip.freezed.dart';

/// What the small card by the item a chart reads shows.
///
/// The chart fills the card from its data and places it. A chart given null in
/// place of this, such as [StratumLineChart.tooltip], shows no card.
@valueModel
class StratumChartTooltip with _$StratumChartTooltip {
  const new({
    this.showDate = true,
    this.showChange = true,
    this.formatDate,
    this.formatChange,
    this.slotBuilder,
  });

  /// Whether the card opens with the date of the item, a bar's label, or the
  /// period of a pie.
  final bool showDate;

  /// Whether a line chart with one series shows the change from its start.
  final bool showChange;

  /// Words the date of an item; null words it as the chart's axis does, with
  /// the time of day when two items share a day.
  final String Function(DateTime date)? formatDate;

  /// Words a change in percent units, such as 33.3; null shows "+33.33%".
  final String Function(double percent)? formatChange;

  /// Builds a widget of the app's own under the values of an item, to look at
  /// only: it takes no pointer and no focus, and a screen reader skips it.
  ///
  /// Null, the builder or what it returns, shows none. The widget gets the
  /// card's width and must know its own: wrap one that sizes itself by a
  /// `LayoutBuilder` in a `SizedBox` with a width.
  final Widget? Function(BuildContext context, StratumChartHit hit)?
  slotBuilder;
}
