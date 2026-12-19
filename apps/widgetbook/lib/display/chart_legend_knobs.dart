import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';

import '../kit/preset.dart';

/// One field per `StratumChartLegend` constructor param, the `argsType` of
/// its stories.
class ChartLegendKnobs {
  const ChartLegendKnobs({
    required this.label,
    required this.value,
    this.color = ColorEnum.brand,
    this.loading = false,
    required this.customStyle,
  });

  final RequiredPreset<String> label;
  final Preset<String> value;
  final ColorEnum color;
  final bool loading;
  final Preset<WidgetStyle> customStyle;
}
