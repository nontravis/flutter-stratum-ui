import 'package:flutter_stratum_ui/src/components/common/model/drop_zone/stratum_drop_zone_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// What a drop zone's box draws for one style, size, and state.
@internal
final class DropZoneLook {
  const new({
    required this.fill,
    required this.borderColor,
    required this.borderWidth,
    required this.isDashed,
    required this.radius,
    required this.padding,
    required this.gap,
    required this.textGap,
    required this.iconSize,
    required this.iconColor,
    required this.isStacked,
    required this.textAlign,
    required this.labelStyle,
    required this.helperStyle,
    required this.helperOpacity,
    required this.showsHelper,
    required this.errorStyle,
    required this.errorGap,
    required this.besideAlignment,
  });

  /// Reads each value from the theme's tokens, and the size's own numbers
  /// from the step [size] draws.
  static DropZoneLook resolve(
    BuildContext context, {
    required StratumDropZoneStyle style,
    required WidgetSize size,
    required bool isDisabled,
    required bool isDragged,
    required bool isNegative,
    required bool isHovered,
    required bool isPressed,
  }) {
    final tokens = StratumTheme.of(context);
    final step = _stepOf(size);
    final isOutline = style == StratumDropZoneStyle.outline;
    return DropZoneLook(
      fill: _fill(
        tokens,
        isOutline: isOutline,
        isDragged: isDragged,
        isHovered: isHovered,
        isPressed: isPressed,
      ),
      borderColor: isDragged
          ? tokens.color.border.color.blue
          : isNegative
          ? tokens.color.border.color.negative
          : isPressed
          ? tokens.color.border.defaults.active
          : isHovered
          ? tokens.color.border.defaults.hover
          : isOutline
          ? tokens.color.border.defaults.contrast
          : tokens.color.border.control.shaded,
      borderWidth: isDragged
          ? _draggedBorderWidth
          : !isOutline && !isNegative && (isHovered || isPressed)
          ? tokens.border.sm
          : tokens.border.md,
      isDashed: isOutline && !isDragged,
      radius: radiusOf(context),
      padding: isDragged ? step.draggedPadding ?? step.padding : step.padding,
      gap: isOutline ? step.outlineGap : step.shadedGap,
      textGap: _textGap,
      iconSize: step.iconSize,
      iconColor: isDisabled
          ? tokens.color.icon.defaults.tertiary
          : tokens.color.icon.defaults.primary,
      isStacked: step.isStacked,
      textAlign: step.textAlign,
      labelStyle: step.labelStyle.colorPrimary.build(context),
      helperStyle: StratumTextStyle.body.s12.regular.colorSecondary.build(
        context,
      ),
      helperOpacity: isDisabled ? _disabledHelperOpacity : 1,
      showsHelper: !isDragged,
      errorStyle: StratumTextStyle.body.s12.regular
          .color(tokens.color.text.color.negative)
          .build(context),
      errorGap: tokens.space.xs4,
      besideAlignment: isDragged
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
    );
  }

  /// The box fill: its idle color, with the hover or press tint laid over it
  /// while the zone is not dragged.
  static Color _fill(
    StratumTheme tokens, {
    required bool isOutline,
    required bool isDragged,
    required bool isHovered,
    required bool isPressed,
  }) {
    final color = tokens.color;
    if (isDragged && !isOutline) return color.state.hover;
    final idle = isOutline
        ? color.background.defaults.normal
        : color.background.defaults.surfaceLight;
    if (isDragged) return idle;
    if (isPressed) return Color.alphaBlend(color.state.pressLight, idle);
    if (isHovered) return Color.alphaBlend(color.state.hoverLight, idle);
    return idle;
  }

  /// The corner radius of every drop zone box.
  static BorderRadius radiusOf(BuildContext context) =>
      BorderRadius.circular(StratumTheme.of(context).radius.md);

  /// The box fill.
  final Color fill;

  /// The border color, dashes included.
  final Color borderColor;

  /// The border width; the border sits inside the box edge and adds no
  /// space.
  final double borderWidth;

  /// Whether the border is dashed; false draws it solid.
  final bool isDashed;

  /// The corner radius of the box.
  final BorderRadius radius;

  /// The space between the box edge and its content.
  final EdgeInsetsGeometry padding;

  /// The space between the icon and the text.
  final double gap;

  /// The space between the label and the helper line.
  final double textGap;

  /// The side of the icon.
  final double iconSize;

  /// The color of the icon.
  final Color iconColor;

  /// Whether the icon sits above the text; false puts it before the text.
  final bool isStacked;

  /// How the label and the helper line align.
  final TextAlign textAlign;

  /// The text style of the label, color included.
  final TextStyle labelStyle;

  /// The text style of the helper line, color included.
  final TextStyle helperStyle;

  /// The opacity of the helper line, over the fade of the whole box.
  final double helperOpacity;

  /// Whether the helper line shows; a dragged zone hides it.
  final bool showsHelper;

  /// The text style of the error line and its warning mark.
  final TextStyle errorStyle;

  /// The space between the warning mark and the error text.
  final double errorGap;

  /// How the icon and the text line up on the row of the small step.
  final CrossAxisAlignment besideAlignment;

  static const _textGap = 2.0;
  static const _disabledHelperOpacity = 0.7;
  // Figma draws the dragged border 2 px wide, which no border token holds.
  static const _draggedBorderWidth = 2.0;

  /// The step [size] draws; a size the zone lacks takes the nearest drawn
  /// one, the smaller on a tie.
  static _DropZoneStep _stepOf(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => _small,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => _large,
  };

  static final _large = _DropZoneStep(
    padding: SpaceDirectional.insetOnly(
      start: 16,
      top: 48,
      end: 16,
      bottom: 48,
    ),
    outlineGap: 6,
    shadedGap: 6,
    iconSize: 24,
    isStacked: true,
    textAlign: TextAlign.center,
    labelStyle: StratumTextStyle.body.s14.medium,
  );

  static final _small = _DropZoneStep(
    padding: SpaceDirectional.insetAll(16),
    draggedPadding: SpaceDirectional.insetOnly(
      start: 16,
      top: 25,
      end: 16,
      bottom: 25,
    ),
    outlineGap: 6,
    shadedGap: 8,
    iconSize: 16,
    isStacked: false,
    textAlign: TextAlign.start,
    labelStyle: StratumTextStyle.body.s12.medium,
  );
}

/// The numbers one size draws that its Figma set binds to no token.
final class _DropZoneStep {
  const new({
    required this.padding,
    this.draggedPadding,
    required this.outlineGap,
    required this.shadedGap,
    required this.iconSize,
    required this.isStacked,
    required this.textAlign,
    required this.labelStyle,
  });

  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? draggedPadding;
  final double outlineGap;
  final double shadedGap;
  final double iconSize;
  final bool isStacked;
  final TextAlign textAlign;
  final StratumTextStyle labelStyle;
}
