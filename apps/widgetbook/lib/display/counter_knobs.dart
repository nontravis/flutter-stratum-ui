import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumCounter` constructor param, the `argsType` of its
/// stories.
class CounterKnobs {
  const CounterKnobs({
    this.count = 3,
    this.max = 99,
    required this.semanticsLabel,
    this.variant = StratumCounterVariant.filled,
    this.color = StratumBadgeColor.brand,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.themeMode,
    required this.customStyle,
    required this.metrics,
  });

  final int count;
  final int max;
  final Preset<String> semanticsLabel;
  final StratumCounterVariant variant;
  final StratumBadgeColor color;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final ThemeMode? themeMode;
  final Preset<StratumChipStyle> customStyle;
  final Preset<StratumCounterMetrics> metrics;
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

/// `None`, which leaves a counter on the Figma step of its size, then the
/// small step's height, and the large step with a taller box.
final counterMetricsPresets = <Preset<StratumCounterMetrics>>[
  const Preset.none(),
  Preset('Small step', (context) => StratumCounterMetrics.of(WidgetSize.small)),
  Preset(
    'Tall box',
    (context) =>
        StratumCounterMetrics.of(WidgetSize.large).copyWith(height: 32),
  ),
];
