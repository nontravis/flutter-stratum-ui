import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_text_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumTextDropdown` constructor param, the `argsType` of
/// its stories.
///
/// `focusNode` and `onChanged` have no field: the story passes no focus node,
/// and its callback keeps the pick and reports `onChanged called`. `value` is
/// the option the trigger shows; the Playground keeps the option the user
/// picks until a knob changes `value`.
class TextDropdownKnobs {
  const TextDropdownKnobs({
    required this.options,
    required this.value,
    this.semanticLabel = 'Sort by',
    required this.placeholder,
    required this.icon,
    required this.badgeCount,
    required this.shortcut,
    required this.emptyLabel,
    this.style = StratumTextDropdownStyle.ghost,
    this.size,
    this.disabled = false,
  });

  final RequiredPreset<List<StratumDropdownOption<String>>> options;
  final Preset<String> value;
  final String semanticLabel;
  final Preset<String> placeholder;
  final Preset<IconData> icon;
  final Preset<int> badgeCount;
  final Preset<List<StratumKey>> shortcut;
  final Preset<String> emptyLabel;
  final StratumTextDropdownStyle style;
  final WidgetSize? size;
  final bool disabled;
}
