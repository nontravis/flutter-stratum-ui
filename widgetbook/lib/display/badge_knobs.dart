import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumBadge` constructor param, the `argsType` of its
/// stories.
class BadgeKnobs {
  const BadgeKnobs({
    required this.label,
    this.variant = StratumBadgeVariant.filled,
    this.color = StratumBadgeColor.brand,
    this.size,
    required this.customHeight,
    required this.customWidth,
    this.disabled = false,
    this.icon = SlotPreset.none,
    this.maxLines,
    required this.onRemove,
    required this.removeLabel,
    required this.customStyle,
  });

  final RequiredPreset<String> label;
  final StratumBadgeVariant variant;
  final StratumBadgeColor color;
  final WidgetSize? size;
  final Preset<double> customHeight;
  final Preset<double> customWidth;
  final bool disabled;
  final SlotPreset icon;
  final int? maxLines;
  final Preset<VoidCallback> onRemove;
  final Preset<String> removeLabel;
  final Preset<StratumChipStyle> customStyle;
}

/// The `customHeight` presets of the badge: `None`, then 14, 18, 22, 32 px.
///
/// One sits under the smallest step, the rest between steps and above the
/// largest.
final badgeCustomHeightPresets = customSizePresets(const [
  14.0,
  18.0,
  22.0,
  32.0,
]);

/// The `customWidth` presets of the badge: `None`, then 40, 72, 120 px.
///
/// One is narrower than the default content, the rest wider.
final badgeCustomWidthPresets = customSizePresets(const [40.0, 72.0, 120.0]);
