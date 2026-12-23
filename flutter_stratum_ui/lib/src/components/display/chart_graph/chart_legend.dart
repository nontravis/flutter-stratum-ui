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
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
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

  static const double _dotSide = 8;

  /// The corner radius of the swatch in px; Figma draws the legend mark as
  /// a rounded square, which no theme radius step matches.
  static const double _swatchRadius = 3;
  static const double _loadingTextWidth = 42;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final box = resolveStyle(
      context,
      WidgetStyle(
        padding: SpaceDirectional.insetSymmetric(
          horizontal: theme.space.xs4,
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
      gap: theme.space.xs4,
      children: loading
          ? _loadingParts
          : [
              _swatch(context, theme),
              Flexible(child: _text(context, label, primary: true)),
              if (value != null)
                Flexible(child: _text(context, value, primary: false)),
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

  /// The 8 px rounded square in the series color, out of the semantics tree.
  Widget _swatch(BuildContext context, StratumTheme theme) => ExcludeSemantics(
    child: ContainerLayout(
      key: const ValueKey('chart-legend-swatch'),
      style: WidgetStyle(
        width: _dotSide,
        height: _dotSide,
        backgroundColor: chartColorOf(context, color ?? ColorEnum.brand),
        borderRadius: BorderRadius.circular(_swatchRadius),
      ),
    ),
  );

  Widget _text(BuildContext context, String text, {required bool primary}) {
    final colors = StratumTheme.of(context).color.text.defaults;
    return Text(
      text,
      style: StratumTextStyle.body.s12.regular
          .color(primary ? colors.primary : colors.secondary)
          .build(context),
    );
  }

  /// The skeleton form Figma draws: a square where the dot sits and a text
  /// bar where the label sits.
  static const List<Widget> _loadingParts = [
    StratumSquareSkeleton(dimension: _dotSide),
    SizedBox(
      width: _loadingTextWidth,
      child: StratumTextSkeleton(
        fontSize: FontSize.s12,
        length: StratumTextSkeletonLength.full,
      ),
    ),
  ];
}
