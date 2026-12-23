import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_dot/stratum_status_dot_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_dot_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_status_indicator_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_indicator/stratum_status_indicator_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_style_of.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Pairs a status dot with a short text label, so the status reads clearly
/// without relying on color.
///
/// Also called: Status Pill. Hugs its content at the theme's default size.
/// [color] picks the dot's hue and [dotPosition] its side of the label. A
/// [label] that does not fit ends in an ellipsis on one line at the unscaled
/// text size and wraps onto more lines once the platform enlarges text; a
/// [maxLines] limit and its ellipsis hold at every text scale. [customHeight]
/// sets the least height; the label and dot keep the largest step that fits it.
/// [customWidth] sets the width, wrapping the label inside it.
///
/// ## Use when
///
/// - A status stands alone, such as in a settings panel, a detail view, or an
///   empty screen, with no nearby text naming it
///
/// ## Don't use when
///
/// - The signal rings an avatar; use the avatar status ring instead
/// - Nearby text already names the status; use the status dot instead
///
/// ## Accessibility
///
/// - Reads the [label]; the dot is decorative and hidden from the screen
///   reader, so the status is not read twice
/// - Give each status its own word, even when two statuses share a hue: color
///   never carries the meaning alone
/// - Takes no focus and no tap
class StratumStatusIndicator extends StratumStatelessWidget {
  const new({
    super.key,
    required this.label,
    this.dotPosition = StratumDotPosition.start,
    this.maxLines,
    this.variant = StratumStatusIndicatorVariant.outline,
    super.color = ColorEnum.green,
    super.size,
    super.customWidth,
    super.customHeight,
    this.customStyle,
    this.metrics,
    this.statusDotMetrics,
  }) : assert(label != '', 'StratumStatusIndicator.label must not be empty.');

  /// The status in one or two words of sentence case, such as "Online".
  final String label;

  /// The look: a bordered pill or no box at all.
  final StratumStatusIndicatorVariant variant;

  /// The side of the [label] the dot sits on.
  final StratumDotPosition dotPosition;

  /// The label's line limit, with an ellipsis; null follows the text scale.
  final int? maxLines;

  /// The indicator's own style over the theme's, field by field.
  ///
  /// Its `iconColor` does not apply: the dot takes its hue from [color].
  final StratumChipStyle? customStyle;

  /// The lengths this indicator draws in place of its step's; null draws the
  /// step. A custom width or height sets the box and `metrics` the rest, and
  /// [customStyle] wins over both.
  final StratumStatusIndicatorMetrics? metrics;

  /// The side of this indicator's dot and of its dot slot in place of the
  /// step's; null draws the step.
  final StratumStatusDotMetrics? statusDotMetrics;

  /// The steps Figma draws for the indicator, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumStatusIndicatorMetrics.of(step).height,
      steps: _steps,
      bounds: customStyle?.box,
    );
    final size = fit.step;
    final step = metrics ?? StratumStatusIndicatorMetrics.of(size);
    final dotMetrics = statusDotMetrics ?? StratumStatusDotMetrics.of(size);
    final custom = chipStyleOf(
      context,
      this,
      StratumStatusIndicator,
      customStyle,
    );
    final colors = theme.color;
    final outline = variant == StratumStatusIndicatorVariant.outline;
    final dot = StratumStatusDot.decorative(
      color: color,
      size: size,
      metrics: dotMetrics,
    );
    final atStart = dotPosition == StratumDotPosition.start;
    return ChipRow(
      size: size,
      label: label,
      labelStyle: _labelStyleOf(size),
      labelColor: colors.text.defaults.primary,
      leading: atStart ? dot : null,
      trailing: atStart ? null : dot,
      maxLines: maxLines,
      gap: _gapOf(theme, size),
      slotsWidth: dotMetrics.side,
      customWidth: fit.width,
      customHeight: fit.height,
      box: WidgetStyle(
        height: step.height,
        padding: SpaceDirectional.insetSymmetric(
          horizontal: _paddingXOf(theme, size),
          vertical: _paddingYOf(theme, size),
        ),
        backgroundColor: outline ? colors.background.control.input : null,
        border: outline
            ? Border.all(
                color: colors.border.defaults.normal,
                width: theme.border.sm,
              )
            : null,
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      customStyle: custom,
    );
  }

  /// The side padding of [size]: the theme's `space.4xs` at the small step,
  /// `space.2xs` at medium, and `space.sm` at large.
  double _paddingXOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => theme.space.xs4,
    WidgetSize.medium => theme.space.xs2,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.sm,
  };

  /// The top and bottom padding of [size]: the theme's `space.4xs` at the
  /// large step, none at the others.
  double _paddingYOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => 0,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.xs4,
  };

  /// The space between the dot and the label of [size]: the theme's
  /// `space.4xs` at the small step, `space.3xs` at medium, and `space.2xs` at
  /// large.
  double _gapOf(StratumTheme theme, WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => theme.space.xs4,
    WidgetSize.medium => theme.space.xs3,
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => theme.space.xs2,
  };

  /// The text style Figma binds: the 12 px body, medium, at the small step;
  /// the 14 px body, regular, at the others.
  StratumTextStyle _labelStyleOf(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small => StratumTextStyle.body.s12.medium,
    WidgetSize.medium ||
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => StratumTextStyle.body.s14.regular,
  };
}
