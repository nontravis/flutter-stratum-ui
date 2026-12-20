import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// The state a tag dropdown field's box draws.
@internal
enum TagDropdownLookState {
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

/// The side of the loading spinner a large tag dropdown draws, which Figma
/// sets larger than the field metrics' spinner.
const double _largeSpinnerSize = 24;

/// What a tag dropdown field's box draws for one style, size, and state.
@internal
final class TagDropdownLook {
  const new({
    required this.fill,
    required this.border,
    required this.contentPadding,
    required this.tagGap,
    required this.wrapGap,
    required this.radius,
    required this.placeholderStyle,
    required this.tagSize,
    required this.itemSize,
    required this.partOpacity,
    required this.spinnerSize,
    required this.spinnerEndPadding,
    required this.requiredMarkEndPadding,
    required this.endPadding,
  });

  /// Reads each value from the theme's tokens: the fill and border of the
  /// style's state row, and the size's padding, gap, radius, and text.
  static TagDropdownLook resolve(
    BuildContext context, {
    required StratumFieldStyle style,
    required WidgetSize size,
    required TagDropdownLookState state,
  }) {
    final tokens = StratumTheme.of(context);
    final metrics = StratumDropdownMetrics.of(size);
    final isShaded = style == StratumFieldStyle.shaded;
    final isLarge = size > WidgetSize.medium;
    return TagDropdownLook(
      fill: _fill(tokens, isShaded: isShaded, state: state),
      border: BorderSide(
        color: _borderColor(tokens, isShaded: isShaded, state: state),
        width: tokens.border.md,
      ),
      contentPadding: EdgeInsetsDirectional.symmetric(
        vertical: isLarge ? tokens.space.sm : tokens.space.xs2,
      ),
      tagGap: isLarge ? tokens.space.xs2 : tokens.space.xs3,
      wrapGap: size <= WidgetSize.small ? tokens.space.xs4 : tokens.space.xs3,
      radius: BorderRadius.circular(
        size <= WidgetSize.small ? tokens.radius.sm : tokens.radius.md,
      ),
      placeholderStyle: metrics.textStyle
          .build(context)
          .copyWith(color: _ink(context, tokens, state: state)),
      tagSize: size <= WidgetSize.small ? WidgetSize.small : WidgetSize.medium,
      itemSize: size,
      partOpacity: state == TagDropdownLookState.disabled
          ? StratumThemeApplication.of(context).opacity.disabled
          : 1,
      spinnerSize: isLarge ? _largeSpinnerSize : metrics.spinnerSize,
      spinnerEndPadding: switch (size) {
        WidgetSize.large => tokens.space.xs2,
        WidgetSize.medium => tokens.space.xs4,
        _ => tokens.space.xs5,
      },
      requiredMarkEndPadding: tokens.space.xs2,
      endPadding: switch (size) {
        WidgetSize.large => tokens.space.xs2,
        WidgetSize.medium => tokens.space.xs3,
        _ => tokens.space.xs5,
      },
    );
  }

  /// The box fill.
  final Color fill;

  /// The box border.
  final BorderSide border;

  /// The space above and below the tags and the placeholder.
  final EdgeInsetsDirectional contentPadding;

  /// The space between two tags.
  final double tagGap;

  /// The space between two rows of wrapped tags.
  final double wrapGap;

  /// The corner radius of the box.
  final BorderRadius radius;

  /// The text style of the placeholder and the required mark, color
  /// included.
  final TextStyle placeholderStyle;

  /// The step the tags draw at.
  final WidgetSize tagSize;

  /// The step the left and right items draw at.
  final WidgetSize itemSize;

  /// The opacity of the tags, the caret, the loading arc, and the shortcut
  /// keys; the field applies it only where no disabled component above
  /// already fades it.
  final double partOpacity;

  /// The side of the loading arc.
  final double spinnerSize;

  /// The space between the loading arc and what follows it.
  final double spinnerEndPadding;

  /// The space between the required mark and what follows it.
  final double requiredMarkEndPadding;

  /// The space between the caret and the box's end edge.
  final double endPadding;

  static Color _fill(
    StratumTheme tokens, {
    required bool isShaded,
    required TagDropdownLookState state,
  }) {
    final control = tokens.color.background.control;
    final subtle = tokens.color.background.subtle;
    return switch (state) {
      TagDropdownLookState.disabled => control.inputDisabled,
      _ when isShaded => control.inputShaded,
      TagDropdownLookState.negative => subtle.negative,
      TagDropdownLookState.warning => subtle.warning,
      TagDropdownLookState.positive => subtle.positive,
      _ => control.inputOutlined,
    };
  }

  static Color _borderColor(
    StratumTheme tokens, {
    required bool isShaded,
    required TagDropdownLookState state,
  }) {
    final border = tokens.color.border;
    final rest = isShaded ? border.control.shaded : border.defaults.normal;
    return switch (state) {
      TagDropdownLookState.negative => border.color.negative,
      TagDropdownLookState.warning => border.color.warning,
      TagDropdownLookState.positive => border.color.positive,
      TagDropdownLookState.hovered => border.defaults.hover,
      TagDropdownLookState.focused => border.defaults.active,
      _ => rest,
    };
  }

  /// The disabled ink, else the secondary one. Under a disabled ancestor that
  /// already fades the field, the ancestor's fade is the only disabled look.
  static Color _ink(
    BuildContext context,
    StratumTheme tokens, {
    required TagDropdownLookState state,
  }) {
    final colors = tokens.color.text.defaults;
    if (state == TagDropdownLookState.disabled &&
        !StratumDisabled.fadesOf(context)) {
      return colors.tertiary;
    }
    return colors.secondary;
  }
}
