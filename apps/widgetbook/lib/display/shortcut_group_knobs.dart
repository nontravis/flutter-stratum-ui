import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut_group/stratum_shortcut_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumShortcutGroup` constructor param, the `argsType` of
/// its stories.
class ShortcutGroupKnobs {
  const ShortcutGroupKnobs({
    required this.keys,
    this.onColor = false,
    this.pressesOnKey = false,
    required this.semanticLabel,
    this.style = StratumShortcutStyle.button,
    this.size,
    required this.customWidth,
    required this.customHeight,
    required this.customStyle,
    required this.metrics,
    required this.shortcutMetrics,
  });

  final RequiredPreset<List<StratumKey>> keys;
  final bool onColor;
  final bool pressesOnKey;
  final Preset<String> semanticLabel;
  final StratumShortcutStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final Preset<WidgetStyle> customStyle;
  final Preset<StratumShortcutGroupMetrics> metrics;
  final Preset<StratumShortcutMetrics> shortcutMetrics;
}

/// The `customHeight` presets of the shortcut group: `None`, then 14, 18, 22, 32 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final shortcutGroupCustomHeightPresets = customSizePresets(const [
  14.0,
  18.0,
  22.0,
  32.0,
]);

/// The `customWidth` presets of the shortcut group: `None`, then 12, 32, 64 px.
///
/// One is narrower than the default content, the rest wider.
final shortcutGroupCustomWidthPresets = customSizePresets(const [
  12.0,
  32.0,
  64.0,
]);

/// `None`, which leaves the group on the gap its size picks, then one model
/// built by `copyWith` on the medium step: a wide gap.
final shortcutGroupMetricsPresets = <Preset<StratumShortcutGroupMetrics>>[
  const Preset.none(),
  Preset(
    'Wide gap',
    (context) =>
        StratumShortcutGroupMetrics.of(WidgetSize.medium).copyWith(gap: 12),
  ),
];

/// `None`, which leaves every cap on the step its size picks, then one model
/// built by `copyWith` on the medium step: a larger glyph on every cap.
///
/// The model carries the medium face height, so each cap takes it at any size.
final shortcutGroupShortcutMetricsPresets = <Preset<StratumShortcutMetrics>>[
  const Preset.none(),
  Preset(
    'Larger glyph',
    (context) =>
        StratumShortcutMetrics.of(WidgetSize.medium).copyWith(glyph: 20),
  ),
];
