import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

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
  final bool disabled;
  final SlotPreset icon;
  final int? maxLines;
  final Preset<VoidCallback> onRemove;
  final Preset<String> removeLabel;
  final Preset<StratumChipStyle> customStyle;
}
