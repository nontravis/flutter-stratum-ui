import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumChartLegend` constructor param, the `argsType` of
/// its stories.
class ChartLegendKnobs {
  const ChartLegendKnobs({
    required this.label,
    required this.value,
    this.color = ColorEnum.brand,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.loading = false,
    required this.customStyle,
  });

  final RequiredPreset<String> label;
  final Preset<String> value;
  final ColorEnum color;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool loading;
  final Preset<WidgetStyle> customStyle;
}

/// The `customWidth` presets: `None`, then 120 and 240 px.
final chartLegendCustomWidthPresets = customSizePresets(const [120.0, 240.0]);

/// The `customHeight` presets: `None`, then the two heights Figma draws.
final chartLegendCustomHeightPresets = customSizePresets(const [16.0, 24.0]);
