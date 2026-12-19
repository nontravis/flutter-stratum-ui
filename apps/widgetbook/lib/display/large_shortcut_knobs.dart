import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/large_shortcut/stratum_large_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumLargeShortcut` constructor param, the `argsType` of
/// its stories.
class LargeShortcutKnobs {
  const LargeShortcutKnobs({
    required this.keyboardKey,
    this.darkKeys = false,
    this.pressesOnKey = false,
    required this.semanticLabel,
    required this.customWidth,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    required this.customStyle,
    required this.metrics,
    this.pressable = false,
  });

  final RequiredPreset<StratumKey> keyboardKey;
  final bool darkKeys;
  final bool pressesOnKey;
  final Preset<String> semanticLabel;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final FullWidgetState state;

  final bool disabled;
  final Preset<WidgetStyle> customStyle;
  final Preset<StratumLargeShortcutMetrics> metrics;

  /// Whether the cap reports each press.
  final bool pressable;
}

/// The `customHeight` presets of the large shortcut: `None`, then 40, 60, 72 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final largeShortcutCustomHeightPresets = customSizePresets(const [
  40.0,
  60.0,
  72.0,
]);

/// The `customWidth` presets of the large shortcut: `None`, then 40, 96, 160 px.
///
/// One is narrower than the default content, the rest wider.
final largeShortcutCustomWidthPresets = customSizePresets(const [
  40.0,
  96.0,
  160.0,
]);

/// `None`, which leaves the cap on its one step, then one model built by
/// `copyWith` on it: a larger character.
final largeShortcutMetricsPresets = <Preset<StratumLargeShortcutMetrics>>[
  const Preset.none(),
  Preset(
    'Larger character',
    (context) =>
        StratumLargeShortcutMetrics.of(WidgetSize.medium)
            .copyWith(characterSize: 32),
  ),
];
