import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Names one series, category, or threshold of a chart: a rounded square in
/// its color, its [label], and an optional [value].
///
/// Also called: Chart Key.
///
/// The mark takes the same [color] the chart draws the series in, so a legend
/// and its series never drift apart. [value] is text the caller formats, such
/// as "30%" or "1,240". [loading] draws the dot and the text as one shimmer.
/// Place one legend per series beside the chart, in the series order; the
/// legend hugs its content, and a long text wraps once the parent's width ends.
///
/// [size] picks one of two steps: [WidgetSize.small], also taken for null,
/// draws an 8 px dot and 12 px text, and [WidgetSize.medium] a 12 px dot and
/// 14 px text. Any other size takes the nearer step. The theme's default
/// widget size does not apply. A [customHeight] of 24 px or more picks the
/// medium step, and [customWidth] and [customHeight] set the legend's box.
///
/// ## Use when
///
/// - A chart has several series or categories the reader must tell apart
/// - One color repeats across a dashboard and needs one explicit key
///
/// ## Don't use when
///
/// - Every series is labeled directly on the chart
/// - A status stands alone; use the status indicator instead
///
/// ## Accessibility
///
/// - Reads as one node, the [label] then the [value]; the dot adds none, so
///   the color never carries the meaning alone
/// - Reads "Loading" instead while [loading]
/// - Takes no focus and no tap
/// - Holds the shimmer still while reduced motion is on
class StratumChartLegend extends StratumStatelessWidget {
  const new({
    super.key,
    required this.label,
    this.value,
    super.color = ColorEnum.brand,
    super.size,
    super.customWidth,
    super.customHeight,
    super.loading,
    this.customStyle,
  }) : assert(label != '', 'StratumChartLegend.label must not be empty.');

  /// The series name in short terms from the data, such as "Orders".
  final String label;

  /// The series value or share in the chart's unit, such as "30%"; null
  /// shows none, and a blank text counts as none.
  final String? value;

  /// The legend's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  /// The heights Figma draws, which pick the step of a custom height.
  static const double _smallHeight = 16;
  static const double _mediumHeight = 24;
  static const double _smallDotSide = 8;
  static const double _mediumDotSide = 12;

  /// The corner radius of the small swatch in px; Figma draws the legend
  /// mark as a rounded square, which no theme radius step matches.
  static const double _smallSwatchRadius = 3;

  /// The corner radius of the loading square at both steps, in px.
  static const double _loadingSquareRadius = 3;
  static const double _smallLoadingTextWidth = 42;
  static const double _mediumLoadingTextWidth = 48;

  static const List<WidgetSize> _steps = [WidgetSize.small, WidgetSize.medium];

  /// A legend with no size stays small beside its chart, whatever the theme's
  /// default widget size is.
  @override
  WidgetSize resolveDefaultSize(BuildContext context) =>
      size ?? WidgetSize.small;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => step == WidgetSize.medium ? _mediumHeight : _smallHeight,
      steps: _steps,
      bounds: customStyle,
    );
    final isMedium = fit.step.index >= WidgetSize.medium.index;
    final dotSide = isMedium ? _mediumDotSide : _smallDotSide;
    final spacing = isMedium ? theme.space.xs3 : theme.space.xs4;
    final box = resolveStyle(
      context,
      WidgetStyle(
        width: fit.width,
        height: fit.height,
        padding: SpaceDirectional.insetSymmetric(
          horizontal: spacing,
          vertical: 0,
        ),
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      customStyle,
    );
    final value = this.value?.trim().isEmpty ?? true ? null : this.value;
    final row = RowLayout(
      style: box,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: spacing,
      children: loading
          ? _loadingParts(isMedium: isMedium, dotSide: dotSide)
          : [
              _swatch(
                context,
                side: dotSide,
                radius: isMedium ? theme.radius.xs2 : _smallSwatchRadius,
              ),
              Flexible(
                child: _text(context, label, primary: true, isMedium: isMedium),
              ),
              if (value != null)
                Flexible(
                  child: _text(
                    context,
                    value,
                    primary: false,
                    isMedium: isMedium,
                  ),
                ),
            ],
    );
    return Semantics(
      container: true,
      label: loading ? builtInLabelsOf(context).loadingLabel : label,
      value: loading ? null : value,
      excludeSemantics: true,
      child: loading ? SkeletonZone(child: row) : row,
    );
  }

  /// The rounded square in the series color, out of the semantics tree.
  Widget _swatch(
    BuildContext context, {
    required double side,
    required double radius,
  }) => ExcludeSemantics(
    child: ContainerLayout(
      key: const ValueKey('chart-legend-swatch'),
      style: WidgetStyle(
        width: side,
        height: side,
        backgroundColor: chartColorOf(context, color ?? ColorEnum.brand),
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );

  Widget _text(
    BuildContext context,
    String text, {
    required bool primary,
    required bool isMedium,
  }) {
    final colors = StratumTheme.of(context).color.text.defaults;
    final style = isMedium
        ? StratumTextStyle.body.s14
        : StratumTextStyle.body.s12;
    return Text(
      text,
      style: style.regular
          .color(primary ? colors.primary : colors.secondary)
          .build(context),
    );
  }

  /// The skeleton form Figma draws: a square where the dot sits and a text
  /// bar where the label sits.
  List<Widget> _loadingParts({
    required bool isMedium,
    required double dotSide,
  }) => [
    SkeletonShape(
      radius: _loadingSquareRadius,
      width: dotSide,
      height: dotSide,
    ),
    SizedBox(
      width: isMedium ? _mediumLoadingTextWidth : _smallLoadingTextWidth,
      child: StratumTextSkeleton(
        fontSize: isMedium ? FontSize.s14 : FontSize.s12,
        length: StratumTextSkeletonLength.full,
      ),
    ),
  ];
}
