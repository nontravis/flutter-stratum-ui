import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_text_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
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
    this.menuStyle,
    this.style = StratumTextDropdownStyle.ghost,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
  });

  final RequiredPreset<List<StratumDropdownOption<String>>> options;
  final Preset<String> value;
  final String semanticLabel;
  final Preset<String> placeholder;
  final Preset<IconData> icon;
  final Preset<int> badgeCount;
  final Preset<StratumKeyboardShortcut> shortcut;
  final Preset<String> emptyLabel;
  final StratumMenuStyle? menuStyle;
  final StratumTextDropdownStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
}

/// `None`, then one shortcut; the Playground declares it in a scope above the
/// trigger.
final textDropdownShortcutPresets = <Preset<StratumKeyboardShortcut>>[
  const Preset.none(),
  Preset(
    'Primary K',
    (context) => StratumKeyboardShortcut(
      id: 'find',
      keys: const [StratumKey.primary(), StratumKey.character('K')],
      onInvoked: reportCallback(context, 'shortcut'),
    ),
  ),
];

/// The `customWidth` presets of the text dropdown: `None`, then 160 and 240 px
/// of trigger width.
final textDropdownCustomWidthPresets = customSizePresets(const [160.0, 240.0]);

/// The `customHeight` presets of the text dropdown: `None`, then 32, 48, and
/// 56 px of trigger height.
final textDropdownCustomHeightPresets = customSizePresets(const [
  32.0,
  48.0,
  56.0,
]);
