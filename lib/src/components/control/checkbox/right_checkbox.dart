/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person tick one option, label first and box at the row end, with
/// room for a short description and an error message.
///
/// Draws the Figma RightCheckbox: the [label] with an optional [helperText] and
/// [errorText] under it, then a [StratumCheckbox], at the three sizes of the
/// checkbox. Without [showSplit] the whole row is one target: a tap anywhere on
/// it, Enter, or Space calls [onChanged] through one [StratumInkWell], which
/// brings one Tab stop and the focus ring around the row. The row fills the
/// width its parent gives, wraps its text at any text scale, and keeps the box
/// on the first label line. A non-null [errorText] draws the box in its
/// negative look and the line with a warning glyph. With [showSplit] the row is
/// two targets on either side of its divider instead: the box side calls
/// [onChanged], and the content side (label and helper) calls
/// [onContentPressed], each with its own Tab stop, hover and press look, and
/// screen reader node.
///
/// ## Use when
///
/// - A settings panel or preference list leads with labels and lines up its
///   controls at the row end
///
/// ## Don't use when
///
/// - The option sits in a standard form read box first; use
///   [StratumLeftCheckbox] instead
/// - The row names the option elsewhere, as in a table cell; use
///   [StratumCheckbox] instead
///
/// ## Accessibility
///
/// - Reads [label] as the name of its one node, with checked, unchecked, or
///   mixed, and enabled or not; [helperText] then [errorText] read after it
/// - Reads as not enabled and takes no input and no Tab stop while
///   [onChanged] is null or [disabled] is true
/// - With [showSplit], reads the box side as above and the content side as a
///   button named by [label]; each side also reads [helperText] then
///   [errorText]; [disabled] blocks both sides, and a null [onChanged] blocks
///   the box side only
/// - Wraps its text at any text scale and keeps the drawn box size
/// - Honors reduced motion by showing the end look of a change at once
class StratumRightCheckbox extends StratumStatelessWidget {
  const new({
    super.key,
    required this.value,
    required this.label,
    this.helperText,
    this.errorText,
    this.showSplit = false,
    super.feedbackState,
    this.style,
    super.size,
    super.state,
    super.disabled,
    super.themeMode,
    required this.onChanged,
    this.onContentPressed,
    this.customStyle,
  }) : assert(label != '', 'StratumRightCheckbox.label must not be empty.'),
       assert(
         helperText != '',
         'StratumRightCheckbox.helperText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         errorText != '',
         'StratumRightCheckbox.errorText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         !showSplit || onContentPressed != null,
         'StratumRightCheckbox.onContentPressed must not be null while '
         'showSplit is true: the content side is a button that calls it.',
       );

  /// Whether the box is checked: true draws the checkmark, false an empty
  /// box, and null the mixed dash. Only the caller sets null.
  final bool? value;

  /// The option in words, shown beside the box and read as its name.
  final String label;

  /// The description under the label; null shows no line.
  final String? helperText;

  /// What to fix, under the description; null shows no line. A non-null one
  /// draws the negative look.
  final String? errorText;

  /// Whether a vertical line splits the row into two targets: the box side
  /// changes the value and the content side calls [onContentPressed], each with
  /// its own Tab stop, hover and press look, and screen reader node.
  final bool showSplit;

  /// The Figma look of the box; null draws the outline look.
  final StratumFieldStyle? style;

  /// Called with the new value on a tap, Enter, or Space: true from false or
  /// null, false from true. Null leaves the row read-only: it draws the
  /// disabled look, takes no input, and reads as not enabled.
  final ValueChanged<bool?>? onChanged;

  /// Called on a tap, Enter, or Space on the content side (the label and
  /// helper) while [showSplit] is true, such as to open a detail screen. Must
  /// not be null while [showSplit] is true; unused otherwise.
  final VoidCallback? onContentPressed;

  /// The box's own colors, over the theme's; null draws the themed look.
  final StratumCheckboxCustomStyle? customStyle;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return SelectionRow(
      label: label,
      helperText: helperText,
      errorText: errorText,
      showSplit: showSplit,
      onContentPressed: onContentPressed,
      controlAtEnd: true,
      style: style,
      size: size,
      themeMode: themeMode,
      onTap: onChanged == null ? null : () => onChanged(value != true),
      controlBuilder: (context, rowStyle, rowSize) => StratumCheckbox(
        value: value,
        semanticLabel: label,
        feedbackState: errorText == null
            ? feedbackState
            : FeedbackState.negative,
        style: rowStyle,
        size: rowSize,
        state: state,
        themeMode: themeMode,
        onChanged: onChanged,
        customStyle: customStyle,
      ),
    );
  }
}
