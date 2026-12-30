import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../layout/layout_page.dart';

/// One field per `StratumChartLegend` constructor param, the `argsType` of
/// its stories.
class ChartLegendKnobs {
  const ChartLegendKnobs({
    required this.label,
    required this.value,
    required this.controller,
    required this.place,
    this.color = ColorEnum.brand,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
  });

  final RequiredPreset<String> label;
  final Preset<String> value;
  final Preset<StratumChartController> controller;
  final Preset<StratumChartPlace> place;
  final ColorEnum color;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;
}

/// The `controller` presets: `None`, then the one of a live chart the story
/// draws above the legend. The entry ties once `place` names a line too.
final chartLegendControllerPresets = <Preset<StratumChartController>>[
  const Preset.none(),
  Preset(
    'Live chart',
    (context) => LayoutStoryScope.held(context, StratumChartController.new),
  ),
];

/// The `place` presets: `None`, then the two lines of the live chart.
final chartLegendPlacePresets = <Preset<StratumChartPlace>>[
  const Preset.none(),
  Preset('First line', (context) => const StratumChartPlace.series(0)),
  Preset('Second line', (context) => const StratumChartPlace.series(1)),
];

/// The `customWidth` presets: `None`, then 120 and 240 px.
final chartLegendCustomWidthPresets = customSizePresets(const [120.0, 240.0]);

/// The `customHeight` presets: `None`, then the two heights Figma draws.
final chartLegendCustomHeightPresets = customSizePresets(const [16.0, 24.0]);
