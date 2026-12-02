import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumTag` constructor param, the `argsType` of its
/// stories.
class TagKnobs {
  const TagKnobs({
    required this.label,
    this.variant = StratumTagVariant.shaded,
    this.size,
    required this.customHeight,
    required this.customWidth,
    this.disabled = false,
    this.icon = SlotPreset.none,
    this.avatar = SlotPreset.none,
    this.maxLines,
    required this.onRemove,
    required this.removeLabel,
    required this.customStyle,
  });

  final RequiredPreset<String> label;
  final StratumTagVariant variant;
  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final bool disabled;
  final SlotPreset icon;

  /// A `StratumSlot` placeholder stands in for the caller's avatar.
  final SlotPreset avatar;
  final int? maxLines;
  final Preset<VoidCallback> onRemove;
  final Preset<String> removeLabel;
  final Preset<StratumChipStyle> customStyle;
}

/// The `customHeight` presets of the tag: `None`, then 14, 20, 28, 40 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final tagCustomHeightPresets = customSizePresets(const [
  14.0,
  20.0,
  28.0,
  40.0,
]);

/// The `customWidth` presets of the tag: `None`, then 40, 72, 120 px.
///
/// One is narrower than the default content, the rest wider.
final tagCustomWidthPresets = customSizePresets(const [40.0, 72.0, 120.0]);
