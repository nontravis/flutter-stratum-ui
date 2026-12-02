import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/chip_style_of.dart';
import 'package:flutter_stratum_ui/src/src.dart';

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
    this.variant = StratumStatusIndicatorVariant.outline,
    super.color = ColorEnum.green,
    this.dotPosition = StratumDotPosition.start,
    super.size,
    super.customWidth,
    super.customHeight,
    this.maxLines,
    this.customStyle,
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

  /// The steps the indicator ladder draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final ladder = theme.component.statusIndicator;
    final fit = resolveBoxSize(
      context,
      boxOf: ladder.height,
      steps: _steps,
      bounds: customStyle?.box,
    );
    final size = fit.step;
    final custom = chipStyleOf(
      context,
      this,
      StratumStatusIndicator,
      customStyle,
    );
    final colors = theme.color;
    final outline = variant == StratumStatusIndicatorVariant.outline;
    final dot = StratumStatusDot.decorative(color: color, size: size);
    final atStart = dotPosition == StratumDotPosition.start;
    return ChipRow(
      size: size,
      label: label,
      labelStyle: _labelStyleOf(ladder.labelSize(size), size),
      labelColor: colors.text.defaults.primary,
      leading: atStart ? dot : null,
      trailing: atStart ? null : dot,
      maxLines: maxLines,
      gap: ladder.gap(size),
      slotsWidth: theme.component.statusDot.side(size),
      customWidth: fit.width,
      customHeight: fit.height,
      box: WidgetStyle(
        height: ladder.height(size),
        padding: SpaceDirectional.insetSymmetric(
          horizontal: ladder.paddingX(size),
          vertical: ladder.paddingY(size),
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

  /// The text style Figma binds: regular, and medium on the small size.
  StratumTextStyle _labelStyleOf(double fontSize, WidgetSize size) {
    final style = StratumTextStyle.body.size(fontSize);
    return size == WidgetSize.small ? style.medium : style.regular;
  }
}
