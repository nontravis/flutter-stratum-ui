import 'package:flutter_stratum_ui/src/components/common/model/status_dot/stratum_status_dot_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumStatusDot` constructor param, the `argsType` of its
/// stories.
///
/// `decorative` has no param on the main constructor: it picks the
/// `StratumStatusDot.decorative` form, which takes no label.
class StatusDotKnobs {
  const StatusDotKnobs({
    required this.semanticsLabel,
    this.color = ColorEnum.brand,
    this.size,
    required this.customSize,
    required this.customStyle,
    required this.metrics,
    this.decorative = false,
  });

  final RequiredPreset<String> semanticsLabel;
  final ColorEnum color;
  final WidgetSize? size;
  final Preset<double> customSize;
  final Preset<WidgetStyle> customStyle;
  final Preset<StratumStatusDotMetrics> metrics;
  final bool decorative;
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
