import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumTag` constructor param, the `argsType` of its
/// stories.
class TagKnobs {
  const TagKnobs({
    required this.label,
    this.variant = StratumTagVariant.shaded,
    this.size,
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
  final bool disabled;
  final SlotPreset icon;

  /// A `StratumSlot` placeholder stands in for the caller's avatar.
  final SlotPreset avatar;
  final int? maxLines;
  final Preset<VoidCallback> onRemove;
  final Preset<String> removeLabel;
  final Preset<StratumChipStyle> customStyle;
}
