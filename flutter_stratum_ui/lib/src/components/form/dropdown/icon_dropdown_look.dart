import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_icon_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// What an icon dropdown trigger's box draws for one style, size, and state.
@internal
final class IconDropdownLook {
  const new({
    required this.fill,
    required this.hoverOverlay,
    required this.border,
    required this.padding,
    required this.radius,
    required this.gap,
    required this.iconSize,
    required this.caretSize,
    required this.iconOpacity,
  });

  /// Reads each value from the theme's tokens: the disabled fill, else the
  /// style's own with the expanded or hovered tier over it or in its place.
  static IconDropdownLook resolve(
    BuildContext context, {
    required StratumIconDropdownStyle style,
    required WidgetSize size,
    required bool isExpanded,
    required bool isHovered,
    required bool isDisabled,
  }) {
    final tokens = StratumTheme.of(context);
    final tier = isDisabled
        ? null
        : _tier(tokens, style, isExpanded, isHovered);
    final isLaidOver = style == StratumIconDropdownStyle.outline;
    final base = _base(tokens, style, isDisabled: isDisabled);
    return IconDropdownLook(
      fill: tier != null && !isLaidOver ? tier : base,
      hoverOverlay: isLaidOver ? tier : null,
      border: _border(
        tokens,
        style,
        isExpanded: isExpanded,
        isHovered: isHovered,
        isDisabled: isDisabled,
      ),
      padding: _padding(tokens, size),
      radius: BorderRadius.circular(
        size == WidgetSize.small ? tokens.radius.sm : tokens.radius.md,
      ),
      gap: size == WidgetSize.large ? tokens.space.xs2 : tokens.space.xs3,
      iconSize: StratumDropdownMetrics.of(size).iconSize,
      caretSize: _caretSize,
      iconOpacity: isDisabled
          ? StratumThemeApplication.of(context).opacity.disabled
          : 1,
    );
  }

  /// The box fill; null draws none.
  final Color? fill;

  /// The tint laid over [fill] while the list is open or the pointer hovers,
  /// for the outline style only; null lays none.
  final Color? hoverOverlay;

  /// The box border; [BorderSide.none] draws none.
  final BorderSide border;

  /// The space between the box edge and its content.
  final EdgeInsetsDirectional padding;

  /// The corner radius of the box.
  final BorderRadius radius;

  /// The space between the icon, the badge, and the shortcut keys.
  final double gap;

  /// The side of the icon.
  final double iconSize;

  /// The side of the caret, the same at every size.
  final double caretSize;

  static const _caretSize = 16.0;

  /// The opacity of the icon and the badge.
  final double iconOpacity;

  /// [fill] with [hoverOverlay] laid over it; null draws none.
  Color? get composedFill {
    final overlay = hoverOverlay;
    final base = fill;
    if (overlay == null || base == null) return base;
    return Color.alphaBlend(overlay, base);
  }

  static Color? _base(
    StratumTheme tokens,
    StratumIconDropdownStyle style, {
    required bool isDisabled,
  }) {
    final color = tokens.color;
    if (isDisabled) {
      return style == StratumIconDropdownStyle.simple
          ? null
          : color.background.control.inputDisabled;
    }
    return switch (style) {
      StratumIconDropdownStyle.outline =>
        color.background.control.inputOutlined,
      StratumIconDropdownStyle.shaded => color.button.shaded.normal,
      StratumIconDropdownStyle.simple => null,
    };
  }

  static Color? _tier(
    StratumTheme tokens,
    StratumIconDropdownStyle style,
    bool isExpanded,
    bool isHovered,
  ) {
    final button = tokens.color.button;
    final isShaded = style == StratumIconDropdownStyle.shaded;
    if (isExpanded) {
      return isShaded ? button.shaded.active : button.secondary.active;
    }
    if (isHovered) {
      return isShaded ? button.shaded.hover : button.secondary.hover;
    }
    return null;
  }

  static BorderSide _border(
    StratumTheme tokens,
    StratumIconDropdownStyle style, {
    required bool isExpanded,
    required bool isHovered,
    required bool isDisabled,
  }) {
    final border = tokens.color.border;
    final width = tokens.data.border.md;
    return switch (style) {
      StratumIconDropdownStyle.simple => BorderSide.none,
      StratumIconDropdownStyle.shaded => BorderSide(
        color: border.control.shaded,
        width: width,
      ),
      StratumIconDropdownStyle.outline => BorderSide(
        color: isDisabled
            ? border.defaults.normal
            : isExpanded
            ? border.defaults.active
            : isHovered
            ? border.defaults.hover
            : border.defaults.normal,
        width: width,
      ),
    };
  }

  static EdgeInsetsDirectional _padding(StratumTheme tokens, WidgetSize size) =>
      switch (size) {
        WidgetSize.large => EdgeInsetsDirectional.symmetric(
          horizontal: tokens.space.md,
          vertical: tokens.space.sm,
        ),
        WidgetSize.medium => EdgeInsetsDirectional.all(tokens.space.xs),
        _ => EdgeInsetsDirectional.all(tokens.space.xs2),
      };
}
