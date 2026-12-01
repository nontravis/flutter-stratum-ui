import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';

/// One field per `StratumStatusDot` constructor param, the `argsType` of its
/// stories.
///
/// `decorative` has no param on the main constructor: it picks the
/// `StratumStatusDot.decorative` form, which takes no label.
class StatusDotKnobs {
  const StatusDotKnobs({
    this.color = ColorEnum.brand,
    this.size,
    required this.semanticsLabel,
    this.decorative = false,
    required this.customStyle,
  });

  final ColorEnum color;
  final WidgetSize? size;
  final RequiredPreset<String> semanticsLabel;
  final bool decorative;
  final Preset<WidgetStyle> customStyle;
}
