import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumStatusDot` constructor param, the `argsType` of its
/// stories.
class StatusDotKnobs {
  const StatusDotKnobs({
    this.color = ColorEnum.brand,
    required this.semanticsLabel,
    required this.customStyle,
  });

  final ColorEnum color;
  final Preset<String> semanticsLabel;
  final Preset<WidgetStyle> customStyle;
}
