import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumLargeShortcutGroup` constructor param, the `argsType` of
/// its stories.
class LargeShortcutGroupKnobs {
  const LargeShortcutGroupKnobs({
    required this.keys,
    this.showBackground = true,
    this.darkKeys = false,
    this.pressesOnKey = false,
    required this.semanticLabel,
    required this.customWidth,
    required this.customHeight,
    required this.customStyle,
    required this.largeShortcutMetrics,
  });

  final RequiredPreset<List<StratumKey>> keys;
  final bool showBackground;
  final bool darkKeys;
  final bool pressesOnKey;
  final Preset<String> semanticLabel;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final Preset<WidgetStyle> customStyle;
  final Preset<StratumLargeShortcutMetrics> largeShortcutMetrics;
}

/// The `customHeight` presets of the large shortcut group: `None`, then 40, 60, 72 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final largeShortcutGroupCustomHeightPresets = customSizePresets(const [
  40.0,
  60.0,
  72.0,
]);

/// The `customWidth` presets of the large shortcut group: `None`, then 40, 96, 160 px.
///
/// One is narrower than the default content, the rest wider.
final largeShortcutGroupCustomWidthPresets = customSizePresets(const [
  40.0,
  96.0,
  160.0,
]);

/// `None`, which leaves every cap on the one step, then one model built by
/// `copyWith` on it: a larger character on every cap.
final largeShortcutGroupLargeShortcutMetricsPresets =
    <Preset<StratumLargeShortcutMetrics>>[
      const Preset.none(),
      Preset(
        'Larger character',
        (context) =>
            StratumLargeShortcutMetrics.of(WidgetSize.medium)
                .copyWith(characterSize: 32),
      ),
    ];
