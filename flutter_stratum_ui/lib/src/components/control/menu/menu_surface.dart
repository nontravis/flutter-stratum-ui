import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_frame.dart'
    show resolveScrollBehavior;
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

/// [padding] with its end grown to the room a macOS or Windows scrollbar
/// takes, where the scroll view of a menu at [context] draws a scrollbar.
/// The probe runs only when a look takes room.
EdgeInsetsDirectional _clearOfMenuScrollbar(
  BuildContext context,
  EdgeInsetsDirectional padding,
) {
  final cleared = clearOfScrollbar(context, padding);
  if (cleared == padding) return padding;
  final controller = ScrollController();
  const probe = SizedBox.shrink();
  final built = resolveScrollBehavior(context).buildScrollbar(
    context,
    probe,
    ScrollableDetails.vertical(controller: controller),
  );
  controller.dispose();
  return identical(built, probe) ? padding : cleared;
}

/// The padding the menu list of a sheet scrolls in: [padding], which is equal
/// at both sides, its end grown as [menuSurfaceInsets] grows the surface's.
///
/// Internal: no barrel exports this file.
EdgeInsetsDirectional menuSheetListInsets(
  BuildContext context,
  EdgeInsets padding,
) => _clearOfMenuScrollbar(
  context,
  EdgeInsetsDirectional.fromSTEB(
    padding.left,
    padding.top,
    padding.right,
    padding.bottom,
  ),
);

/// The padding of the Menu surface of [step]: [menuSurfacePadding] on every
/// side, its end grown to the room a macOS or Windows scrollbar takes where
/// the menu draws one.
///
/// Internal: no barrel exports this file.
EdgeInsetsDirectional menuSurfaceInsets(
  BuildContext context,
  StratumTheme theme,
  WidgetSize step,
) => _clearOfMenuScrollbar(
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
