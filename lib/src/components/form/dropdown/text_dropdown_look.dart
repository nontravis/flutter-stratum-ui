import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_text_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// What a text dropdown trigger's box draws for one style, size, and state.
@internal
final class TextDropdownLook {
  const new({
    required this.fill,
    required this.border,
    required this.padding,
    required this.radius,
    required this.textStyle,
    required this.gap,
    required this.iconSize,
    required this.caretSize,
    required this.caretWidth,
  });

  /// Reads each value from the theme's tokens: no fill while disabled, else
  /// the expanded fill, else the hovered one, else the style's own.
  static TextDropdownLook resolve(
    BuildContext context, {
    required StratumTextDropdownStyle style,
    required WidgetSize size,
    required bool isExpanded,
    required bool isHovered,
    required bool isDisabled,
  }) {
    final tokens = StratumTheme.of(context);
    final metrics = StratumDropdownMetrics.of(size);
    final isShaded = style == StratumTextDropdownStyle.shaded;
    return TextDropdownLook(
      fill: _fill(
        tokens,
        isShaded: isShaded,
        isExpanded: isExpanded,
        isHovered: isHovered,
        isDisabled: isDisabled,
      ),
      border: isShaded
          ? BorderSide(
              color: tokens.color.border.control.shaded,
              width: tokens.data.border.md,
            )
          : BorderSide.none,
      padding: _padding(tokens, size),
      radius: BorderRadius.circular(
        size == WidgetSize.small ? tokens.radius.sm : tokens.radius.md,
      ),
      textStyle: metrics.textStyle
          .build(context)
          .copyWith(color: tokens.color.text.defaults.primary),
      gap: size == WidgetSize.large ? tokens.space.xs2 : tokens.space.xs3,
      iconSize: metrics.iconSize,
      caretSize: _caretSize,
      caretWidth: _caretWidth,
    );
  }

  /// The box fill; null draws none.
  final Color? fill;

  /// The box border; [BorderSide.none] draws none.
  final BorderSide border;

  /// The space between the box edge and its content.
  final EdgeInsetsDirectional padding;

  /// The corner radius of the box.
  final BorderRadius radius;

  /// The text style of the label, color included.
  final TextStyle textStyle;

  /// The space between the icon, the label, the badge, the shortcut keys,
  /// and the caret.
  final double gap;

  /// The side of the leading icon.
  final double iconSize;

  /// The side the caret glyph is drawn at, the same at every size.
  final double caretSize;

  /// The width of the layout box the caret sits in, narrower than the glyph's
  /// own square so the caret takes less room beside the label.
  final double caretWidth;

  static const _caretSize = 16.0;
  static const _caretWidth = 12.0;

  static Color? _fill(
    StratumTheme tokens, {
    required bool isShaded,
    required bool isExpanded,
    required bool isHovered,
    required bool isDisabled,
  }) {
    final button = tokens.color.button;
    if (isDisabled) return null;
    if (isExpanded) {
      return isShaded ? button.shaded.active : button.secondary.active;
    }
    if (isHovered) {
      return isShaded ? button.shaded.hover : button.secondary.hover;
    }
    return isShaded ? button.shaded.normal : null;
  }

  /// The sides take 16 px at the large step and 10 px below it; above and
  /// below take 12 px at the large step and 8 px below it. The box height is a
  /// minimum, so large text grows the box instead of clipping.
  static EdgeInsetsDirectional _padding(StratumTheme tokens, WidgetSize size) =>
      EdgeInsetsDirectional.symmetric(
        horizontal: size == WidgetSize.large
            ? tokens.space.md
            : tokens.space.xs,
        vertical: size == WidgetSize.large ? tokens.space.sm : tokens.space.xs2,
      );
}
