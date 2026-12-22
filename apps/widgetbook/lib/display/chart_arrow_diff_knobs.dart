import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';

import '../kit/preset.dart';

/// One field per `StratumChartArrowDiff` constructor param, the `argsType` of
/// its stories.
class ChartArrowDiffKnobs {
  const ChartArrowDiffKnobs({
    this.percent = 1.54,
    required this.upLabel,
    required this.downLabel,
    required this.noChangeLabel,
    required this.customStyle,
  });

  final double percent;
  final Preset<String> upLabel;
  final Preset<String> downLabel;
  final Preset<String> noChangeLabel;
  final Preset<WidgetStyle> customStyle;
}
