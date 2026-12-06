import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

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
