import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The icon above its label, centered in the media box, for the empty and the
/// failed look of Image and Video.
///
/// The label joins the enclosing semantics node as text, whole; the drawn
/// icon and text are hidden from the screen reader.
///
/// A label wraps, never shortens. The icon hides once icon, gap, and wrapped
/// label together are taller than the box: shrinking the column instead would
/// shrink text the EndUser enlarged. The decision reads the drawn label's own
/// layout. A label taller than the box alone starts at the box top and is
/// clipped by the box.
class MediaPlaceholder extends StatelessWidget {
  const new({
    super.key,
    required this.icon,
    required this.showIcon,
    this.label,
    this.showLabel = true,
    this.themeMode,
    this.customStyle,
    this.metrics,
  });

  /// The glyph over the label.
  final IconData icon;

  /// Whether the icon shows; false leaves the label alone.
  final bool showIcon;

  /// The text under the icon; null shows the icon alone, and an empty text is
  /// shown as given.
  final String? label;

  /// Whether the label is drawn; false still reads it, so a screen reader
  /// keeps the text the box does not show.
  final bool showLabel;

  /// The icon size and gap to draw; null draws the medium step.
  final StratumMediaMetrics? metrics;

  /// The box's own icon color, size, label style, and gap, over [metrics] and
  /// the theme's.
  final StratumMediaStyle? customStyle;

  /// The theme mode of the colors and the label; null follows the app's.
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final custom = customStyle;
    final step = metrics ?? StratumMediaMetrics.of(WidgetSize.medium);
    final iconSize = custom?.iconSize ?? step.iconSize;
    final text = label;
    final layout = CustomMultiChildLayout(
      delegate: _PlaceholderDelegate(
        iconSize: iconSize,
        gap: custom?.gap ?? step.gap,
      ),
      children: [
        if (showIcon)
          LayoutId(
            id: _Part.icon,
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  constraints.isTight && constraints.maxHeight == 0
                  ? const SizedBox.shrink()
                  : Icon(
                      icon,
                      size: iconSize,
                      color:
                          custom?.iconColor ??
                          theme.color.icon.defaults.tertiary,
                    ),
            ),
          ),
        if (text != null && showLabel)
          LayoutId(
            id: _Part.label,
            child: OwnTextLines(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: _labelStyle(context, custom),
              ),
            ),
          ),
      ],
    );
    if (text == null) return layout;
    // The node covers the whole box, so a label the box clips still reads in
    // full, and the drawn text under it adds no second announcement.
    return Semantics(
      label: text,
      child: ExcludeSemantics(child: layout),
    );
  }

  TextStyle _labelStyle(BuildContext context, StratumMediaStyle? custom) {
    var style = StratumTextStyle.body.s14.medium.colorTertiary;
    final mode = themeMode;
    if (mode != null) style = style.themeMode(mode);
    return style.build(context).merge(custom?.labelStyle);
  }
}

enum _Part { icon, label }

/// Lays the label out first, then gives the icon its size or none by whether
/// icon, gap, and label fit the box, and centers the column down the box, or
/// starts it at the top when the label alone overflows.
class _PlaceholderDelegate extends MultiChildLayoutDelegate {
  new({required this.iconSize, required this.gap});

  final double iconSize;
  final double gap;

  @override
  void performLayout(Size size) {
    final labelSize = hasChild(_Part.label)
        ? layoutChild(_Part.label, BoxConstraints(maxWidth: size.width))
        : Size.zero;
    final hasLabel = hasChild(_Part.label);
    final columnHeight = iconSize + (hasLabel ? gap + labelSize.height : 0);
    final iconShows = hasChild(_Part.icon) && columnHeight <= size.height;
    if (hasChild(_Part.icon)) {
      layoutChild(
        _Part.icon,
        BoxConstraints.tight(iconShows ? Size.square(iconSize) : Size.zero),
      );
    }
    final contentHeight = iconShows ? columnHeight : labelSize.height;
    final top = math.max(0.0, (size.height - contentHeight) / 2);
    if (iconShows) {
      positionChild(_Part.icon, Offset((size.width - iconSize) / 2, top));
    }
    if (hasLabel) {
      positionChild(
        _Part.label,
        Offset(
          (size.width - labelSize.width) / 2,
          iconShows ? top + iconSize + gap : top,
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_PlaceholderDelegate oldDelegate) =>
      oldDelegate.iconSize != iconSize || oldDelegate.gap != gap;
}
