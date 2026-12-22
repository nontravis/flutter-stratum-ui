import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_background/stratum_select_background_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The fill of a selected surface in [color]: the press tone for
/// [ColorEnum.gray], the subtle brand fill for every other value.
///
/// Not exported: `utility/utility.dart` hides it.
Color selectBackgroundFill(StratumColorTokens colors, ColorEnum? color) =>
    color == ColorEnum.gray
    ? colors.state.press
    : colors.background.subtle.brand;

/// Paints a rounded surface behind [child] while [isSelected] is true and
/// nothing while false, as the chosen-item look of a row, tile, or segment.
///
/// The surface fades in and out over the theme's default motion, and
/// changes at once under reduced motion. It follows [child]'s size, adds no
/// Tab stop, binds no key, and marks [child] selected for screen readers
/// while [isSelected] is true. A fill change alone is color-only meaning:
/// the holding component adds a second cue, such as a check icon.
///
/// [color] takes [ColorEnum.brand] or [ColorEnum.gray]; null is brand, and
/// any other value fails an assertion in a debug build and draws brand in a
/// release build. The surface merges [child] into one semantics node, so wrap
/// one item, not a group of controls. [customStyle] merges over the surface's
/// look, so every field it sets wins. It forwards no other base parameter: the
/// holder owns disabled.
class StratumSelectBackground extends StratumStatefulWidget {
  const new({
    super.key,
    required this.isSelected,
    required this.child,
    this.style = StratumSelectBackgroundStyle.solid,
    super.color,
    super.themeMode,
    this.customStyle,
  });

  /// True paints the surface; false paints nothing.
  final bool isSelected;

  /// The content the surface sits behind.
  final Widget child;

  /// The border look of the surface.
  final StratumSelectBackgroundStyle style;

  /// The surface box's style, merged over the theme look.
  final WidgetStyle? customStyle;

  @override
  State<StratumSelectBackground> createState() =>
      _StratumSelectBackgroundState();
}

class _StratumSelectBackgroundState extends State<StratumSelectBackground> {
  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    assert(
      color == null || color == ColorEnum.brand || color == ColorEnum.gray,
      'StratumSelectBackground color takes brand or gray, got $color.',
    );
    final theme = context.getTheme(widget.themeMode);
    return MergeSemantics(
      child: Semantics(
        selected: widget.isSelected ? true : null,
        child: StackLayout(
          // The outline border paints outside the child's box.
          clipBehavior: Clip.none,
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: AnimatedOpacity(
                    opacity: widget.isSelected ? 1 : 0,
                    duration: _duration(context),
                    curve: Curves.easeInOutSine,
                    child: ContainerLayout(
                      style: _surfaceStyle(theme).merge(widget.customStyle),
                    ),
                  ),
                ),
              ),
            ),
            widget.child,
          ],
        ),
      ),
    );
  }

  /// The theme look of the surface in [StratumSelectBackground.style].
  WidgetStyle _surfaceStyle(StratumTheme theme) {
    final isOutline = widget.style == StratumSelectBackgroundStyle.outline;
    return WidgetStyle(
      backgroundColor: selectBackgroundFill(theme.color, widget.color),
      borderRadius: BorderRadius.circular(theme.radius.md),
      border: isOutline
          ? Border.all(
              color: theme.color.border.color.brand,
              strokeAlign: BorderSide.strokeAlignOutside,
            )
          : Border.all(color: theme.color.border.control.shaded),
    );
  }

  /// Zero under reduced motion, else the theme's default level.
  Duration _duration(BuildContext context) {
    if (context.reducesMotion) return Duration.zero;
    final animation =
        StratumThemeApplication.maybeOf(context)?.animation ??
        StratumAnimation.packageDefault;
    return durationOf(animation.defaultStyle);
  }
}
