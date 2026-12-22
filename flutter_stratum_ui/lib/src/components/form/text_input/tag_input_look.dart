import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tag_input/stratum_tag_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The state a tag input field's box draws.
@internal
enum TagInputLookState {
  /// At rest.
  normal,

  /// Disabled.
  disabled,

  /// A pointer is over the box.
  hovered,

  /// The box holds focus.
  focused,

  /// The field shows an error message.
  negative,

  /// The field shows a warning message.
  warning,

  /// The field shows a success message.
  positive,
}

/// What a tag input field's box draws for one style, size, state, and fill,
/// at its one-row height.
@internal
final class TagInputLook {
  const new({
    required this.fill,
    required this.border,
    required this.radius,
    required this.inputPadding,
    required this.tagGap,
    required this.rowGap,
    required this.textStyle,
    required this.placeholderStyle,
    required this.tagSize,
    required this.itemSize,
    required this.partOpacity,
    required this.spinnerSize,
    required this.spinnerPadding,
    required this.requiredMarkPadding,
    required this.shortcutPadding,
    required this.minInputWidth,
  });

  /// Reads each value from the theme's tokens: the fill and border of the
  /// style's state row, and the size's padding, gaps, radius, and text.
  ///
  /// [isFilled] is whether the field holds a tag or typed text.
  static TagInputLook resolve(
    BuildContext context, {
    required StratumFieldStyle style,
    required WidgetSize size,
    required TagInputLookState state,
    required bool isFilled,
  }) {
    final tokens = StratumTheme.of(context);
    final isShaded = style == StratumFieldStyle.shaded;
    final step = _stepOf(size);
    final metrics = StratumTagInputMetrics.of(step);
    final type = _typeOf(step, isFilled: isFilled).build(context);
    final ink = tokens.color.text.defaults;
    final isDisabled = state == TagInputLookState.disabled;
    final fadesItself = isDisabled && !StratumDisabled.fadesOf(context);
    return TagInputLook(
      fill: _fill(tokens, isShaded: isShaded, state: state),
      border: BorderSide(
        color: _borderColor(tokens, isShaded: isShaded, state: state),
        width: tokens.border.md,
      ),
      radius: BorderRadius.circular(
        step == WidgetSize.small ? tokens.radius.sm : tokens.radius.md,
      ),
      inputPadding: switch (step) {
        WidgetSize.large => EdgeInsetsDirectional.only(
          top: tokens.space.sm,
          end: tokens.space.sm,
          bottom: tokens.space.sm,
        ),
        WidgetSize.medium => EdgeInsetsDirectional.only(
          top: tokens.space.xs2,
          end: tokens.space.xs,
          bottom: tokens.space.xs2,
        ),
        _ => EdgeInsetsDirectional.only(
          top: tokens.space.xs2,
          end: tokens.space.xs2,
          bottom: tokens.space.xs2,
        ),
      },
      tagGap: step == WidgetSize.large ? tokens.space.xs2 : tokens.space.xs3,
      rowGap: step == WidgetSize.small ? tokens.space.xs2 : tokens.space.xs3,
      textStyle: type.copyWith(color: fadesItself ? ink.tertiary : ink.primary),
      placeholderStyle: type.copyWith(
        color: fadesItself ? ink.tertiary : ink.secondary,
      ),
      tagSize: step == WidgetSize.small ? WidgetSize.small : WidgetSize.medium,
      itemSize: step,
      partOpacity: isDisabled
          ? StratumThemeApplication.of(context).opacity.disabled
          : 1,
      spinnerSize: StratumTextInputMetrics.of(step).spinnerSize,
      spinnerPadding: EdgeInsetsDirectional.only(
        top: metrics.spinnerInset,
        end: _endSpace(tokens, step),
        bottom: metrics.spinnerInset,
      ),
      requiredMarkPadding: EdgeInsetsDirectional.only(
        end: _endSpace(tokens, step),
      ),
      shortcutPadding: EdgeInsetsDirectional.only(end: _endSpace(tokens, step)),
      minInputWidth: isFilled ? metrics.inputWidth : metrics.emptyInputWidth,
    );
  }

  /// The box fill.
  final Color fill;

  /// The box border.
  final BorderSide border;

  /// The corner radius of the box.
  final BorderRadius radius;

  /// The space between the box edge and the tags and typed text, at the
  /// start, the end, above, and below; the start is 0, since the left item or
  /// the box's own padding sits there.
  final EdgeInsetsDirectional inputPadding;

  /// The space between two items of a row.
  final double tagGap;

  /// The space between two rows.
  final double rowGap;

  /// The typed text's style, color included.
  final TextStyle textStyle;

  /// The placeholder's style, color included.
  final TextStyle placeholderStyle;

  /// The step the tags draw at.
  final WidgetSize tagSize;

  /// The step the left and right items draw at.
  final WidgetSize itemSize;

  /// The opacity of the box's parts; 1 unless the field is disabled.
  final double partOpacity;

  /// The side of the loading arc.
  final double spinnerSize;

  /// The space around the loading arc.
  final EdgeInsetsDirectional spinnerPadding;

  /// The space between the required mark and what follows it.
  final EdgeInsetsDirectional requiredMarkPadding;

  /// The space between the shortcut keys and what follows them.
  final EdgeInsetsDirectional shortcutPadding;

  /// The least width of the typed text's cell.
  final double minInputWidth;

  /// The drawn step nearest [size].
  static WidgetSize _stepOf(WidgetSize size) {
    if (size <= WidgetSize.small) return WidgetSize.small;
    if (size >= WidgetSize.large) return WidgetSize.large;
    return WidgetSize.medium;
  }

  static StratumTextStyle _typeOf(WidgetSize step, {required bool isFilled}) =>
      switch (step) {
        WidgetSize.large =>
          isFilled
              ? StratumTextStyle.body.s14.regular
              : StratumTextStyle.body.s16.regular,
        WidgetSize.medium => StratumTextStyle.body.s14.regular,
        _ => StratumTextStyle.body.s12.regular,
      };

  static double _endSpace(StratumTheme tokens, WidgetSize step) =>
      switch (step) {
        WidgetSize.large => tokens.space.sm,
        WidgetSize.medium => tokens.space.xs,
        _ => tokens.space.xs2,
      };

  static Color _fill(
    StratumTheme tokens, {
    required bool isShaded,
    required TagInputLookState state,
  }) {
    final control = tokens.color.background.control;
    final subtle = tokens.color.background.subtle;
    return switch (state) {
      TagInputLookState.disabled => control.inputDisabled,
      _ when isShaded => control.inputShaded,
      TagInputLookState.negative => subtle.negative,
      TagInputLookState.warning => subtle.warning,
      TagInputLookState.positive => subtle.positive,
      _ => control.inputOutlined,
    };
  }

  static Color _borderColor(
    StratumTheme tokens, {
    required bool isShaded,
    required TagInputLookState state,
  }) {
    final border = tokens.color.border;
    final rest = isShaded ? border.control.shaded : border.defaults.normal;
    return switch (state) {
      TagInputLookState.negative => border.color.negative,
      TagInputLookState.warning => border.color.warning,
      TagInputLookState.positive => border.color.positive,
      TagInputLookState.hovered => border.defaults.hover,
      TagInputLookState.focused => border.defaults.active,
      _ => rest,
    };
  }
}
