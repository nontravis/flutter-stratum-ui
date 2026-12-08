import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumChartBarItem` constructor param, the `argsType` of
/// its stories.
class ChartBarItemKnobs {
  const ChartBarItemKnobs({
    this.percent = 40,
    this.showBackground = true,
    this.selected = false,
    this.color = ColorEnum.brand,
    this.loading = false,
    required this.customStyle,
  });

  final int percent;
  final bool showBackground;
  final bool selected;
  final ColorEnum color;
  final bool loading;
  final Preset<WidgetStyle> customStyle;
}
