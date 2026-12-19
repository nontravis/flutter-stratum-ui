import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_resolution.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope_bridge.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart'
    show ModalLayout, ModalLayoutScope, ModalLayoutType, resolveModalLayoutType;
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart'
    show givenSubtree;
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart'
    show focusBorderOutsideReach;
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/stratum_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

/// Whether a menu opens anchored beside its trigger in [window], else in a
/// sheet: always when it opens at a point, else from tablet up.
///
/// Internal: no barrel exports this file.
bool showsMenuAnchored(WindowSize window, {required bool isAtPoint}) =>
    isAtPoint || resolveModalLayoutType(null, window) == ModalLayoutType.modal;

/// The sheet layout [menuStyle] asks for; null takes the window's default.
ModalLayoutType? modalTypeFor(StratumMenuStyle? menuStyle) =>
    switch (menuStyle) {
      StratumMenuStyle.bottomSheet => ModalLayoutType.bottomSheet,
      StratumMenuStyle.floating => ModalLayoutType.floating,
      null => null,
    };

/// The padding a menu sheet's body leaves around its rows: 4 on every side of
/// a bottom sheet, and a floating sheet's bottom 28; no side less than
/// [ringReach], so the outside focus ring of a row at the edge stays whole
/// inside the scrolling viewport.
///
/// Internal: no barrel exports this file.
EdgeInsets menuSheetBodyPadding(
  StratumTheme theme,
  ModalLayoutType type, {
  double ringReach = 0,
}) {
  double side(double value) => math.max(value, ringReach);
  return EdgeInsets.fromLTRB(
    side(theme.space.xs4),
    side(theme.space.xs4),
    side(theme.space.xs4),
    side(type == ModalLayoutType.floating ? theme.space.xl2 : theme.space.xs4),
  );
}

/// The least height of a menu sheet's title row, as the design draws it.
const double _titleRowHeight = 64;

/// The title row of a menu sheet: at least 64 high in the page fill, padded 12
/// above and 20 at each side, with the title centred in the room left. The row
/// sits right after the handle and right before the sheet body, whose own
/// padding spaces the rows.
WidgetStyle _titleRowStyle(StratumTheme theme) => WidgetStyle(
  minHeight: _titleRowHeight,
  alignment: AlignmentDirectional.centerStart,
  padding: EdgeInsets.fromLTRB(
    theme.space.lg,
    theme.space.sm,
    theme.space.lg,
    0,
  ),
  backgroundColor: theme.color.background.defaults.normal,
);

/// Lets a menu list anywhere in a sheet, a page's content included, close the
/// whole sheet.
///
/// Internal: no barrel exports this file.
class MenuSheetScope extends InheritedWidget {
  const new({super.key, required super.child, required VoidCallback onClose})
    : _onClose = onClose;

  final VoidCallback _onClose;

  /// The scope above [context], else null; registers no dependency, since a
  /// press handler reads it.
  static MenuSheetScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MenuSheetScope>();

  /// Closes the sheet.
  void close() => _onClose();

  @override
  bool updateShouldNotify(MenuSheetScope oldWidget) => false;
}

/// Shows the menu rows [builder] builds in a sheet, and completes when the
/// sheet closes; a lazy list scrolls itself, so the sheet's body does not.
///
/// The body padding goes around a list the body scrolls. A lazy list takes it
/// as [builder]'s `listPadding` instead, to hold inside its own scroll view, so
/// the outside focus ring of a row at the edge is not cut by the viewport.
///
/// A non-empty [title] shows above the rows as a heading in the header style.
/// A page a row pushes shows its header in the same title row style, with or
/// without a [title].
///
/// [onKeyEvent] sees each key event from anywhere in the sheet, its drag
/// handle included, before the sheet's own focus trap does.
///
/// The sheet reads the shortcut scopes above [context] as an anchored menu
/// does: a key it leaves unhandled runs their shortcut, and the sheet closes.
///
/// The sheet draws in [themeMode] when given, else in the mode a component
/// above [context] gives its subtree, as the anchored list does; a route never
/// carries a given mode itself.
///
/// [useRootNavigator], the default, pushes the sheet on the root navigator;
/// false pushes it on the nearest one.
Future<void> showMenuSheet(
  BuildContext context, {
  required Widget Function(BuildContext context, EdgeInsets listPadding)
  builder,
  required KeyEventResult Function(KeyEvent event) onKeyEvent,
  ModalLayoutType? type,
  String? title,
  String? semanticsLabel,
  ThemeMode? themeMode,
  bool isLazy = false,
  bool useRootNavigator = true,
}) {
  final givenMode =
      themeMode ??
      context.getInheritedWidgetOfExactType<GivenThemeMode>()?.mode;
  final openerShortcuts = ShortcutLinkScope.read(context);
  return showModalLayout<void>(
    context,
    type: type,
    semanticsLabel: semanticsLabel,
    useRootNavigator: useRootNavigator,
    builder: (sheetContext) => ShortcutScopeBridge(
      opener: openerShortcuts,
      onShortcutRun: () => _closeSheetOf(sheetContext),
      child: givenSubtree(
        windowSize: null,
        themeMode: givenMode,
        child: MenuSheetScope(
          onClose: () => _closeSheetOf(sheetContext),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) => onKeyEvent(event),
            child: Builder(
              builder: (context) {
                final type =
                    ModalLayoutScope.maybeOf(context)?.type ??
                    resolveModalLayoutType(
                      null,
                      context.deviceWindow.windowSize,
                      screen: context.deviceWindow.radius,
                    );
                final padding = menuSheetBodyPadding(
                  StratumTheme.of(context),
                  type,
                  ringReach: focusBorderOutsideReach(context),
                );
                final shownTitle = title == null || title.isEmpty
                    ? null
                    : title;
                return ModalLayout(
                  scrollBody: !isLazy,
                  top: shownTitle == null
                      ? null
                      : Semantics(
                          container: true,
                          header: true,
                          child: StratumText(
                            shownTitle,
                            style: StratumTextStyle.header.s20.colorPrimary
                                .build(context),
                          ),
                        ),
                  customStyle: ModalLayoutStyle(
                    surface: WidgetStyle(
                      backgroundColor: StratumTheme.of(context)
                          .color
                          .background
                          .control
                          .popover,
                    ),
                    top: shownTitle == null
                        ? null
                        : _titleRowStyle(StratumTheme.of(context)),
                    pageTop: _titleRowStyle(StratumTheme.of(context)),
                    body: isLazy ? null : WidgetStyle(padding: padding),
                  ),
                  body: builder(context, isLazy ? padding : EdgeInsets.zero),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

/// Pops the sheet route [sheetContext] sits in, or removes it when a route
/// sits above it.
void _closeSheetOf(BuildContext sheetContext) {
  if (!sheetContext.mounted) return;
  final route = ModalRoute.of(sheetContext);
  final navigator = route?.navigator;
  if (route == null || navigator == null || !route.isActive) return;
  route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
}
