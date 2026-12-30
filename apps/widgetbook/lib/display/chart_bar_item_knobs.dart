import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumChartBarItem` constructor param, the `argsType` of
/// its stories.
class ChartBarItemKnobs {
  const ChartBarItemKnobs({
    this.percent = 40,
    this.showBackground = true,
    this.selected = false,
    this.color = ColorEnum.brand,
    required this.customWidth,
    this.loading = false,
    required this.customStyle,
  });

  final int percent;
  final bool showBackground;
  final bool selected;
  final ColorEnum color;
  final Preset<double> customWidth;
  final bool loading;
  final Preset<WidgetStyle> customStyle;
}

/// The `customWidth` presets: `None`, then 12, 24, 40 px.
final chartBarItemCustomWidthPresets = customSizePresets(const [
  12.0,
  24.0,
  40.0,
]);
