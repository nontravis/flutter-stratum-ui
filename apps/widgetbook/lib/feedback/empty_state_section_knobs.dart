import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/empty_state_section/stratum_empty_state_section_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_actions.dart';
import 'package:flutter_stratum_ui/src/components/common/model/state_section/stratum_state_kind.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumEmptyStateSection` constructor param, the `argsType`
/// of its stories.
class EmptyStateSectionKnobs {
  const EmptyStateSectionKnobs({
    required this.title,
    required this.description,
    required this.icon,
    this.center = true,
    this.accent = StratumEmptyStateSectionAccent.strong,
    this.stateKind = StratumStateKind.brand,
    required this.stateIconColor,
    this.brandMark = SlotPreset.none,
    required this.actions,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.themeMode,
    required this.customStyle,
  });

  final RequiredPreset<String> title;
  final RequiredPreset<String> description;
  final Preset<Widget> icon;
  final bool center;
  final StratumEmptyStateSectionAccent accent;
  final StratumStateKind stateKind;
  final Preset<Color> stateIconColor;
  final SlotPreset brandMark;
  final Preset<StratumStateActions> actions;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final ThemeMode? themeMode;
  final Preset<StratumEmptyStateSectionCustomStyle> customStyle;
}
