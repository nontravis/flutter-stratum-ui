import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumDropdown` constructor param, the `argsType` of its
/// stories.
///
/// `focusNode`, `onChanged`, and `onCleared` have no field: the story passes
/// no focus node, and its callbacks keep the pick and report `onChanged
/// called` and `onCleared called`. `value` is the option the field shows; the
/// Playground keeps the option the user picks until a knob changes `value`.
/// `isClearable` decides whether the clear button shows.
class DropdownKnobs {
  const DropdownKnobs({
    required this.options,
    required this.value,
    required this.placeholder,
    required this.label,
    required this.semanticLabel,
    required this.helperText,
    required this.errorText,
    required this.warningText,
    required this.successText,
    this.isRequired = false,
    required this.lead,
    this.leadStyle = StratumIconStyle.ghost,
    required this.shortcut,
    this.autofocus = false,
    required this.emptyLabel,
    this.menuStyle,
    required this.loadingLabel,
    required this.clearButtonLabel,
    this.isClearable = false,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    this.loading = false,
  });

  final RequiredPreset<List<StratumDropdownOption<String>>> options;
  final Preset<String> value;
  final Preset<String> placeholder;
  final Preset<String> label;
  final Preset<String> semanticLabel;
  final Preset<String> helperText;
  final Preset<String> errorText;
  final Preset<String> warningText;
  final Preset<String> successText;
  final bool isRequired;
  final Preset<StratumIconContent> lead;
  final StratumIconStyle leadStyle;
  final Preset<StratumKeyboardShortcut> shortcut;
  final bool autofocus;
  final Preset<String> emptyLabel;
  final StratumMenuStyle? menuStyle;
  final Preset<String> loadingLabel;
  final Preset<String> clearButtonLabel;
  final bool isClearable;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final bool loading;
}

/// `None`, which draws no lead, then one content of each kind: a glyph, an
/// emoji, a square avatar, and a circle avatar.
final dropdownLeadPresets = <Preset<StratumIconContent>>[
  const Preset.none(),
  Preset(
    'Glyph',
    (context) => const StratumIconContent.icon(
      PhosphorIconsRegular.mapPin,
      filled: PhosphorIconsFill.mapPin,
    ),
  ),
  Preset('Emoji', (context) => const StratumIconContent.emoji('🌍')),
  Preset(
    'Square avatar',
    (context) => const StratumIconContent.squareAvatar(
      initials: 'TH',
      color: StratumBadgeColor.blue,
    ),
  ),
  Preset(
    'Circle avatar',
    (context) => const StratumIconContent.circleAvatar(
      initials: 'JC',
      color: StratumBadgeColor.blue,
    ),
  ),
];

/// `None`, then one shortcut; the Playground declares it in a scope above the
/// field.
final dropdownShortcutPresets = <Preset<StratumKeyboardShortcut>>[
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

/// The `customWidth` presets of the dropdown: `None`, then 200 and 360 px of
/// field width.
final dropdownCustomWidthPresets = customSizePresets(const [200.0, 360.0]);

/// The `customHeight` presets of the dropdown: `None`, then 24, 32, 40, and 56
/// px of box height.
final dropdownCustomHeightPresets = customSizePresets(const [
  24.0,
  32.0,
  40.0,
  56.0,
]);
