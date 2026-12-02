import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumShortcutGroup` constructor param, the `argsType` of
/// its stories.
class ShortcutGroupKnobs {
  const ShortcutGroupKnobs({
    required this.keys,
    this.style = StratumShortcutStyle.button,
    this.size,
    required this.customHeight,
    required this.customWidth,
    this.onColor = false,
    this.pressesOnKey = false,
    required this.semanticLabel,
    required this.customStyle,
  });

  final RequiredPreset<List<StratumKey>> keys;
  final StratumShortcutStyle style;
  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final bool onColor;
  final bool pressesOnKey;
  final Preset<String> semanticLabel;
  final Preset<WidgetStyle> customStyle;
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
