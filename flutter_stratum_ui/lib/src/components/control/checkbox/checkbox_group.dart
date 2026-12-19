/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_card.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/right_checkbox.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/toggle_group.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_tile.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_group.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Collects checkbox options that answer one question under one group label,
/// hint, and error message, as a single field.
///
/// Draws the Figma CheckboxGroup: the [groupLabel] with an optional
/// [groupHelperText], then an optional [groupErrorText] with a warning glyph,
/// then the [children] in a column. A [children] row is any checkbox row, such
/// as [StratumLeftCheckbox], [StratumRightCheckbox], [StratumCheckboxCard], or
/// [StratumCheckboxTile], in any mix, each keeping its own value and
/// callback. A row that leaves its `style` or `size` unset takes the group's;
/// a row that sets its own keeps it. The group fills the width its parent
/// gives and wraps its texts at any text scale. A run of [StratumCheckboxTile]
/// children lies side by side and wraps to the next line when a line is full;
/// every other row keeps the column, in child order. The group error leaves
/// every row's own look as it is.
///
/// ## Use when
///
/// - Two or more options answer one question, such as "Select all that apply"
///
/// ## Don't use when
///
/// - Only one option can be picked; use [StratumRadioGroup] instead
/// - Each option is a setting that applies the moment it is switched; use
///   [StratumToggleGroup] instead
/// - There is only one option; use [StratumLeftCheckbox] instead
///
/// ## Accessibility
///
/// - Reads [groupLabel] as the name of the group, with [groupHelperText] then
///   [groupErrorText] as its hint, so each row is announced inside the question
///   it answers
/// - Takes no Tab stop of its own: Tab reaches each enabled row in turn, and
///   Space or Enter toggles the focused one
/// - Disables every row, so none takes input or a Tab stop, while [disabled] is
///   true
/// - Wraps its texts at any text scale
class StratumCheckboxGroup extends StratumStatelessWidget {
  const new({
    super.key,
    required this.groupLabel,
    this.groupHelperText,
    this.groupErrorText,
    required this.children,
    this.style,
    super.size,
    super.disabled,
  }) : assert(
         groupLabel != '',
         'StratumCheckboxGroup.groupLabel must not be empty.',
       ),
       assert(
         groupHelperText != '',
         'StratumCheckboxGroup.groupHelperText must not be empty; pass null '
         'for no line.',
       ),
       assert(
         groupErrorText != '',
         'StratumCheckboxGroup.groupErrorText must not be empty; pass null '
         'for no line.',
       );

  /// The question or field name the options answer, in sentence case; read as
  /// the group's name. Must not be empty.
  final String groupLabel;

  /// The hint for the whole group; null shows no line.
  final String? groupHelperText;

  /// What is wrong with the group as a whole, such as no required option
  /// ticked, between the hint and the rows; null shows no line.
  final String? groupErrorText;

  /// The Figma look a row that leaves its own `style` null takes; null draws
  /// the outline look. It reaches the rows only: the group's own texts draw the
  /// same in both looks.
  final StratumFieldStyle? style;

  /// The checkbox rows, top to bottom.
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
  Widget build(BuildContext context) => SelectionGroup(
    groupLabel: groupLabel,
    groupHelperText: groupHelperText,
    groupErrorText: groupErrorText,
    style: style,
    size: size,
    children: children,
    isTile: (child) => child is StratumCheckboxTile,
  );
}
