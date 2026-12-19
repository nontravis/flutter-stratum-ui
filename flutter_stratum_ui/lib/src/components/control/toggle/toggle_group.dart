/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/card_toggle.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/left_toggle.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/right_toggle.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_group.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/tile_toggle.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Groups several independent switches under one label, hint, and error
/// message, each applying at once and on or off whatever the others are.
///
/// Draws the Figma ToggleGroup: the [groupLabel] with an optional
/// [groupHelperText], then an optional [groupErrorText] with a warning glyph,
/// then the [children] in a column. A [children] row is any toggle row, such as
/// [StratumLeftToggle], [StratumRightToggle], [StratumCardToggle], or
/// [StratumTileToggle], in any mix, each keeping its own value and callback. A
/// row that leaves its `style` or `size` unset takes the group's; a row that
/// sets its own keeps it. The group fills the width its parent gives and wraps
/// its texts at any text scale. A run of [StratumTileToggle] children lies side
/// by side and wraps to the next line when a line is full; every other row
/// keeps the column, in child order. The group error leaves every row's own
/// look as it is.
///
/// ## Use when
///
/// - A settings category, such as "Alerts", holds two to eight related
///   switches
///
/// ## Don't use when
///
/// - Only one option may be on at a time; use [StratumRadioGroup] instead
/// - The choices are sent together with a form, not applied at once; use
///   [StratumCheckboxGroup] instead
/// - Each option needs an icon and its own card; use [StratumCardToggle]
///   instead
///
/// ## Accessibility
///
/// - Reads [groupLabel] as the name of the group, with [groupHelperText] then
///   [groupErrorText] as its hint, so each switch is read with its category,
///   such as "Alerts, Email"
/// - Takes no Tab stop of its own: Tab reaches each enabled switch in turn, and
///   Space or Enter toggles the focused one
/// - Disables every row, so none takes input or a Tab stop, while [disabled] is
///   true
/// - Wraps its texts at any text scale
class StratumToggleGroup extends StratumStatelessWidget {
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
         'StratumToggleGroup.groupLabel must not be empty.',
       ),
       assert(
         groupHelperText != '',
         'StratumToggleGroup.groupHelperText must not be empty; pass null '
         'for no line.',
       ),
       assert(
         groupErrorText != '',
         'StratumToggleGroup.groupErrorText must not be empty; pass null '
         'for no line.',
       );

  /// The category the switches belong to, such as "Alerts", not the action;
  /// read as the group's name. Must not be empty.
  final String groupLabel;

  /// A rule that applies to every switch in the group; null shows no line.
  final String? groupHelperText;

  /// What went wrong with the group as a whole, such as a failed change,
  /// between the hint and the rows; null shows no line.
  final String? groupErrorText;

  /// The Figma look a row that leaves its own `style` null takes; null draws
  /// the outline look. It reaches the rows only: the group's own texts draw the
  /// same in both looks.
  final StratumFieldStyle? style;

  /// The toggle rows, top to bottom.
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
    isTile: (child) => child is StratumTileToggle,
  );
}
