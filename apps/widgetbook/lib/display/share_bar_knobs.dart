import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/preset.dart';
import 'line_chart_knobs.dart' show chartTooltipPresets;

/// One field per `StratumShareBar` constructor param, the `argsType` of its
/// stories.
class ShareBarKnobs {
  const ShareBarKnobs({
    required this.shares,
    required this.periodLabel,
    required this.formatValue,
    required this.loadingLabel,
    required this.noDataLabel,
    required this.chartTypeLabel,
    required this.semanticsLabel,
    required this.readerLabel,
    required this.controller,
    this.showHover = true,
    required this.tooltip,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    this.selectable = false,
  });

  final RequiredPreset<List<StratumShare>> shares;
  final Preset<String> periodLabel;
  final Preset<String Function(num value)> formatValue;
  final Preset<String> loadingLabel;
  final Preset<String> noDataLabel;
  final Preset<String> chartTypeLabel;
  final Preset<String> semanticsLabel;
  final Preset<String> readerLabel;
  final Preset<StratumChartController> controller;
  final bool showHover;
  final Preset<StratumChartTooltip> tooltip;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;

  /// Sets `onSelectionChanged`, which lets a tap or Enter pick.
  final bool selectable;
}

/// The `tooltip` presets of the share bar: the shared ones without `Own
/// words`, whose two formats a share bar card never calls.
final shareBarTooltipPresets = [
  for (final preset in chartTooltipPresets)
    if (preset.name != 'Own words') preset,
];
