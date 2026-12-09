import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/setting_layout_item/setting_layout_item_style.dart';

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `SettingLayoutItem` constructor param, the `argsType` of its
/// stories; the control slot is a [SlotPreset].
class SettingLayoutItemKnobs {
  const SettingLayoutItemKnobs({
    required this.title,
    required this.description,
    this.body = SlotPreset.slot,
    this.layout = SettingLayoutItemLayout.responsive,
    this.fillsWidth = false,
    this.isRequired = false,
    required this.requiredLabel,
    required this.customStyle,
  });

  final RequiredPreset<String> title;
  final Preset<String> description;
  final SlotPreset body;
  final SettingLayoutItemLayout layout;
  final bool fillsWidth;
  final bool isRequired;
  final Preset<String> requiredLabel;
  final Preset<SettingLayoutItemStyle> customStyle;
}
