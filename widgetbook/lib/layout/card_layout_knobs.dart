import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `CardLayout` constructor param, the `argsType` of its
/// stories; each slot param is a [SlotPreset].
class CardLayoutKnobs {
  const CardLayoutKnobs({
    this.top = SlotPreset.slot,
    this.tab = SlotPreset.none,
    this.body = SlotPreset.slot,
    this.type = CardLayoutType.round,
    required this.customStyle,
  });

  final SlotPreset top;
  final SlotPreset tab;
  final SlotPreset body;
  final CardLayoutType type;
  final Preset<WidgetStyle> customStyle;
}
