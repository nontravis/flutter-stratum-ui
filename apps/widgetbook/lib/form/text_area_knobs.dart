import 'package:flutter/widgets.dart' show EditableTextContextMenuBuilder;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';

import '../kit/custom_size_presets.dart';
import '../kit/preset.dart';

/// One field per `StratumTextArea` constructor param, the `argsType` of its
/// stories.
///
/// `controller` and `focusNode` have no field: the story's text area keeps its
/// own. `onChanged` has no field: the story passes a callback that reports
/// `onChanged called`.
class TextAreaKnobs {
  const TextAreaKnobs({
    required this.placeholder,
    required this.label,
    required this.helperText,
    required this.errorText,
    required this.warningText,
    required this.successText,
    this.semanticLabel,
    this.minLines,
    this.maxLines,
    this.readOnly = false,
    this.isResizable = true,
    required this.selectionActionsBuilder,
    required this.contextMenuBuilder,
    this.style = StratumFieldStyle.outline,
    required this.customWidth,
    required this.customHeight,
    this.disabled = false,
  });

  final Preset<String> placeholder;
  final Preset<String> label;
  final Preset<String> helperText;
  final Preset<String> errorText;
  final Preset<String> warningText;
  final Preset<String> successText;
  final String? semanticLabel;
  final int? minLines;
  final int? maxLines;
  final bool readOnly;
  final bool isResizable;
  final Preset<SelectTooltipActionsBuilder> selectionActionsBuilder;
  final Preset<EditableTextContextMenuBuilder> contextMenuBuilder;
  final StratumFieldStyle style;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final bool disabled;
}

/// The `customWidth` presets of the text area: `None`, then 200 and 360 px of
/// field width.
final textAreaCustomWidthPresets = customSizePresets(const [200.0, 360.0]);

/// The `customHeight` presets of the text area: `None`, then 140 and 200 px of
/// starting box height.
final textAreaCustomHeightPresets = customSizePresets(const [140.0, 200.0]);
