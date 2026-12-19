/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/left_radio.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_pick.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person pick one option of a single-choice question, label first and
/// circle at the row end, with room for a short description and an error
/// message.
///
/// Draws the Figma RightRadio: the [label] with an optional [helperText] and
/// [errorText] under it, then a [StratumRadio], at the three sizes of the
/// radio. It holds no selection of its own: like the radio, it reads the group
/// value and reports a pick through the [StratumRadioGroup] or Flutter
/// [RadioGroup] of the same value type above it. Without [showSplit] the whole
/// row is one target: a tap anywhere on it, Enter, or Space reports [value] to
/// the group through one [StratumInkWell], which brings one focus stop and the
/// focus ring around the row. The row fills the width its parent gives, wraps
/// its text at any text scale, and keeps the circle on the first label line. A
/// non-null [errorText] draws the circle in its negative look and the line with
/// a warning glyph. With [showSplit] the row is two targets on either side of
/// its divider instead: the circle side reports the pick, and the content side
/// (label and helper) calls [onContentPressed], each with its own Tab stop,
/// hover and press look, and screen reader node.
///
/// ## Use when
///
/// - A settings panel or preference list leads with labels and lines up its
///   circles at the row end; stack the rows inside one [StratumRadioGroup] for
///   one question
///
/// ## Don't use when
///
/// - The option sits in a standard form read circle first; use
///   [StratumLeftRadio] instead
/// - The row names the option elsewhere, as in a table cell; use
///   [StratumRadio] instead
///
/// ## Accessibility
///
/// - Reads [label] as the name of its one node, with selected or not in a
///   mutually exclusive group, and enabled or not; [helperText] then
///   [errorText] read after it
/// - Tab enters the group on the selected row, else the first enabled one;
///   the arrow keys move the selection to the next or previous enabled row,
///   wrapping at the ends; Space selects the focused row
/// - Reads as not enabled and takes no input and no Tab stop while [disabled]
///   is true
/// - With [showSplit], reads the circle side as above and the content side as a
///   button named by [label]; each side also reads [helperText] then
///   [errorText]; [disabled] blocks both sides. Tab also stops on the content
///   side, and the arrow keys act on the circle sides only
/// - Wraps its text at any text scale and keeps the drawn circle size
/// - Honors reduced motion by showing the end look of a change at once
class StratumRightRadio<T> extends StratumStatelessWidget {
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
    this.onContentPressed,
    this.customStyle,
  }) : assert(label != '', 'StratumRightRadio.label must not be empty.'),
       assert(
         helperText != '',
         'StratumRightRadio.helperText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         errorText != '',
         'StratumRightRadio.errorText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         !showSplit || onContentPressed != null,
         'StratumRightRadio.onContentPressed must not be null while '
         'showSplit is true: the content side is a button that calls it.',
       );

  /// The value this row stands for: it is selected while the group value
  /// equals it, and a pick reports it.
  final T value;

  /// The option in words, shown beside the circle and read as its name.
  final String label;

  /// The description under the label; null shows no line.
  final String? helperText;

  /// What to fix, under the description; null shows no line. A non-null one
  /// draws the negative look.
  final String? errorText;

  /// Whether a vertical line splits the row into two targets: the circle side
  /// changes the value and the content side calls [onContentPressed], each with
  /// its own Tab stop, hover and press look, and screen reader node.
  final bool showSplit;

  /// The Figma look of the circle; null draws the outline look.
  final StratumFieldStyle? style;

  /// Called on a tap, Enter, or Space on the content side (the label and
  /// helper) while [showSplit] is true, such as to open a detail screen. Must
  /// not be null while [showSplit] is true; unused otherwise.
  final VoidCallback? onContentPressed;

  /// The circle's own colors, over the theme's; null draws the themed look.
  final StratumRadioCustomStyle? customStyle;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    final pick = RadioPick.of<T>(
      context,
      value: value,
      owner: 'StratumRightRadio',
      noun: 'row',
    );
    return SelectionRow(
      label: label,
      helperText: helperText,
      helperGap: SelectionHelperGap.largeAndUp,
      errorText: errorText,
      showSplit: showSplit,
      onContentPressed: onContentPressed,
      controlAtEnd: true,
      style: style,
      size: size,
      themeMode: themeMode,
      onTap: pick.onTap,
      controlBuilder: (context, rowStyle, rowSize) => StratumRadio<T>(
        value: value,
        semanticLabel: label,
        feedbackState: errorText == null
            ? feedbackState
            : FeedbackState.negative,
        style: rowStyle,
        size: rowSize,
        state: state,
        themeMode: themeMode,
        customStyle: customStyle,
      ),
    );
  }
}
