import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// [size], or the large step when the platform is a touch one and [size] is
/// smaller, so a menu row keeps its touch height.
///
/// Internal: no barrel exports this file.
WidgetSize menuStepFor(WidgetSize size) {
  final isTouch =
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;
  return isTouch && size < WidgetSize.large ? WidgetSize.large : size;
}

/// The padding Figma draws around the rows of [step]: 8 at large, 6 at medium,
/// and 4 at small; the undrawn sizes take the nearest.
///
/// Internal: no barrel exports this file.
double menuSurfacePadding(StratumTheme theme, WidgetSize step) =>
    switch (step) {
      WidgetSize.extraTiny ||
      WidgetSize.tiny ||
      WidgetSize.small => theme.space.xs4,
      WidgetSize.medium => theme.space.xs3,
      WidgetSize.large ||
      WidgetSize.huge ||
      WidgetSize.extraHuge => theme.space.xs2,
    };

/// The padding of the Menu surface of [step]: [menuSurfacePadding] on every
/// side, its end grown to the room a macOS or Windows scrollbar takes.
///
/// Internal: no barrel exports this file.
EdgeInsetsDirectional menuSurfaceInsets(
  BuildContext context,
  StratumTheme theme,
  WidgetSize step,
) => clearOfScrollbar(
  context,
  EdgeInsetsDirectional.all(menuSurfacePadding(theme, step)),
);

/// The corner radius Figma draws on the Menu surface of [step]: 16 at large
/// and medium, and 12 at small; the undrawn sizes take the nearest.
///
/// Internal: no barrel exports this file.
double menuSurfaceRadius(StratumTheme theme, WidgetSize step) => switch (step) {
  WidgetSize.extraTiny ||
  WidgetSize.tiny ||
  WidgetSize.small => theme.radius.lg,
  _ => theme.radius.xl2,
};

/// The floating Menu surface around the rows of [step]: the popover fill, the
/// theme's hairline border, rounded corners, and the shadow.
///
/// [width] fixes the width, [minWidth] the narrowest it hugs its rows to, and
/// [maxHeight] the tallest it grows before its rows scroll.
///
/// Internal: no barrel exports this file.
WidgetStyle menuSurfaceStyle(
  BuildContext context,
  StratumTheme theme,
  WidgetSize step, {
  double? width,
  double? minWidth,
  double? maxHeight,
}) => WidgetStyle(
  width: width,
  maxHeight: maxHeight,
  minWidth: minWidth,
  padding: menuSurfaceInsets(context, theme, step),
  backgroundColor: theme.color.background.control.popover,
  border: Border.all(
    color: theme.color.border.defaults.normal,
    width: theme.border.sm,
  ),
  borderRadius: BorderRadius.circular(menuSurfaceRadius(theme, step)),
  dropShadow: theme.shadow.level3,
);
