/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_card.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person tick several short options laid out side by side in a grid,
/// each recognized at a glance.
///
/// Draws the Figma CheckboxTile: a bordered tile with the optional [icon] over
/// the [label], centered. A ticked tile draws a thicker border and a
/// [StratumCheckbox] badge in its top end corner; an unticked one shows no
/// badge. The whole tile is one target: a tap anywhere on it, Enter, or Space
/// calls [onChanged] through one [StratumInkWell], which brings one Tab stop
/// and the focus ring around the tile. The tile is square: 96 px per side as
/// Figma draws it, or [customSize] when set, and it never stretches to its
/// parent's width. It grows taller only when its label cannot fit, so no text
/// clips. A [StratumCheckboxGroup] lays its tiles side by side and wraps them
/// to the next line when a line is full. A tile draws no helper or error line;
/// a negative [feedbackState] draws its negative border.
///
/// ## Use when
///
/// - Features, tags, or categories sit in a grid and each needs only a label
///   and an optional icon
///
/// ## Don't use when
///
/// - Each option needs a description to be understood; use
///   [StratumCheckboxCard] instead
/// - The options read as a vertical list; use [StratumLeftCheckbox] instead
///
/// ## Accessibility
///
/// - Reads [label] as the name of its one node, with checked or unchecked, and
///   enabled or not, whether or not the badge shows
/// - Reads as not enabled and takes no input and no Tab stop while
///   [onChanged] is null or [disabled] is true
/// - Wraps its label at any text scale and keeps the drawn badge size
/// - Honors reduced motion by showing the end look of a change at once
/// - A negative [feedbackState] alone changes only color; give the reason in
///   words nearby, such as the group's error text
///   ([StratumCheckboxGroup.groupErrorText]).
class StratumCheckboxTile extends StratumStatelessWidget {
  const new({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    super.feedbackState,
    this.style,
    super.size,
    this.customSize,
    super.state,
    super.disabled,
    super.themeMode,
    required this.onChanged,
    this.customStyle,
  }) : assert(label != '', 'StratumCheckboxTile.label must not be empty.'),
       assert(
         customSize == null || customSize >= selectionTileMinSide,
         'StratumCheckboxTile.customSize must be at least '
         '$selectionTileMinSide: a smaller tile cannot hold its badge row and '
         'one label line and grows taller than it is wide.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// Whether the tile is ticked: true draws the badge and the thicker border.
  final bool value;

  /// The option in words, shown under the icon and read as its name.
  final String label;

  /// The glyph over the label; null shows none.
  final Widget? icon;

  /// The Figma look of the tile; null takes the nearest group's, else the
  /// outline look.
  final StratumFieldStyle? style;

  /// The side of the square tile in logical px; null draws Figma's 96 px. One
  /// value sets both sides, so the tile stays square. At least 68 px, the
  /// smallest side that holds the badge row and one line of label, or with an
  /// [icon] the height of its content, 96 px at the default spacing; a debug
  /// build asserts on a smaller value.
  final double? customSize;

  /// Called with the new value on a tap, Enter, or Space. Null leaves the tile
  /// read-only: it draws the disabled look, takes no input, and reads as not
  /// enabled.
  final ValueChanged<bool>? onChanged;

  /// The badge's own colors, over the theme's; null draws the themed look.
  final StratumCheckboxCustomStyle? customStyle;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final negative = feedbackState?.isNegative ?? false;
    return SelectionRow(
      label: label,
      surface: SelectionSurface.tile,
      tileSide: customSize,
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
        feedbackState: feedbackState,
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
