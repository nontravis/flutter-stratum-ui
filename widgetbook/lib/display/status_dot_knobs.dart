import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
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
    required this.customSize,
    required this.semanticsLabel,
    this.decorative = false,
    required this.customStyle,
  });

  final ColorEnum color;
  final WidgetSize? size;
  final Preset<double> customSize;
  final RequiredPreset<String> semanticsLabel;
  final bool decorative;
  final Preset<WidgetStyle> customStyle;
}

/// The `customSize` presets of the status dot: `None`, then 6, 12, 16 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final statusDotCustomSizePresets = customSizePresets(const [6.0, 12.0, 16.0]);
