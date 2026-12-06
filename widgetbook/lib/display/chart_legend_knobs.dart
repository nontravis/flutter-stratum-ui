import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumChartLegend` constructor param, the `argsType` of
/// its stories.
class ChartLegendKnobs {
  const ChartLegendKnobs({
    this.color = ColorEnum.brand,
    required this.label,
    required this.value,
    this.loading = false,
    required this.customStyle,
  });

  final ColorEnum color;
  final RequiredPreset<String> label;
  final Preset<String> value;
  final bool loading;
  final Preset<WidgetStyle> customStyle;
}
