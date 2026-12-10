/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/left_radio.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio_tile.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_pick.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person pick one of a few options, each shown as a card with its own
/// icon, title, and description, for comparing what the options include.
///
/// Draws the Figma RadioCard: a bordered box holding the optional [icon], the
/// [label] with an optional [helperText] and [errorText] under it, and a
/// [StratumRadio] at the end. It holds no selection of its own: like the radio,
/// it reads the group value and reports a pick through the [StratumRadioGroup]
/// or Flutter [RadioGroup] of the same value type above it. Without [showSplit]
/// the whole card is one target: a tap anywhere on it, Enter, or Space reports
/// [value] to the group through one [StratumInkWell], which brings one focus
/// stop and the focus ring around the card. A selected card draws a thicker
/// border. The card fills the width its parent gives and wraps its text at any
/// text scale. A non-null [errorText] draws the radio, and a selected card's
/// border, in the negative look, and the line with a warning glyph. With
/// [showSplit] the card is two targets on either side of its divider instead:
/// the radio side reports the pick, and the content side (icon, label, and
/// helper) calls [onContentPressed], each with its own focus stop, hover and
/// press look, and screen reader node.
///
/// ## Use when
///
/// - Two to six exclusive options, such as plans or products, need equal
///   weight and a short description each
///
/// ## Don't use when
///
/// - A label alone is enough, or there are more than six to eight options; use
///   [StratumLeftRadio] instead
/// - Space is tight and a compact grid fits better; use [StratumRadioTile]
///   instead
///
/// ## Accessibility
///
/// - Reads [label] as the name of its one node, with selected or not in a
///   mutually exclusive group, and enabled or not; [helperText] then
///   [errorText] read after it
/// - Tab enters the group on the selected card, else the first enabled one;
///   the arrow keys move the selection to the next or previous enabled card,
///   wrapping at the ends; Space selects the focused card
/// - Reads as not enabled and takes no input and no Tab stop while [disabled]
///   is true
/// - With [showSplit], reads the radio side as above and the content side as a
///   button named by [label]; [disabled] blocks both sides. Tab also stops on
///   the content side of every card, even where it skips an unselected radio
///   side, and an arrow key on a content side picks nothing
/// - Wraps its text at any text scale and keeps the drawn radio size
/// - Honors reduced motion by showing the end look of a change at once
/// - A negative [feedbackState] alone changes only color; give the reason in
///   words nearby, such as the group's error text
///   ([StratumRadioGroup.groupErrorText]).
class StratumRadioCard<T> extends StratumStatelessWidget {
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
    this.onContentPressed,
    this.customStyle,
  }) : assert(label != '', 'StratumRadioCard.label must not be empty.'),
       assert(
         helperText != '',
         'StratumRadioCard.helperText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         errorText != '',
         'StratumRadioCard.errorText must not be empty; pass null for no '
         'line.',
       ),
       assert(
         !showSplit || onContentPressed != null,
         'StratumRadioCard.onContentPressed must not be null while showSplit '
         'is true: the content side is a button that calls it.',
       );

  /// The value this card stands for: it is selected while the group value
  /// equals it, and a pick reports it.
  final T value;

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

  /// Whether a vertical line splits the card into two targets: the radio side
  /// picks the card and the content side calls [onContentPressed].
  final bool showSplit;

  /// The Figma look of the card; null takes the nearest group's, else the
  /// outline look.
  final StratumFieldStyle? style;

  /// Called on a tap, Enter, or Space on the content side (the icon, label,
  /// and helper) while [showSplit] is true, such as to open a detail screen.
  /// Must not be null while [showSplit] is true; unused otherwise.
  final VoidCallback? onContentPressed;

  /// The radio's own colors, over the theme's; null draws the themed look.
  final StratumRadioCustomStyle? customStyle;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    final pick = RadioPick.of<T>(
      context,
      value: value,
      owner: 'StratumRadioCard',
      noun: 'card',
    );
    final negative = errorText != null || (feedbackState?.isNegative ?? false);
    return SelectionRow(
      label: label,
      helperText: helperText,
      helperGap: SelectionHelperGap.always,
      errorText: errorText,
      showSplit: showSplit,
      onContentPressed: onContentPressed,
      controlAtEnd: true,
      surface: SelectionSurface.card,
      icon: icon,
      selected: pick.selected,
      negative: negative,
      state: state,
      style: style,
      size: size,
      themeMode: themeMode,
      onTap: pick.onTap,
      controlBuilder: (context, rowStyle, rowSize) => StratumRadio<T>(
        value: value,
        semanticLabel: label,
        feedbackState: negative ? FeedbackState.negative : feedbackState,
        style: rowStyle,
        size: WidgetSize.medium,
        state: state,
        themeMode: themeMode,
        customStyle: customStyle,
      ),
    );
  }
}
