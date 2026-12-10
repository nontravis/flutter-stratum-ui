/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/left_radio.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio_card.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_pick.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person pick one of a few short options laid out side by side in a
/// grid, each recognized at a glance.
///
/// Draws the Figma RadioTile: a bordered tile with the optional [icon] over
/// the [label], centered. It holds no selection of its own: like the radio, it
/// reads the group value and reports a pick through the [StratumRadioGroup]
/// or Flutter [RadioGroup] of the same value type above it. A selected tile
/// draws a thicker border and a [StratumRadio] badge in its top end corner; an
/// unselected one shows no badge. The whole tile is one target: a tap anywhere
/// on it, Enter, or Space reports [value] to the group through one
/// [StratumInkWell], which brings one focus stop and the focus ring around the
/// tile. The tile is square: 96 px per side as Figma draws it, or [customSize]
/// when set, and it never stretches to its parent's width. It grows taller
/// only when its label cannot fit, so no text clips. A [StratumRadioGroup]
/// lays its tiles side by side and wraps them to the next line when a line is
/// full. A tile draws no helper or error line; a negative [feedbackState]
/// draws its negative border.
///
/// ## Use when
///
/// - Modes or categories sit in a grid and each needs only a label and an
///   optional icon
///
/// ## Don't use when
///
/// - Each option needs a description to be understood; use [StratumRadioCard]
///   instead
/// - The options read as a vertical list; use [StratumLeftRadio] instead
///
/// ## Accessibility
///
/// - Reads [label] as the name of its one node, with selected or not in a
///   mutually exclusive group, and enabled or not, whether or not the badge
///   shows
/// - Tab enters the group on the selected tile, else the first enabled one;
///   the arrow keys move the selection to the next or previous enabled tile,
///   wrapping at the ends; Space selects the focused tile
/// - Reads as not enabled and takes no input and no Tab stop while [disabled]
///   is true
/// - Wraps its label at any text scale and keeps the drawn badge size
/// - Honors reduced motion by showing the end look of a change at once
/// - A negative [feedbackState] alone changes only color; give the reason in
///   words nearby, such as the group's error text
///   ([StratumRadioGroup.groupErrorText]).
class StratumRadioTile<T> extends StratumStatelessWidget {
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
    this.customStyle,
  }) : assert(label != '', 'StratumRadioTile.label must not be empty.'),
       assert(
         customSize == null || customSize >= selectionTileMinSide,
         'StratumRadioTile.customSize must be at least '
         '$selectionTileMinSide: a smaller tile cannot hold its badge row and '
         'one label line and grows taller than it is wide.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The value this tile stands for: it is selected while the group value
  /// equals it, and a pick reports it.
  final T value;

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

  /// The badge's own colors, over the theme's; null draws the themed look.
  final StratumRadioCustomStyle? customStyle;

  @override
  @protected
  bool get dimsWhenDisabled => false;

  @override
  Widget build(BuildContext context) {
    final pick = RadioPick.of<T>(
      context,
      value: value,
      owner: 'StratumRadioTile',
      noun: 'tile',
    );
    return SelectionRow(
      label: label,
      surface: SelectionSurface.tile,
      tileSide: customSize,
      icon: icon,
      selected: pick.selected,
      negative: feedbackState?.isNegative ?? false,
      state: state,
      style: style,
      size: size,
      themeMode: themeMode,
      onTap: pick.onTap,
      controlBuilder: (context, rowStyle, rowSize) => StratumRadio<T>(
        value: value,
        semanticLabel: label,
        feedbackState: feedbackState,
        style: rowStyle,
        size: WidgetSize.medium,
        state: state,
        themeMode: themeMode,
        customStyle: customStyle,
      ),
    );
  }
}
