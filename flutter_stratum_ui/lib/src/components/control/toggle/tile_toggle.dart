/// @docImport 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/card_toggle.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/left_toggle.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/right_toggle.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/control/toggle/toggle_group.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lets a person turn one setting on or off, shown as a compact tile that a
/// short label alone identifies, for a grid of settings of equal weight.
///
/// Draws the Figma TileToggle: a bordered tile with a [StratumToggle] over the
/// optional [icon] and the [label], centered. The track stays in view whether
/// the tile is on or off, and the label reads muted while the tile is off. The
/// whole tile is one target: a tap anywhere on it, Enter, or Space calls
/// [onChanged] through one [StratumInkWell], which brings one Tab stop and the
/// focus ring around the tile. A horizontal drag that starts on the track moves
/// the knob as on the bare toggle. The tile is square: 96 px per side as Figma
/// draws it, or [customSize] when set, and it never stretches to its parent's
/// width. It grows taller only when its label cannot fit, so no text clips. A
/// [StratumToggleGroup] lays its tiles side by side and wraps them to the next
/// line when a line is full. It keeps its plain border when on and draws the
/// thicker negative border while [feedbackState] is negative. A tile draws no
/// helper or error line. While [loading] it draws the spinner arc in place of
/// the knob and refuses activation.
///
/// ## Use when
///
/// - Four or more settings must fit a tight grid and each label explains
///   itself
///
/// ## Don't use when
///
/// - A setting needs an icon or description to be understood; use
///   [StratumCardToggle] instead
/// - Settings stack in a single column; use [StratumLeftToggle] or
///   [StratumRightToggle] instead
///
/// ## Accessibility
///
/// - Reads [label] as the name of its one node, as a switch that is on or off,
///   and enabled or not; the icon reads nothing
/// - Reads [loadingLabel] as its value while [loading], else [mixedLabel] while
///   [value] is null; each takes the built-in "Saving" or "Partly on" in
///   English or Thai when null
/// - Reads as not enabled and takes no input and no Tab stop while
///   [onChanged] is null or [disabled] is true; a loading tile keeps its Tab
///   stop and ignores Enter and Space
/// - Offers a tap on the tile, Enter, or Space as the alternative to the knob
///   drag
/// - Wraps its label at any text scale and keeps the drawn track size
/// - Honors reduced motion by showing the end look of a change at once
/// - A negative [feedbackState] alone changes only color; give the reason in
///   words nearby, such as the group's error text
///   ([StratumToggleGroup.groupErrorText]).
class StratumTileToggle extends StratumStatelessWidget {
  const new({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.mixedLabel,
    this.loadingLabel,
    super.feedbackState,
    this.style,
    super.size,
    this.customSize,
    super.state,
    super.disabled,
    super.loading,
    super.themeMode,
    required this.onChanged,
    this.customStyle,
  }) : assert(label != '', 'StratumTileToggle.label must not be empty.'),
       assert(
         mixedLabel != '',
         'StratumTileToggle.mixedLabel must not be empty; pass null for the '
         'built-in partly on label.',
       ),
       assert(
         loadingLabel != '',
         'StratumTileToggle.loadingLabel must not be empty; pass null for the '
         'built-in saving label.',
       ),
       assert(
         customSize == null || customSize >= selectionTileMinSide,
         'StratumTileToggle.customSize must be at least '
         '$selectionTileMinSide: a smaller tile cannot hold its badge row and '
         'one label line and grows taller than it is wide.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// Whether the toggle is on: true moves the knob to the end, false to the
  /// start, and null draws the mixed dash. Only the caller sets null.
  final bool? value;

  /// The setting in words, shown under the track and read as its name.
  final String label;

  /// The glyph between the track and the label; null shows none.
  final Widget? icon;

  /// What a screen reader reads as the value while [value] is null; null
  /// stands for the built-in partly on label. Must not be empty.
  final String? mixedLabel;

  /// What a screen reader reads as the value while [loading] is true; null
  /// stands for the built-in saving label. Must not be empty.
  final String? loadingLabel;

  /// The Figma look of the tile and track; null takes the nearest group's,
  /// else the outline look.
  final StratumFieldStyle? style;

  /// The side of the square tile in logical px; null draws Figma's 96 px. One
  /// value sets both sides, so the tile stays square. At least 68 px, or with
  /// an [icon] the height of its content, 84 px at the default spacing; a
  /// debug build asserts on a smaller value.
  final double? customSize;

  /// Called with the new value on a tap on the tile, Enter, or Space: true from
  /// false or null, false from true; and on the release of a knob drag, once,
  /// with the side the knob rests past half the track when it differs from
  /// [value]; never while [loading]. Null leaves the tile read-only: it draws
  /// the disabled look, takes no input, and reads as not enabled.
  final ValueChanged<bool?>? onChanged;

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
      busy: loading,
      surface: SelectionSurface.stackedTile,
      tileSide: customSize,
      icon: icon,
      selected: value == true,
      negative: feedbackState?.isNegative ?? false,
      selectedBorder: false,
      surfaceMotion: StratumMotionLevel.fast,
      state: state,
      style: style,
      size: size,
      themeMode: themeMode,
      onTap: onChanged == null ? null : () => onChanged(value != true),
      controlBuilder: (context, rowStyle, rowSize) => StratumToggle(
        value: value,
        semanticLabel: label,
        mixedLabel: mixedLabel,
        loadingLabel: loadingLabel,
        feedbackState: feedbackState,
        style: rowStyle,
        size: WidgetSize.medium,
        state: state,
        loading: loading,
        themeMode: themeMode,
        onChanged: onChanged,
        customStyle: customStyle,
      ),
    );
  }
}
