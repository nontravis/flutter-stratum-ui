import 'dart:math';

import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The state a dropdown field's box draws.
@internal
enum DropdownLookState {
  /// At rest.
  normal,

  /// Disabled.
  disabled,

  /// A pointer is over the box.
  hovered,

  /// The box or its open list holds focus.
  focused,

  /// The field shows an error message.
  negative,

  /// The field shows a warning message.
  warning,

  /// The field shows a success message.
  positive,
}

/// The design's spacer before the value at the small, medium, and larger
/// steps.
const double _smallLeadingSpacer = 8;
const double _mediumLeadingSpacer = 6;
const double _largeLeadingSpacer = 10;

/// What a dropdown field's box draws for one style, size, and state.
@internal
final class DropdownLook {
  const new({
    required this.fill,
    required this.tint,
    required this.border,
    required this.inputPadding,
    required this.radius,
    required this.valueStyle,
    required this.iconSize,
    required this.partOpacity,
  });

  /// Reads each value from the theme's tokens: the fill and border of the
  /// style's state row, and the size's padding, radius, text, and icon.
  ///
  /// [boxHeight] is the height of a box shorter than its size step; null
  /// takes the step's own. [hasIcon] is whether a leading icon follows the
  /// space the box keeps at its start.
  static DropdownLook resolve(
    BuildContext context, {
    required StratumFieldStyle style,
    required WidgetSize size,
    required DropdownLookState state,
    required bool isFilled,
    bool hasIcon = false,
    double? boxHeight,
  }) {
    final tokens = StratumTheme.of(context);
    final metrics = StratumDropdownMetrics.of(size);
    final isShaded = style == StratumFieldStyle.shaded;
    return DropdownLook(
      fill: _fill(tokens, isShaded: isShaded, state: state),
      tint: isShaded ? null : _tint(tokens, state),
      border: BorderSide(
        color: _borderColor(tokens, isShaded: isShaded, state: state),
        width: tokens.border.md,
      ),
      inputPadding: _padding(
        context,
        metrics,
        boxHeight ?? metrics.height,
        leadingSpace: _leadingSpace(size, metrics, hasIcon: hasIcon),
      ),
      radius: BorderRadius.circular(
        size <= WidgetSize.small ? tokens.radius.sm : tokens.radius.md,
      ),
      valueStyle: metrics.textStyle
          .build(context)
          .copyWith(
            color: _ink(context, tokens, state: state, isFilled: isFilled),
          ),
      iconSize: metrics.iconSize,
      partOpacity: state == DropdownLookState.disabled
          ? StratumThemeApplication.of(context).opacity.disabled
          : 1,
    );
  }

  /// The box fill, before [tint].
  final Color fill;

  /// The tint laid over [fill] while the pointer hovers or the field holds
  /// focus, for the outline style only; null lays none.
  final Color? tint;

  /// The box border.
  final BorderSide border;

  /// The space between the box edge and its content: the sides, and above
  /// and below one unscaled line, so the box grows with scaled text. The end
  /// is the space after the caret.
  final EdgeInsetsDirectional inputPadding;

  /// The corner radius of the box.
  final BorderRadius radius;

  /// The text style of the picked label and the placeholder, color included.
  final TextStyle valueStyle;

  /// The side of the leading icon and of the caret.
  final double iconSize;

  /// The opacity of the icon, the loading arc, the shortcut keys, and the
  /// required mark; the field applies it only where no disabled component
  /// above already fades it.
  final double partOpacity;

  /// [fill] with [tint] laid over it.
  Color get composedFill {
    final tint = this.tint;
    return tint == null ? fill : Color.alphaBlend(tint, fill);
  }

  static Color _fill(
    StratumTheme tokens, {
    required bool isShaded,
    required DropdownLookState state,
  }) {
    final color = tokens.color;
    final shaded = color.button.shaded;
    return switch (state) {
      DropdownLookState.disabled => color.background.control.inputDisabled,
      DropdownLookState.hovered when isShaded => shaded.hover,
      DropdownLookState.focused when isShaded => shaded.active,
      _ when isShaded => shaded.normal,
      DropdownLookState.negative => color.background.subtle.negative,
      DropdownLookState.warning => color.background.subtle.warning,
      DropdownLookState.positive => color.background.subtle.positive,
      _ => color.background.control.inputOutlined,
    };
  }

  static Color? _tint(StratumTheme tokens, DropdownLookState state) {
    final secondary = tokens.color.button.secondary;
    return switch (state) {
      DropdownLookState.hovered => secondary.hover,
      DropdownLookState.focused => secondary.active,
      _ => null,
    };
  }

  static Color _borderColor(
    StratumTheme tokens, {
    required bool isShaded,
    required DropdownLookState state,
  }) {
    final border = tokens.color.border;
    return switch (state) {
      DropdownLookState.negative => border.color.negative,
      DropdownLookState.warning => border.color.warning,
      DropdownLookState.positive => border.color.positive,
      _ when isShaded => border.control.shaded,
      DropdownLookState.hovered => border.defaults.hover,
      DropdownLookState.focused => border.defaults.active,
      _ => border.defaults.normal,
    };
  }

  /// The disabled ink, else the one of a picked or an empty field. Under a
  /// disabled ancestor that already fades the field, the ancestor's fade is
  /// the only disabled look.
  static Color _ink(
    BuildContext context,
    StratumTheme tokens, {
    required DropdownLookState state,
    required bool isFilled,
  }) {
    final colors = tokens.color.text.defaults;
    if (state == DropdownLookState.disabled &&
        !StratumDisabled.fadesOf(context)) {
      return colors.tertiary;
    }
    return isFilled ? colors.primary : colors.secondary;
  }

  /// The space before the value: the design's spacer of the icon slot, which
  /// the icon follows, and else the whole slot, spacer and the space the icon
  /// leaves after it.
  static double _leadingSpace(
    WidgetSize size,
    StratumDropdownMetrics metrics, {
    required bool hasIcon,
  }) {
    final spacer = switch (size) {
      <= WidgetSize.small => _smallLeadingSpacer,
      WidgetSize.medium => _mediumLeadingSpacer,
      _ => _largeLeadingSpacer,
    };
    return hasIcon ? spacer : spacer + metrics.iconEndPadding;
  }

  static EdgeInsetsDirectional _padding(
    BuildContext context,
    StratumDropdownMetrics metrics,
    double boxHeight, {
    required double leadingSpace,
  }) {
    final line = metrics.textStyle
        .copyWith(textScalerOverride: TextScaler.noScaling)
        .build(context);
    final room =
        (min(boxHeight, metrics.height) - line.fontSize! * line.height!) / 2;
    return EdgeInsetsDirectional.only(
      start: leadingSpace,
      end: metrics.endPadding,
      top: max(0, room),
      bottom: max(0, room),
    );
  }
}
