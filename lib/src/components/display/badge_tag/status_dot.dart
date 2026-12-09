import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_dot/stratum_status_dot_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows the smallest presence signal: a plain dot with no visible text, for
/// spots too tight for text.
///
/// Also called: Presence Indicator. It names its status in [semanticsLabel];
/// [StratumStatusDot.decorative] drops the name for a dot whose nearby words
/// already say what it means, such as the dot inside the status indicator.
///
/// [color] picks the hue and takes the theme's icon color of it. Figma draws
/// the dot at one side whatever [size] is. [customSize] sets the side itself.
///
/// ## Use when
///
/// - Showing presence beside a name in a dense list where a label would not
///   fit
///
/// ## Don't use when
///
/// - The signal rings an avatar; use the avatar status ring instead
/// - The dot must be understood on its own; use the status indicator instead
/// - The value is a count; use the counter instead
///
/// ## Accessibility
///
/// - Reads [semanticsLabel], such as "Online", as one node; an empty label
///   stops a debug build
/// - Adds no node for [StratumStatusDot.decorative]; use it only beside text
///   that names the status: color alone never carries the meaning
/// - Takes no focus and no tap
class StratumStatusDot extends StratumStatelessWidget {
  const new({
    super.key,
    required String this.semanticsLabel,
    super.color = ColorEnum.brand,
    super.size,
    this.customSize,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticsLabel != '',
         'StratumStatusDot.semanticsLabel must not be empty; use '
         'StratumStatusDot.decorative for a dot with no name.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// Places a dot that adds nothing a screen reader needs, such as one beside
  /// text that already names its status; screen readers skip it.
  const new decorative({
    super.key,
    super.color = ColorEnum.brand,
    super.size,
    this.customSize,
    this.customStyle,
    this.metrics,
  }) : semanticsLabel = null,
       super(customWidth: customSize, customHeight: customSize);

  /// The side in logical px of both axes; null draws the step.
  final double? customSize;

  /// What a screen reader reads, such as "Online"; null only for a
  /// [StratumStatusDot.decorative] dot, which adds no node.
  final String? semanticsLabel;

  /// The dot's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  /// The side this dot draws in place of the step's; null draws the step. A
  /// custom size sets the box, and [customStyle] wins over both.
  final StratumStatusDotMetrics? metrics;

  /// The one step Figma draws for the dot.
  static const List<WidgetSize> _steps = [WidgetSize.medium];

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final fit = resolveBoxSize(
      context,
      boxOf: (step) => StratumStatusDotMetrics.of(step).side,
      steps: _steps,
      bounds: customStyle,
      square: true,
    );
    final side =
        fit.height ?? (metrics ?? StratumStatusDotMetrics.of(fit.step)).side;
    final fill = theme.color.icon.color[color ?? ColorEnum.brand]!;
    final box = WidgetStyle(
      width: side,
      height: side,
      backgroundColor: fill,
      borderRadius: BorderRadius.circular(theme.radius.full),
    );
    final dot = ContainerLayout(style: resolveStyle(context, box, customStyle));
    final label = semanticsLabel;
    if (label == null) return ExcludeSemantics(child: dot);
    return Semantics(label: label, excludeSemantics: true, child: dot);
  }
}
