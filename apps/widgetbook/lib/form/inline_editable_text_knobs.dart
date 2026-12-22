import 'package:flutter/widgets.dart' show EditableTextContextMenuBuilder;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumInlineEditableText` constructor param, the `argsType`
/// of its stories.
///
/// `onSubmitted` has no field: the story passes a callback that keeps the
/// text the user commits and reports `onSubmitted called`. `text` is the text
/// the field starts with; the Playground keeps the text the user commits
/// until a knob changes `text`.
class InlineEditableTextKnobs {
  const InlineEditableTextKnobs({
    required this.text,
    required this.placeholder,
    required this.semanticLabel,
    required this.errorText,
    required this.warningText,
    required this.successText,
    required this.selectionActionsBuilder,
    required this.contextMenuBuilder,
    this.style = StratumFieldStyle.outline,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
  });

  final RequiredPreset<String> text;
  final Preset<String> placeholder;
  final RequiredPreset<String> semanticLabel;
  final Preset<String> errorText;
  final Preset<String> warningText;
  final Preset<String> successText;
  final Preset<SelectTooltipActionsBuilder> selectionActionsBuilder;
  final Preset<EditableTextContextMenuBuilder> contextMenuBuilder;
  final StratumFieldStyle style;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
}

/// The `customWidth` presets of the inline editable text: `None`, then 160
/// and 280 px of box width.
final inlineEditableTextCustomWidthPresets = customSizePresets(const [
  160.0,
  280.0,
]);

/// The `customHeight` presets of the inline editable text: `None`, then 40 and
/// 56 px of least box height.
final inlineEditableTextCustomHeightPresets = customSizePresets(const [
  40.0,
  56.0,
]);
