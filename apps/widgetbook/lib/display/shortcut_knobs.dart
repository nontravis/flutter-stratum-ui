import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumShortcut` constructor param, the `argsType` of its
/// stories.
class ShortcutKnobs {
  const ShortcutKnobs({
    required this.keyboardKey,
    this.pressesOnKey = false,
    required this.semanticLabel,
    this.style = StratumShortcutStyle.button,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    required this.customStyle,
    required this.metrics,
    this.pressable = false,
  });

  final RequiredPreset<StratumKey> keyboardKey;
  final bool pressesOnKey;
  final Preset<String> semanticLabel;
  final StratumShortcutStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final FullWidgetState state;

  final bool disabled;
  final Preset<WidgetStyle> customStyle;
  final Preset<StratumShortcutMetrics> metrics;

  /// Whether the cap reports each press.
  final bool pressable;
}

/// The `customHeight` presets of the shortcut: `None`, then 14, 18, 22, 32 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final shortcutCustomHeightPresets = customSizePresets(const [
  14.0,
  18.0,
  22.0,
  32.0,
]);

/// The `customWidth` presets of the shortcut: `None`, then 12, 32, 64 px.
///
/// One is narrower than the default content, the rest wider.
final shortcutCustomWidthPresets = customSizePresets(const [12.0, 32.0, 64.0]);

/// `None`, which leaves a cap on the step its size picks, then one model built
/// by `copyWith` on the medium step: a larger glyph.
///
/// The model carries the medium face height, so the cap takes it at any size.
final shortcutMetricsPresets = <Preset<StratumShortcutMetrics>>[
  const Preset.none(),
  Preset(
    'Larger glyph',
    (context) =>
        StratumShortcutMetrics.of(WidgetSize.medium).copyWith(glyph: 20),
  ),
];
