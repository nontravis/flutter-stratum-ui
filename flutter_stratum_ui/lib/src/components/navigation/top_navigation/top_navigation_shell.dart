import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_fill.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_height.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The bottom edge line of the bar.
const double _hairlineWidth = 0.5;

/// The lowest height of a phone or right-side bar at the top of the screen.
const double _tallFloor = 72;

/// The lowest height of a phone or right-side bar below the screen top.
const double _secondaryFloor = 64;

/// The height of the controls the design measures the bar's insets to.
const double _controlSide = 40;

/// The top and bottom inset of the row on a desktop look.
const double _desktopRowInset = 12;

/// The side of the ghost large minimize button.
const double _minimizeSide = 48;

/// The start inset of the drawn minimize button inside its cell.
const double _minimizeInset = 8;

/// The frame every top navigation bar draws around its row: the fill, the
/// lowest height, the hairline, the insets, the content width cap, and the
/// minimize button.
///
/// Library-internal: the barrel never exports it.
class TopNavigationShell extends StatelessWidget {
  /// Creates the frame of the row [rowBuilder] builds.
  const new({
    super.key,
    required this.look,
    required this.windowSize,
    required this.primary,
    required this.fullWidth,
    required this.hasHairline,
    this.desktopFloor = 64,
    this.minimizeButton,
    required this.rowBuilder,
  });

  /// The look the bar draws.
  final TopNavigationLook look;

  /// The window the bar is drawn for.
  final WindowSize windowSize;

  /// Whether the bar sits at the top of the screen.
  final bool primary;

  /// Whether the row fills the bar in place of stopping at the content width.
  final bool fullWidth;

  /// Whether the bar draws its bottom edge line.
  final bool hasHairline;

  /// The lowest height of the desktop look.
  final double desktopFloor;

  /// The minimize button, drawn on the desktop look only.
  final StratumIconButton? minimizeButton;

  /// Builds the row. Its second argument is the minimize button the row leads
  /// with, given when [fullWidth] is true.
  final Widget Function(BuildContext context, Widget? minimize) rowBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context);
    final isTall = look != TopNavigationLook.desktop;
    final cell = isTall ? null : _minimizeCell(theme);
    final beside = fullWidth ? null : cell;
    final barPadding = _barPadding(theme, isTall: isTall);
    final row = _row(context, theme, fullWidth ? cell : null, isTall: isTall);
    final fill =
        TopNavigationFill.maybeOf(context) ??
        theme.color.background.defaults.normal;
    return TopNavigationHeight(
      child: HitOnlyRegion(
        child: Semantics(
          container: true,
          child: SystemBarFill(
            color: fill,
            child: ContainerLayout(
              style: WidgetStyle(
                backgroundColor: fill,
                minHeight: !isTall
                    ? desktopFloor
                    : primary
                    ? _tallFloor
                    : _secondaryFloor,
                padding: beside == null
                    ? barPadding
                    : barPadding.copyWith(start: 0, end: 0),
                border: hasHairline
                    ? Border(
                        bottom: BorderSide(
                          color: theme.color.border.defaults.normal,
                          width: _hairlineWidth,
                        ),
                      )
                    : null,
              ),
              child: beside == null
                  ? RowLayout(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Flexible(child: row)],
                    )
                  : _besideMinimize(beside, row, barPadding.horizontal / 2),
            ),
          ),
        ),
      ),
    );
  }

  EdgeInsetsDirectional _barPadding(
    StratumTheme theme, {
    required bool isTall,
  }) {
    final space = theme.space;
    return isTall
        ? EdgeInsetsDirectional.only(
            top: primary ? space.lg : space.sm,
            bottom: space.sm,
          )
        : EdgeInsetsDirectional.symmetric(horizontal: space.xs);
  }

  /// The row capped at the content width unless [fullWidth]; [minimize]
  /// reaches into the row's vertical inset, so the bar keeps its height.
  Widget _row(
    BuildContext context,
    StratumTheme theme,
    Widget? minimize, {
    required bool isTall,
  }) {
    // A right-side bar takes the phone's inset on its wider window.
    final isNarrow =
        windowSize == WindowSize.watch || windowSize == WindowSize.mobile;
    final halfSpace = isNarrow
        ? theme.space.pageSpaceHalf
        : theme.spaceAt(WindowSize.mobile).pageSpaceHalf;
    return ContainerLayout(
      style: WidgetStyle(
        maxWidth: fullWidth ? null : theme.layouts.maxWidthContent,
        minHeight: _controlSide,
        padding: isTall
            ? EdgeInsetsDirectional.symmetric(horizontal: halfSpace)
            : EdgeInsetsDirectional.symmetric(
                vertical: minimize == null
                    ? _desktopRowInset
                    : _desktopRowInset - (_minimizeSide - _controlSide) / 2,
              ).copyWith(
                // A minimize button stands before the row's start inset, so
                // the row's parts keep that space after it.
                start: minimize == null ? theme.space.pageSpace : 0,
                end: theme.space.pageSpace,
              ),
      ),
      child: rowBuilder(context, minimize),
    );
  }

  /// The minimize button in its cell, 8 px from the cell start whatever its
  /// tap target.
  Widget? _minimizeCell(StratumTheme theme) {
    final button = minimizeButton;
    if (button == null) return null;
    return ContainerLayout(
      style: const WidgetStyle(
        padding: EdgeInsetsDirectional.only(start: _minimizeInset),
      ),
      child: TopNavigationHitOnlyControl(
        iconForeground: theme.color.icon.defaults.tertiary,
        child: button,
      ),
    );
  }

  /// A capped [row] with the minimize cell 8 px from the bar box's own start
  /// edge, outside the bar padding, which [inset] keeps around the row. The
  /// row stays centred while the room beside it holds the cell, else moves
  /// toward the end just enough to clear it. The tree keeps one shape at
  /// every width, so a resize keeps focus and slot state.
  Widget _besideMinimize(Widget minimize, Widget row, double inset) =>
      TopNavigationSlots(
        gap: 0,
        start: minimize,
        center: ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsetsDirectional.symmetric(horizontal: inset),
          ),
          child: row,
        ),
        end: const SizedBox.shrink(),
      );
}
