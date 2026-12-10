/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_tile.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person tick one of a few options, each shown as a card with its own
/// icon, title, and description, for comparing what the options include.
///
/// Draws the Figma CheckboxCard: a bordered box holding the optional [icon],
/// the [label] with an optional [helperText] and [errorText] under it, and a
/// [StratumCheckbox] at the end. Without [showSplit] the whole card is one
/// target: a tap anywhere on it, Enter, or Space calls [onChanged] through one
/// [StratumInkWell], which brings one Tab stop and the focus ring around the
/// card. A selected card draws a thicker border. The card fills the width its
/// parent gives and wraps its text at any text scale. A non-null [errorText]
/// draws the checkbox, and a selected card's border, in the negative look, and
/// the line with a warning glyph. With [showSplit] the card is two targets on
/// either side of its divider instead: the checkbox side calls [onChanged], and
/// the content side (icon, label, and helper) calls [onContentPressed], each
/// with its own Tab stop, hover and press look, and screen reader node.
///
/// ## Use when
///
/// - Two to six options, such as plans or add-ons, need equal weight and a
///   short description each
///
/// ## Don't use when
///
/// - A label alone is enough, or there are more than six to eight options; use
///   [StratumLeftCheckbox] instead
/// - Space is tight and a compact grid fits better; use [StratumCheckboxTile]
///   instead
///
/// ## Accessibility
///
/// - Reads [label] as the name of its one node, with checked or unchecked, and
///   enabled or not; [helperText] then [errorText] read after it
/// - Reads as not enabled and takes no input and no Tab stop while
///   [onChanged] is null or [disabled] is true
/// - With [showSplit], reads the checkbox side as above and the content side
///   as a button named by [label]; [disabled] blocks both sides, and a null
///   [onChanged] blocks the checkbox side only
/// - Wraps its text at any text scale and keeps the drawn checkbox size
/// - Honors reduced motion by showing the end look of a change at once
/// - A negative [feedbackState] alone changes only color; give the reason in
///   words nearby, such as the group's error text
///   ([StratumCheckboxGroup.groupErrorText]).
class StratumCheckboxCard extends StratumStatelessWidget {
  const new({
    super.key,
    required this.value,
    required this.label,
    this.helperText,
    this.errorText,
    this.icon,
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
  }) : assert(label != '', 'StratumCheckboxCard.label must not be empty.'),
       assert(
         helperText != '',
         'StratumCheckboxCard.helperText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         errorText != '',
         'StratumCheckboxCard.errorText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         !showSplit || onContentPressed != null,
         'StratumCheckboxCard.onContentPressed must not be null while '
         'showSplit is true: the content side is a button that calls it.',
       );

  /// Whether the card is ticked: true draws the checkmark and the thicker
  /// border, false an empty box.
  final bool value;

  /// The option in words, shown beside the icon and read as its name.
  final String label;

  /// The description under the label; null shows no line.
  final String? helperText;

  /// What to fix, under the description; null shows no line. A non-null one
  /// draws the negative look.
  final String? errorText;

  /// The glyph that stands for the option's category, before the text; null
  /// shows none.
  final Widget? icon;

  /// Whether a vertical line splits the card into two targets: the checkbox
  /// side changes the value and the content side calls [onContentPressed].
  final bool showSplit;

  /// The Figma look of the card; null takes the nearest group's, else the
  /// outline look.
  final StratumFieldStyle? style;

  /// Called with the new value on a tap, Enter, or Space. Null leaves the card
  /// read-only: it draws the disabled look, takes no input, and reads as not
  /// enabled.
  final ValueChanged<bool>? onChanged;

  /// Called on a tap, Enter, or Space on the content side (the icon, label,
  /// and helper) while [showSplit] is true, such as to open a detail screen.
  /// Must not be null while [showSplit] is true; unused otherwise.
  final VoidCallback? onContentPressed;

  /// The checkbox's own colors, over the theme's; null draws the themed look.
  final StratumCheckboxCustomStyle? customStyle;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final negative = errorText != null || (feedbackState?.isNegative ?? false);
    return SelectionRow(
      label: label,
      helperText: helperText,
      errorText: errorText,
      showSplit: showSplit,
      onContentPressed: onContentPressed,
      controlAtEnd: true,
      surface: SelectionSurface.card,
      icon: icon,
      selected: value,
      negative: negative,
      state: state,
      style: style,
      size: size,
      themeMode: themeMode,
      onTap: onChanged == null ? null : () => onChanged(!value),
      controlBuilder: (context, rowStyle, rowSize) => StratumCheckbox(
        value: value,
        semanticLabel: label,
        feedbackState: negative ? FeedbackState.negative : feedbackState,
        style: rowStyle,
        size: WidgetSize.medium,
        state: state,
        themeMode: themeMode,
        onChanged: onChanged == null
            ? null
            : (next) => onChanged(next ?? !value),
        customStyle: customStyle,
      ),
    );
  }
}
