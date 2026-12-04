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
    required this.metrics,
    required this.customStyle,
  });

  final ColorEnum color;
  final WidgetSize? size;
  final Preset<double> customSize;
  final RequiredPreset<String> semanticsLabel;
  final bool decorative;
  final Preset<StratumStatusDotMetrics> metrics;
  final Preset<WidgetStyle> customStyle;
}

/// The `customSize` presets of the status dot: `None`, then 6, 12, 16 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final statusDotCustomSizePresets = customSizePresets(const [6.0, 12.0, 16.0]);

/// `None`, which leaves a dot on the Figma step, then a 12 px and a 16 px
/// side.
final statusDotMetricsPresets = <Preset<StratumStatusDotMetrics>>[
  const Preset.none(),
  Preset(
    'Side 12',
    (context) =>
        StratumStatusDotMetrics.of(WidgetSize.medium).copyWith(side: 12),
  ),
  Preset(
    'Side 16',
    (context) =>
        StratumStatusDotMetrics.of(WidgetSize.medium).copyWith(side: 16),
  ),
];
