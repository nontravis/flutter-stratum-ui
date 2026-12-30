/// @docImport 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_pie_center.freezed.dart';

/// What the hole of a pie chart shows.
///
/// The chart fills it with the icon, the name, the value, and the share of the
/// slice that is read or selected, and with [label] and [value] while none is.
/// It takes no pointer and no focus, and a screen reader skips it.
@valueModel
class StratumPieCenter with _$StratumPieCenter {
  const new({
    this.size,
    this.label,
    this.value,
    this.showPercent = true,
    this.slotBuilder,
  }) : assert(
         label != '',
         'StratumPieCenter.label must not be empty; pass null for no label.',
       );

  /// Small, medium, or large; any other size takes the nearer one.
  ///
  /// Null takes the largest one in which every value of the chart clears the
  /// ring. One set here stays, even where a value is cut.
  final WidgetSize? size;

  /// The words over [value] at rest, such as "Total"; null for none.
  final String? label;

  /// The number at rest, worded by [StratumPieChart.formatValue]; null for
  /// none.
  final num? value;

  /// Whether the share of a slice shows; the small size never shows it.
  final bool showPercent;

  /// Builds a widget of the app's own in place of the lines, for the slice that
  /// is read or selected, or for null at rest.
  ///
  /// When it returns null, the lines show, or where they have no room the card
  /// names the slice. The widget stands in the middle and is cut at the ring.
  final Widget? Function(BuildContext context, StratumChartHit? hit)?
  slotBuilder;
}
