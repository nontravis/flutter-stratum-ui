import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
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
    required this.customHeight,
    required this.customWidth,
    this.maxLines,
    required this.customStyle,
  });

  final RequiredPreset<String> label;
  final StratumStatusIndicatorVariant variant;
  final ColorEnum color;
  final StratumDotPosition dotPosition;
  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final int? maxLines;
  final Preset<StratumChipStyle> customStyle;
}

/// The `customHeight` presets of the status indicator: `None`, then 14, 20, 28, 40 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final statusIndicatorCustomHeightPresets = customSizePresets(const [
  14.0,
  20.0,
  28.0,
  40.0,
]);

/// The `customWidth` presets of the status indicator: `None`, then 40, 72, 120 px.
///
/// One is narrower than the default content, the rest wider.
final statusIndicatorCustomWidthPresets = customSizePresets(const [
  40.0,
  72.0,
  120.0,
]);
