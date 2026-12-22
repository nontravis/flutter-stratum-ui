import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_dot/stratum_status_dot_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_dot_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_status_indicator_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_status_indicator_variant.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumStatusIndicator` constructor param, the `argsType`
/// of its stories.
class StatusIndicatorKnobs {
  const StatusIndicatorKnobs({
    required this.label,
    this.dotPosition = StratumDotPosition.start,
    this.maxLines,
    this.variant = StratumStatusIndicatorVariant.outline,
    this.color = ColorEnum.green,
    this.size,
    required this.customWidth,
    required this.customHeight,
    required this.customStyle,
    required this.metrics,
    required this.statusDotMetrics,
  });

  final RequiredPreset<String> label;
  final StratumDotPosition dotPosition;
  final int? maxLines;
  final StratumStatusIndicatorVariant variant;
  final ColorEnum color;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final Preset<StratumChipStyle> customStyle;
  final Preset<StratumStatusIndicatorMetrics> metrics;
  final Preset<StratumStatusDotMetrics> statusDotMetrics;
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

/// `None`, which leaves an indicator on the Figma step of its size, then the
/// small step's height, and the large step with a taller box.
final statusIndicatorMetricsPresets = <Preset<StratumStatusIndicatorMetrics>>[
  const Preset.none(),
  Preset(
    'Small step',
    (context) => StratumStatusIndicatorMetrics.of(WidgetSize.small),
  ),
  Preset(
    'Tall box',
    (context) =>
        StratumStatusIndicatorMetrics.of(WidgetSize.large).copyWith(height: 44),
  ),
];

/// `None`, which leaves the dot on the Figma step, then a 12 px and a 16 px
/// side that the dot and its slot share.
final statusIndicatorDotMetricsPresets = <Preset<StratumStatusDotMetrics>>[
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
