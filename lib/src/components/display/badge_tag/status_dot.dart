import 'package:flutter_stratum_ui/src/src.dart';

/// Shows the smallest presence signal: a plain dot with no visible text, for
/// spots too tight for text.
///
/// Also called: Presence Indicator. It names its status in [semanticsLabel];
/// [StratumStatusDot.decorative] drops the name for a dot whose nearby words
/// already say what it means, such as the dot inside the status indicator.
///
/// [color] picks the hue and takes the theme's icon color of it. The theme
/// gives the dot one side whatever [size] is, so [size] only matters to a
/// theme whose dot ladder has more than one step. [customSize] sets the side
/// itself.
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
    super.color = ColorEnum.brand,
    super.size,
    this.customSize,
    required String this.semanticsLabel,
    this.customStyle,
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
  }) : semanticsLabel = null,
       super(customWidth: customSize, customHeight: customSize);

  /// The side in logical px of both axes; null draws the step.
  final double? customSize;

  /// What a screen reader reads, such as "Online"; null only for a
  /// [StratumStatusDot.decorative] dot, which adds no node.
  final String? semanticsLabel;

  /// The dot's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  /// The one step the dot's theme ladder draws.
  static const List<WidgetSize> _steps = [WidgetSize.medium];

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final ladder = theme.component.statusDot.side;
    final fit = resolveBoxSize(
      context,
      boxOf: ladder,
      steps: _steps,
      bounds: customStyle,
      square: true,
    );
    final side = fit.height ?? ladder(fit.step);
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
