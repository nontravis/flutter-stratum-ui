/// @docImport 'package:flutter_stratum_ui/src/components/navigation/top_navigation/search_top_navigation.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
library;

import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_report.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_shell.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slot_text.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The lowest height of a desktop bar without a brand part.
const double _baseDesktopFloor = 64;

/// The lowest height of a desktop brand bar.
const double _brandDesktopFloor = 72;

/// The gap between the cells of the row on the desktop look.
const double _desktopRowGap = 12;

/// The width in px a center slot keeps before the start cell takes room, on
/// the desktop look.
const double _centerFloor = 200;

/// The bar across the top of an app or site, holding the brand and the app's
/// own navigation, such as menus and the account. Also called navbar or app
/// bar.
///
/// The bar spans the width of its parent, which must be bounded (inside a
/// `Row`, wrap it in `Expanded`); a tight parent (`Expanded`,
/// `Positioned.fill`) gives the box the parent's height, with the bar drawn at
/// its top. A slot child that forces an infinite height raises a layout error.
///
/// ## Use when
///
/// - Every page needs one consistent top bar with the brand or the app's main
///   links
///
/// ## Don't use when
///
/// - The bar names the page and holds Back; use [StratumTitleTopNavigation]
///   instead
/// - A search field takes the place of the title; use
///   [StratumSearchTopNavigation] instead
/// - The main navigation lives in a side panel; use the side navigation instead
/// - A phone app switches among three to five top-level destinations; use the
///   bottom navigation instead
class StratumTopNavigation extends StratumStatelessWidget {
  /// Creates a bar that places [left], [center], and [right] in its row.
  const new({
    super.key,
    this.left,
    this.center,
    this.right,
    this.minimizeButton,
    this.align = StratumTopNavigationAlign.start,
    this.fullWidth = false,
    this.primary = true,
    super.windowSize,
    super.themeMode,
  }) : brand = null,
       _isBrand = false;

  /// Creates a bar that places [brand] at the start of its row.
  const new brand({
    super.key,
    this.brand,
    this.center,
    this.right,
    this.minimizeButton,
    this.fullWidth = false,
    this.primary = true,
    super.windowSize,
    super.themeMode,
  }) : left = null,
       align = StratumTopNavigationAlign.start,
       _isBrand = true;

  /// The content at the start of the row; null hides it.
  ///
  /// A row too short for it at its own width shrinks it to its content's least
  /// intrinsic width, so it must answer an intrinsic width query there: no
  /// layout builder.
  final Widget? left;

  /// The brand part at the start of the row, its icons in the brand color;
  /// null hides it.
  ///
  /// A row too short for it at its own width shrinks it to its content's least
  /// intrinsic width, so it must answer an intrinsic width query there: no
  /// layout builder. A phone brand bar has no heading, so the page's content
  /// gives one.
  final Widget? brand;

  /// The content in the middle of the row; null hides it.
  ///
  /// Plain text in any slot draws on one line ending in an ellipsis; a `Text`
  /// with its own `maxLines` or `overflow` keeps it. A row too short for a
  /// center of fixed-size controls clips it to its cell, so such controls
  /// must be able to shrink or scroll.
  final Widget? center;

  /// The content at the end of the row; null hides it. The buttons of a
  /// [StratumTopNavigationActions] clip one by one.
  ///
  /// A row too short for it at its own width shrinks it to its content's least
  /// intrinsic width, so it must answer an intrinsic width query there: no
  /// layout builder.
  final Widget? right;

  /// The minimize button at the start of the bar, on the desktop look only.
  final StratumIconButton? minimizeButton;

  /// Where [center] sits, on the phone look only.
  final StratumTopNavigationAlign align;

  /// Whether the row fills the bar; false stops it at the theme's content
  /// width and centres it.
  final bool fullWidth;

  /// Whether the bar sits at the top of the screen; false, as inside a modal
  /// or sheet, trims the top inset of the phone look to 12 px and its floor to
  /// 64 px.
  final bool primary;

  final bool _isBrand;

  @override
  Widget build(BuildContext context) {
    final window = resolveWindowSize(context);
    final look = topNavigationLookOf(window);
    final isDesktop = look == TopNavigationLook.desktop;
    assert(
      reportTopNavigation('StratumTopNavigation', [
        if (isDesktop) ...minimizeButtonNotes(minimizeButton),
      ]),
      'Reporting a misuse always succeeds.',
    );
    return TopNavigationShell(
      look: look,
      windowSize: window,
      primary: primary,
      fullWidth: fullWidth,
      hasHairline: isDesktop || (!_isBrand && fullWidth),
      desktopFloor: _isBrand ? _brandDesktopFloor : _baseDesktopFloor,
      minimizeButton: minimizeButton,
      rowBuilder: (context, minimize) =>
          _row(context, isDesktop: isDesktop, minimize: minimize),
    );
  }

  Widget _row(
    BuildContext context, {
    required bool isDesktop,
    required Widget? minimize,
  }) => TopNavigationSlots(
    gap: isDesktop ? _desktopRowGap : 0,
    centerFloor: isDesktop ? _centerFloor : 0,
    giveWay: topNavigationBarGiveWay,
    hasCenter: center != null,
    centerHugs: !isDesktop && align == StratumTopNavigationAlign.center,
    start: _startCell(context, minimize),
    center: TopNavigationSlotText(child: center ?? const SizedBox.shrink()),
    end: switch (right) {
      final StratumTopNavigationActions actions => actions,
      final part => TopNavigationEnd(
        slot: TopNavigationSlotText(child: part ?? const SizedBox.shrink()),
      ),
    },
  );

  /// The minimize button, then the left or brand part, which alone gives up
  /// room.
  Widget _startCell(BuildContext context, Widget? minimize) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final brand = this.brand;
    final part = brand == null
        ? left
        : IconTheme.merge(
            data: IconThemeData(color: theme.color.icon.color.brand),
            child: brand,
          );
    // With no part the row's own gap makes up the rest of the page space.
    final double gap;
    if (minimize == null) {
      gap = 0;
    } else if (part != null) {
      gap = theme.space.pageSpace;
    } else {
      gap = math.max(0, theme.space.pageSpace - _desktopRowGap);
    }
    return TopNavigationLead(
      fixed: minimize == null
          ? const SizedBox.shrink()
          : RowLayout(
              mainAxisSize: MainAxisSize.min,
              children: TopNavigationClipFocus.each([minimize]),
            ),
      // Wrapped whatever the gap, so the part keeps its state when the
      // minimize button comes or goes.
      slot: ContainerLayout(
        style: WidgetStyle(padding: EdgeInsetsDirectional.only(start: gap)),
        child: TopNavigationSlotText(child: part ?? const SizedBox.shrink()),
      ),
    );
  }
}
