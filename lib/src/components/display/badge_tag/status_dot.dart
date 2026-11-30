import 'package:flutter_stratum_ui/src/src.dart';

/// Shows the smallest presence signal: a plain dot with no label, for spots
/// too tight for text.
///
/// Also called: Presence Indicator. Nearby words must already say what it
/// means, or [semanticsLabel] must. It is also the dot inside the status
/// indicator.
///
/// [color] picks the hue and takes the theme's icon color of it. The theme
/// gives the dot one side whatever [size] is, so [size] only matters to a
/// theme whose dot ladder has more than one step.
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
/// - Hidden from the screen reader unless given [semanticsLabel], such as
///   "Online"
/// - Needs adjacent text or [semanticsLabel]: color alone never carries the
///   meaning
/// - Takes no focus and no tap
class StratumStatusDot extends StratumStatelessWidget {
  const new({
    super.key,
    super.color = ColorEnum.brand,
    super.size,
    this.semanticsLabel,
    this.customStyle,
  }) : assert(
         semanticsLabel != '',
         'A StratumStatusDot semanticsLabel must not be empty.',
       );

  /// What a screen reader reads, such as "Online"; null hides the dot from it.
  final String? semanticsLabel;

  /// The dot's own style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final side = theme.component.statusDot.side(resolveDefaultSize(context));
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
