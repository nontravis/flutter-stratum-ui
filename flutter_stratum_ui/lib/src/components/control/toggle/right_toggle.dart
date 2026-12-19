/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/left_toggle.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person turn one named setting on or off, label first and switch at
/// the row end, with room for a short description and an error message.
///
/// Draws the Figma RightToggle: the [label] with an optional [helperText] and
/// [errorText] under it, then a [StratumToggle], at the three sizes of the
/// toggle. Without [showSplit] the whole row is one target: a tap anywhere on
/// it, Enter, or Space calls [onChanged] through one [StratumInkWell], which
/// brings one Tab stop and the focus ring around the row. A horizontal drag
/// that starts on the track moves the knob as on the bare toggle. The row fills
/// the width its parent gives, wraps its text at any text scale, and keeps the
/// track on the first label line. A non-null [errorText] draws the track in its
/// negative look and the line with a warning glyph. While [loading] it draws
/// the spinner arc in place of the knob and refuses activation. With
/// [showSplit] the row is two targets on either side of its divider instead:
/// the track side calls [onChanged], and the content side (label and helper)
/// calls [onContentPressed], each with its own Tab stop, hover and press look,
/// and screen reader node.
///
/// ## Use when
///
/// - A settings panel or preference list leads with labels and lines up its
///   switches at the row end
///
/// ## Don't use when
///
/// - The setting sits in a standard form read switch first; use
///   [StratumLeftToggle] instead
/// - A heading or table column already names the setting; use
///   [StratumToggle] instead
///
/// ## Accessibility
///
/// - Reads [label] as the name of its one node, as a switch that is on or off,
///   and enabled or not; [helperText] then [errorText] read after it
/// - Reads [loadingLabel] as its value while [loading], else [mixedLabel] while
///   [value] is null; each takes the built-in "Saving" or "Partly on" in
///   English or Thai when null
/// - Reads as not enabled and takes no input and no Tab stop while
///   [onChanged] is null or [disabled] is true; a loading row keeps its Tab
///   stop and ignores Enter and Space
/// - Offers a tap on the row, Enter, or Space as the alternative to the knob
///   drag
/// - With [showSplit], reads the track side as above and the content side as a
///   button named by [label]; each side also reads [helperText] then
///   [errorText]; [disabled] blocks both sides, and a null [onChanged] or
///   [loading] blocks the track side only
/// - Wraps its text at any text scale and keeps the drawn track size
/// - Honors reduced motion by showing the end look of a change at once
class StratumRightToggle extends StratumStatelessWidget {
  const new({
    super.key,
    required this.value,
    required this.label,
    this.helperText,
    this.errorText,
    this.showSplit = false,
    this.mixedLabel,
    this.loadingLabel,
    super.feedbackState,
    this.style,
    super.size,
    super.state,
    super.disabled,
    super.loading,
    super.themeMode,
    required this.onChanged,
    this.onContentPressed,
    this.customStyle,
  }) : assert(label != '', 'StratumRightToggle.label must not be empty.'),
       assert(
         helperText != '',
         'StratumRightToggle.helperText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         errorText != '',
         'StratumRightToggle.errorText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         mixedLabel != '',
         'StratumRightToggle.mixedLabel must not be empty; pass null for the '
         'built-in partly on label.',
       ),
       assert(
         loadingLabel != '',
         'StratumRightToggle.loadingLabel must not be empty; pass null for the '
         'built-in saving label.',
       ),
       assert(
         !showSplit || onContentPressed != null,
         'StratumRightToggle.onContentPressed must not be null while '
         'showSplit is true: the content side is a button that calls it.',
       );

  /// Whether the toggle is on: true moves the knob to the end, false to the
  /// start, and null draws the mixed dash. Only the caller sets null.
  final bool? value;

  /// The setting in words, shown before the track and read as its name.
  final String label;

  /// The description under the label; null shows no line.
  final String? helperText;

  /// What to fix, under the description; null shows no line. A non-null one
  /// draws the negative look.
  final String? errorText;

  /// Whether a vertical line splits the row into two targets: the track side
  /// changes the value and the content side calls [onContentPressed], each with
  /// its own Tab stop, hover and press look, and screen reader node.
  final bool showSplit;

  /// What a screen reader reads as the value while [value] is null; null
  /// stands for the built-in partly on label. Must not be empty.
  final String? mixedLabel;

  /// What a screen reader reads as the value while [loading] is true; null
  /// stands for the built-in saving label. Must not be empty.
  final String? loadingLabel;

  /// The Figma look of the track; null draws the outline look.
  final StratumFieldStyle? style;

  /// Called with the new value on a tap on the row, Enter, or Space: true from
  /// false or null, false from true; and on the release of a knob drag, once,
  /// with the side the knob rests past half the track when it differs from
  /// [value]; never while [loading]. Null leaves the row read-only: it draws
  /// the disabled look, takes no input, and reads as not enabled.
  final ValueChanged<bool?>? onChanged;

  /// Called on a tap, Enter, or Space on the content side (the label and
  /// helper) while [showSplit] is true, such as to open a detail screen. Must
  /// not be null while [showSplit] is true; unused otherwise.
  final VoidCallback? onContentPressed;

  /// The toggle's own colors, over the theme's; null draws the themed look.
  final StratumToggleCustomStyle? customStyle;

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
      busy: loading,
      wideMediumGap: true,
      style: style,
      size: size,
      themeMode: themeMode,
      onTap: onChanged == null ? null : () => onChanged(value != true),
      controlBuilder: (context, rowStyle, rowSize) => StratumToggle(
        value: value,
        semanticLabel: label,
        mixedLabel: mixedLabel,
        loadingLabel: loadingLabel,
        feedbackState: errorText == null
            ? feedbackState
            : FeedbackState.negative,
        style: rowStyle,
        size: rowSize,
        state: state,
        loading: loading,
        themeMode: themeMode,
        onChanged: onChanged,
        customStyle: customStyle,
      ),
    );
  }
}
