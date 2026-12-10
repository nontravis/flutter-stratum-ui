/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/left_radio.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio_card.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/right_radio.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/toggle_group.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_pick.dart'
    show RadioGroupAccess;
import 'package:flutter_stratum_ui/src/components/control/radio/radio_tile.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_group.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart'
    show SelectionHelperGap;
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person pick one option of a single-choice question, under one group
/// label, hint, and error message, as a single field.
///
/// Draws the Figma RadioGroup: the [groupLabel] with an optional
/// [groupHelperText], then an optional [groupErrorText] with a warning glyph,
/// then the [children] in a column. It holds the selection: a radio below it
/// is selected while its value equals [groupValue], and a pick calls
/// [onChanged] with that value. A [children] row is any radio row, such as
/// [StratumLeftRadio], [StratumRightRadio], [StratumRadioCard], or
/// [StratumRadioTile], in any mix, all of the value type `T`. A row that
/// leaves its `style` or `size` unset takes the group's; a row that sets its
/// own keeps it, and a bare [StratumRadio] never takes either. The group fills
/// the width its parent gives and wraps its texts at any text scale. A run of
/// [StratumRadioTile] children lies side by side and wraps to the next line
/// when a line is full; every other row keeps the column, in child order. The
/// group error leaves every row's own look as it is.
///
/// ## Use when
///
/// - Two or more exclusive options answer one question, such as "Shipping
///   method"
///
/// ## Don't use when
///
/// - The user can pick several options; use [StratumCheckboxGroup] instead
/// - Each option is a setting that applies the moment it is switched; use
///   [StratumToggleGroup] instead
/// - There is only one option; use [StratumLeftCheckbox] instead
///
/// ## Accessibility
///
/// - Reads [groupLabel] as the name of the radio group, with
///   [groupHelperText] then [groupErrorText] as its hint, so each radio is
///   announced inside the question it answers
/// - Tab enters the group on the selected radio, else the first enabled one,
///   and leaves it in one stop; the arrow keys move the selection to the next
///   or previous enabled radio, wrapping at the ends; Space selects the
///   focused radio. The content side of a split row or [StratumRadioCard] is
///   one more Tab stop, and the arrow keys act on the radio sides only
/// - Reads every row as not enabled and takes no input and no Tab stop while
///   [disabled] is true
/// - Reads the radio side of every row as not enabled and takes no input and no
///   Tab stop there while [onChanged] is null; the content side of a split row
///   or [StratumRadioCard] keeps its press and its Tab stop
/// - Wraps its texts at any text scale
class StratumRadioGroup<T> extends StratumStatelessWidget {
  const new({
    super.key,
    required this.groupValue,
    required this.groupLabel,
    this.groupHelperText,
    this.groupErrorText,
    required this.children,
    this.style,
    super.size,
    super.disabled,
    required this.onChanged,
  }) : assert(
         groupLabel != '',
         'StratumRadioGroup.groupLabel must not be empty.',
       ),
       assert(
         groupHelperText != '',
         'StratumRadioGroup.groupHelperText must not be empty; pass null '
         'for no line.',
       ),
       assert(
         groupErrorText != '',
         'StratumRadioGroup.groupErrorText must not be empty; pass null '
         'for no line.',
       );

  /// The value of the selected radio; null selects none.
  final T? groupValue;

  /// Called with the value of the radio the EndUser picks; the selected radio
  /// reports nothing. Null makes the group read-only: the control side of
  /// every row takes no input and reads as not enabled, while the content side
  /// of a split row or card still calls its own `onContentPressed`.
  final ValueChanged<T?>? onChanged;

  /// The question or field name the options answer, in sentence case; read as
  /// the group's name. Must not be empty.
  final String groupLabel;

  /// The hint for the whole group; null shows no line.
  final String? groupHelperText;

  /// What is wrong with the group as a whole, such as no option chosen,
  /// between the hint and the rows; null shows no line.
  final String? groupErrorText;

  /// The Figma look a row that leaves its own `style` null takes; null draws
  /// the outline look. It reaches the rows only: the group's own texts draw the
  /// same in both looks.
  final StratumFieldStyle? style;

  /// The radio rows, top to bottom.
  final List<Widget> children;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  /// The group's own node carries its name, and each row reads not enabled by
  /// itself, so the base adds no nameless disabled node around the group.
  @override
  @protected
  bool get contributesSemantics => false;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: groupValue,
    onChanged: onChanged ?? _ignore,
    child: RadioGroupAccess(
      readOnly: onChanged == null,
      child: SelectionGroup(
        groupLabel: groupLabel,
        groupHelperText: groupHelperText,
        helperGap: SelectionHelperGap.largeAndUp,
        groupErrorText: groupErrorText,
        style: style,
        size: size,
        ownsNode: false,
        children: children,
        isTile: (child) => child is StratumRadioTile,
      ),
    ),
  );

  void _ignore(T? value) {}
}
