import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_icon_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumIconDropdown` constructor param, the `argsType` of
/// its stories.
///
/// `focusNode` and `onChanged` have no field: the story passes no focus node,
/// and its callback keeps the pick and reports `onChanged called`. `value` is
/// the option the list marks; the Playground keeps the option the user
/// picks until a knob changes `value`.
class IconDropdownKnobs {
  const IconDropdownKnobs({
    required this.options,
    required this.value,
    required this.icon,
    this.semanticLabel = 'Sort by',
    required this.badgeCount,
    required this.shortcut,
    required this.emptyLabel,
    this.menuStyle,
    this.style = StratumIconDropdownStyle.outline,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
  });

  final RequiredPreset<List<StratumDropdownOption<String>>> options;
  final Preset<String> value;
  final RequiredPreset<IconData> icon;
  final String semanticLabel;
  final Preset<int> badgeCount;
  final Preset<StratumKeyboardShortcut> shortcut;
  final Preset<String> emptyLabel;
  final StratumMenuStyle? menuStyle;
  final StratumIconDropdownStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
}

/// `None`, then one shortcut; the Playground declares it in a scope above the
/// trigger.
final iconDropdownShortcutPresets = <Preset<StratumKeyboardShortcut>>[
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

/// The `customWidth` presets of the icon dropdown: `None`, then 180 and 240 px
/// of trigger width.
///
/// Each clears the widest content the Playground shows (icon, badge, shortcut,
/// and caret at any size, 165 px); the trigger overflows a width below its
/// content.
final iconDropdownCustomWidthPresets = customSizePresets(const [180.0, 240.0]);

/// The `customHeight` presets of the icon dropdown: `None`, then 32, 48, and
/// 56 px of trigger height.
final iconDropdownCustomHeightPresets = customSizePresets(const [
  32.0,
  48.0,
  56.0,
]);
