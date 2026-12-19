import 'package:flutter_stratum_ui/src/components/common/model/select_background/stratum_select_background_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumSelectBackground` constructor param, the `argsType`
/// of its stories; the content is a [SlotPreset], and `color` offers the two
/// colors the surface takes.
class SelectBackgroundKnobs {
  const SelectBackgroundKnobs({
    this.isSelected = true,
    this.child = SlotPreset.slot,
    this.style = StratumSelectBackgroundStyle.solid,
    required this.color,
    this.themeMode,
    required this.customStyle,
  });

  final bool isSelected;
  final SlotPreset child;
  final StratumSelectBackgroundStyle style;
  final RequiredPreset<ColorEnum> color;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;
}
