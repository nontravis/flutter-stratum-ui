import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumStatusIndicator` constructor param, the `argsType`
/// of its stories.
class StatusIndicatorKnobs {
  const StatusIndicatorKnobs({
    required this.label,
    this.variant = StratumStatusIndicatorVariant.outline,
    this.color = ColorEnum.green,
    this.dotPosition = StratumDotPosition.start,
    this.size,
    this.maxLines,
    required this.customStyle,
  });

  final RequiredPreset<String> label;
  final StratumStatusIndicatorVariant variant;
  final ColorEnum color;
  final StratumDotPosition dotPosition;
  final WidgetSize? size;
  final int? maxLines;
  final Preset<StratumChipStyle> customStyle;
}
