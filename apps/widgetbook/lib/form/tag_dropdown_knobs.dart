import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/callback_report.dart';
import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumTagDropdown` constructor param, the `argsType` of its
/// stories.
///
/// `focusNode` and `onChanged` have no field: the story passes no focus node,
/// and its callback keeps the picked set and reports `onChanged called`.
/// `value` is the set the field shows; the Playground keeps the set the user
/// picks until a knob changes `value`. `leftItem` and `rightItem` each pick a
/// kind of item; an acting item reports `onPressed called`.
class TagDropdownKnobs {
  const TagDropdownKnobs({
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
    required this.leftItem,
    required this.rightItem,
    required this.shortcut,
    this.autofocus = false,
    required this.emptyLabel,
    this.menuStyle,
    required this.loadingLabel,
    required this.pickedCountLabel,
    required this.removeLabel,
    required this.maxLines,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    this.loading = false,
  });

  final RequiredPreset<List<StratumDropdownOption<String>>> options;
  final Preset<Set<String>> value;
  final Preset<String> placeholder;
  final Preset<String> label;
  final Preset<String> semanticLabel;
  final Preset<String> helperText;
  final Preset<String> errorText;
  final Preset<String> warningText;
  final Preset<String> successText;
  final bool isRequired;
  final Preset<StratumTextInputLeftItem> leftItem;
  final Preset<StratumTextInputRightItem> rightItem;
  final Preset<StratumKeyboardShortcut> shortcut;
  final bool autofocus;
  final Preset<String> emptyLabel;
  final StratumMenuStyle? menuStyle;
  final Preset<String> loadingLabel;
  final Preset<String> pickedCountLabel;
  final Preset<String> removeLabel;
  final RequiredPreset<int> maxLines;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final bool loading;
}

/// `None`, then one shortcut; the Playground declares it in a scope above the
/// field.
final tagDropdownShortcutPresets = <Preset<StratumKeyboardShortcut>>[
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

/// The `customWidth` presets of the tag dropdown: `None`, then 240 and 400 px
/// of field width.
final tagDropdownCustomWidthPresets = customSizePresets(const [240.0, 400.0]);

/// The `customHeight` presets of the tag dropdown: `None`, then 24, 40, 56,
/// and 72 px of box height.
final tagDropdownCustomHeightPresets = customSizePresets(const [
  24.0,
  40.0,
  56.0,
  72.0,
]);

/// The `maxLines` presets of the tag dropdown: 3, 1, 2, and 5 lines, so the
/// knob never offers a count below 1.
final tagDropdownMaxLinesPresets = <RequiredPreset<int>>[
  RequiredPreset('3', (context) => 3),
  RequiredPreset('1', (context) => 1),
  RequiredPreset('2', (context) => 2),
  RequiredPreset('5', (context) => 5),
];
