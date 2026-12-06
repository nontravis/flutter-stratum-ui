import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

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
