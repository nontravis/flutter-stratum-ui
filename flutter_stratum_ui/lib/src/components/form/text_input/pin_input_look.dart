import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/pin_input/stratum_pin_input_custom_style.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The state one cell of a code field draws.
@internal
enum PinCellState {
  /// At rest.
  normal,

  /// A pointer is over the row.
  hovered,

  /// The cell holds the caret.
  focused,
}

/// The fill, border, and radius one cell of a code field draws.
@internal
final class PinCellLook {
  const new({
    required this.fill,
    required this.borderColor,
    required this.borderWidth,
    required this.borderAlign,
    required this.radius,
  });

  /// Reads each value from the theme's tokens, with the colors and border
  /// placement of an outline or shaded field box; a color [customStyle] sets
  /// replaces the themed one in every state.
  static PinCellLook resolve(
    BuildContext context, {
    required StratumFieldStyle style,
    required PinCellState state,
    required bool isNegative,
    StratumPinInputCustomStyle? customStyle,
  }) {
    final theme = StratumTheme.of(context);
    final colors = theme.color;
    final isShaded = style == StratumFieldStyle.shaded;
    final restBorder = isShaded
        ? colors.border.control.shaded
        : colors.border.defaults.normal;
    final isShadedRest =
        isShaded && !isNegative && state == PinCellState.normal;
    return PinCellLook(
      fill:
          customStyle?.background ??
          (isShaded
              ? colors.background.control.inputShaded
              : isNegative
              ? colors.background.subtle.negative
              : colors.background.control.inputOutlined),
      borderColor:
          customStyle?.borderColor ??
          (isNegative
              ? colors.border.color.negative
              : switch (state) {
                  PinCellState.focused => colors.border.defaults.active,
                  PinCellState.hovered => colors.border.defaults.hover,
                  PinCellState.normal => restBorder,
                }),
      borderWidth: theme.border.md,
      borderAlign: isShadedRest
          ? BorderSide.strokeAlignInside
          : BorderSide.strokeAlignOutside,
      radius: BorderRadius.circular(theme.radius.md),
    );
  }

  /// The box fill.
  final Color fill;

  /// The border color.
  final Color borderColor;

  /// The border width.
  final double borderWidth;

  /// Where the border sits on the box's edge, a `BorderSide.strokeAlign`
  /// value.
  final double borderAlign;

  /// The corner radius.
  final BorderRadius radius;
}
