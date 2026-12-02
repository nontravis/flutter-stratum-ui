import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumCounter` constructor param, the `argsType` of its
/// stories.
class CounterKnobs {
  const CounterKnobs({
    this.count = 3,
    this.max = 99,
    this.variant = StratumCounterVariant.filled,
    this.color = StratumBadgeColor.brand,
    this.size,
    required this.customHeight,
    required this.customWidth,
    required this.semanticsLabel,
    required this.customStyle,
  });

  final int count;
  final int max;
  final StratumCounterVariant variant;
  final StratumBadgeColor color;
  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final Preset<String> semanticsLabel;
  final Preset<StratumChipStyle> customStyle;
}

/// The `customHeight` presets of the counter: `None`, then 14, 18, 22, 32 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final counterCustomHeightPresets = customSizePresets(const [
  14.0,
  18.0,
  22.0,
  32.0,
]);

/// The `customWidth` presets of the counter: `None`, then 12, 32, 48 px.
///
/// One is narrower than the default content, the rest wider.
final counterCustomWidthPresets = customSizePresets(const [12.0, 32.0, 48.0]);
