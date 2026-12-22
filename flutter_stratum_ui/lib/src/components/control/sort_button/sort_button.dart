/// @docImport 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
library;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/counted_button.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Opens the options that reorder a list or grid, and marks when its order
/// differs from the default.
///
/// Draws the Figma SortButton: an ascending-sort glyph in the IconButton box
/// at small, medium, or large, in the `ghost`, `outline`, or `shaded` style.
/// The glyph is pale at rest and darkens while hovered, pressed, or while
/// [count] is above 0. A positive [count] draws a small blue [StratumCounter]
/// at the top end corner of the box, which mirrors under right-to-left text;
/// the box keeps its size at any count, and a count past the counter's
/// maximum shows its capped text. A [count] of 0 or less draws no counter. A
/// boxed style draws an 8 px space on the leading side, and on the trailing
/// side when asked; the `ghost` style draws none. A tap, Enter, or Space runs
/// [onPressed].
///
/// The button opens nothing itself: [onPressed] shows the options.
///
/// ## Use when
///
/// - A list or grid offers several sort criteria the user chooses among
/// - The chosen order must stay visible after the options close
///
/// ## Don't use when
///
/// - The action narrows the results rather than reorders them; use
///   [StratumFilterButton] instead
/// - Only one order exists; draw no button
///
/// ## Accessibility
///
/// - Reads [semanticLabel] as the name of its one button node, with its
///   enabled, disabled, and focused states, and a [count] above 0 as the
///   node's value; name the current order, such as "Sort, newest first",
///   since the marker alone does not say which order is on
/// - Adds no node for the counter: the number is the value of the button
/// - Shows [semanticLabel] as its tooltip, never the count, on a pointer
///   rest, keyboard focus, or a long press, even while disabled; [tooltip]
///   replaces the text, and an empty one shows none
/// - Keeps its drawn size and the counter's rect at any text scale, since it
///   holds no text that scales
/// - Binds no key but Enter and Space; the screen that opens the options moves
///   focus into them
/// - Honors reduced motion by jumping the hover and press change
class StratumSortButton extends StratumStatefulWidget {
  const new({
    super.key,
    required this.semanticLabel,
    this.count = 0,
    this.showLeadingSpace = true,
    this.showTrailingSpace = false,
    this.tooltip,
    this.style = StratumButtonStyle.ghost,
    super.size,
    double? customSize,
    super.state,
    super.disabled,
    super.themeMode,
    this.onPressed,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumSortButton.semanticLabel must not be empty.',
       ),
       assert(
         style == StratumButtonStyle.ghost ||
             style == StratumButtonStyle.outline ||
             style == StratumButtonStyle.shaded,
         'StratumSortButton.style takes ghost, outline, or shaded, the '
         'three styles its Figma set draws.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The current order, read by a screen reader as the button's name. Must
  /// not be empty: a debug build asserts.
  final String semanticLabel;

  /// How many sort criteria are on; above 0 draws the counter and the active
  /// glyph, 0 or less draws neither.
  final int count;

  /// The Figma look: `ghost`, `outline`, or `shaded`; any other style asserts
  /// in a debug build.
  final StratumButtonStyle style;

  /// Whether a boxed style draws its 8 px space on the leading side.
  final bool showLeadingSpace;

  /// Whether a boxed style draws its 8 px space on the trailing side.
  final bool showTrailingSpace;

  /// The text the tooltip shows in place of [semanticLabel], read after the
  /// name; null shows the name, and an empty text turns the tooltip off.
  final String? tooltip;

  /// Runs on a tap, Enter, or Space; null leaves the button inert.
  final VoidCallback? onPressed;

  /// This button's own side, glyph side, padding, radius, and colors, over
  /// the theme's; null draws the style.
  final StratumIconButtonCustomStyle? customStyle;

  /// This button's own side, glyph side, and padding, over the step's; null
  /// draws the step. A custom size sets the box over it, and a [customStyle]
  /// value wins over both.
  final StratumIconButtonMetrics? metrics;

  @override
  State<StratumSortButton> createState() => _StratumSortButtonState();
}

class _StratumSortButtonState extends State<StratumSortButton> {
  @override
  Widget build(BuildContext context) => CountedButton(
    host: widget,
    glyph: PhosphorIconsRegular.sortAscending,
    semanticLabel: widget.semanticLabel,
    count: widget.count,
    tooltip: widget.tooltip,
    style: widget.style,
    showLeadingSpace: widget.showLeadingSpace,
    showTrailingSpace: widget.showTrailingSpace,
    onPressed: widget.onPressed,
    customStyle: widget.customStyle,
    metrics: widget.metrics,
  );
}
