import 'package:flutter_stratum_ui/src/components/common/model/card_layout/card_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `CardLayout` constructor param, the `argsType` of its
/// stories; each slot param is a [SlotPreset].
class CardLayoutKnobs {
  const CardLayoutKnobs({
    this.top = SlotPreset.slot,
    this.tab = SlotPreset.none,
    this.body = SlotPreset.slot,
    this.style = CardLayoutStyle.round,
    required this.customStyle,
  });

  final SlotPreset top;
  final SlotPreset tab;
  final SlotPreset body;
  final CardLayoutStyle style;
  final Preset<WidgetStyle> customStyle;
}
