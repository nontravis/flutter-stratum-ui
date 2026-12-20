import 'package:flutter/services.dart' show TextInputType;
import 'package:flutter/widgets.dart' show EditableTextContextMenuBuilder;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumTagInput` constructor param, the `argsType` of its
/// stories.
///
/// `focusNode` and `onChanged` have no field: the story passes no focus node,
/// and its callback keeps the committed list and reports `onChanged called`.
/// `value` is the list the field shows; the Playground keeps the list the user
/// commits until a knob changes `value`. `leftItem` and `rightItem` each pick a
/// kind of item; an acting item reports `onPressed called`. `addedLabel`,
/// `duplicateLabel`, and `selectedTagLabel` are content: each picks the
/// function that writes one announcement.
class TagInputKnobs {
  const TagInputKnobs({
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
    required this.keyboardType,
    this.autofocus = false,
    this.readOnly = false,
    required this.selectionActionsBuilder,
    required this.contextMenuBuilder,
    required this.loadingLabel,
    required this.removeLabel,
    required this.addedLabel,
    required this.duplicateLabel,
    required this.selectedTagLabel,
    required this.maxLines,
    this.style = StratumFieldStyle.outline,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
    this.loading = false,
  });

  final Preset<List<String>> value;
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
  final Preset<TextInputType> keyboardType;
  final bool autofocus;
  final bool readOnly;
  final Preset<SelectTooltipActionsBuilder> selectionActionsBuilder;
  final Preset<EditableTextContextMenuBuilder> contextMenuBuilder;
  final Preset<String> loadingLabel;
  final Preset<String> removeLabel;
  final Preset<String Function(String value)> addedLabel;
  final Preset<String Function(String value)> duplicateLabel;
  final Preset<String Function(String value)> selectedTagLabel;
  final RequiredPreset<int> maxLines;
  final StratumFieldStyle style;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
  final bool loading;
}

/// The `customWidth` presets of the tag input: `None`, then 240 and 400 px of
/// field width.
final tagInputCustomWidthPresets = customSizePresets(const [240.0, 400.0]);

/// The `customHeight` presets of the tag input: `None`, then 24, 40, 56, and
/// 72 px of one-row box height.
final tagInputCustomHeightPresets = customSizePresets(const [
  24.0,
  40.0,
  56.0,
  72.0,
]);

/// The `maxLines` presets of the tag input: 3, 1, 2, and 5 rows, so the knob
/// never offers a count below 1.
final tagInputMaxLinesPresets = <RequiredPreset<int>>[
  RequiredPreset('3', (context) => 3),
  RequiredPreset('1', (context) => 1),
  RequiredPreset('2', (context) => 2),
  RequiredPreset('5', (context) => 5),
];
