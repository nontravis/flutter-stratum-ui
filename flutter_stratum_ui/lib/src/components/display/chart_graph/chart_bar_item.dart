import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_width.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// Draws one vertical bar filled to a percent of its track, rounded at the
/// free end.
///
/// Also called: Chart Bar, Single Bar.
///
/// The bar grows from the bottom to [percent] of the item's height, in
/// [color]. [showBackground] draws the gray track behind it, [selected] draws
/// the selected look, and [loading] draws the bar as a shimmer at its percent.
/// Figma's hovered look is not drawn, since a chart takes no hover.
///
/// The item is 12 px wide, or [customWidth] from 12 to 40 px; a parent's tight
/// width wins over both.
///
/// ## Use when
///
/// - Showing one share from 0 to 100 percent as a bar beside other bars of
///   the same scale
///
/// ## Don't use when
///
/// - The values split one whole into parts; use the pie chart instead
/// - The reader follows change over a sequence; use the line chart instead
///
/// ## Accessibility
///
/// - Reads as one image whose value is its percent, such as "40%", formatted
///   for the locale; reads "Loading" instead while [loading]
/// - Reads as selected while [selected]
/// - Takes no focus, no tap, and no hover
/// - Holds the shimmer still while reduced motion is on
class StratumChartBarItem extends StratumStatelessWidget {
  const new({
    super.key,
    required this.percent,
    this.showBackground = true,
    this.selected = false,
    super.color = ColorEnum.brand,
    super.customWidth,
    super.loading,
    this.customStyle,
  }) : assert(
         percent >= 0 && percent <= 100,
         'StratumChartBarItem.percent must lie from 0 to 100.',
       ),
       assert(
         customWidth == null ||
             (customWidth >= minChartBarWidth &&
                 customWidth <= maxChartBarWidth),
         'StratumChartBarItem.customWidth must lie from 12 to 40.',
       );

  /// The share of the track the bar fills, from 0 to 100.
  final int percent;

  /// Whether the gray track shows behind the bar.
  final bool showBackground;

  /// Whether the item draws the selected look and reads as selected.
  final bool selected;

  /// The item's own style over the theme's, field by field; the bar fills
  /// [percent] of its height.
  final WidgetStyle? customStyle;

  static const double _height = 100;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final box = resolveStyle(
      context,
      WidgetStyle(
        width:
            customWidth?.clamp(minChartBarWidth, maxChartBarWidth) ??
            minChartBarWidth,
        height: _height,
        backgroundColor: selected ? theme.color.state.press : null,
        clipBehavior: Clip.hardEdge,
      ),
      customStyle,
    );
    final topRadius = Radius.circular(theme.radius.xs);
    return Semantics(
      container: true,
      image: true,
      label: loading ? builtInLabelsOf(context).loadingLabel : null,
      value: loading ? null : _percentText(context),
      selected: selected ? true : null,
      excludeSemantics: true,
      child: StackLayout(
        style: box,
        fit: StackFit.expand,
        children: [
          if (showBackground)
            Positioned.fill(
              child: ContainerLayout(
                style: WidgetStyle(
                  backgroundColor: theme.color.background.control.progress,
                  borderRadius: BorderRadius.vertical(top: topRadius),
                ),
              ),
            ),
          if (percent > 0)
            Positioned.fill(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  widthFactor: 1,
                  heightFactor: percent / 100,
                  child: loading
                      ? _Shimmer(topRadius: topRadius)
                      : ContainerLayout(
                          style: WidgetStyle(
                            backgroundColor: chartColorOf(
                              context,
                              color ?? ColorEnum.brand,
                            ),
                            borderRadius: BorderRadius.vertical(top: topRadius),
                          ),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _percentText(BuildContext context) =>
      NumberFormat.percentPattern(builtInLocaleOf(context).toLanguageTag())
          .format(percent / 100);
}

/// The shimmer bar: a skeleton rounded at its free end only, which the shape
/// rounds on every corner, so it draws one radius taller than the bar and
/// the bar's own bounds cut the rounded bottom off.
class _Shimmer extends StatelessWidget {
  const new({required this.topRadius});

  final Radius topRadius;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: 0,
        maxHeight: constraints.maxHeight + topRadius.y,
        child: SkeletonShape(
          radius: topRadius.x,
          height: constraints.maxHeight + topRadius.y,
        ),
      ),
    ),
  );
}
