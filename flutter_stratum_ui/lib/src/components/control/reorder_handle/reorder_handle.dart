/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
library;

import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show ReorderItemRoot, TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorder/reorder_item_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_lead.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart'
    show NoLongPressTooltip;
import 'package:flutter_stratum_ui/src/components/common/utility/hit_target.dart'
    show CloseHitRedirect, CloseTargetBox;
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Moves the [ReorderableListViewLayout] item it sits in: a drag past the
/// touch slop lifts the item and closes its open menu, and a tap opens a
/// menu of the item's moves.
///
/// Place one in each item the list builds. It reads the item's moves from
/// the list, so it needs no index and stays right after a move. A pick
/// moves the item as the list's screen-reader move action does and reports
/// it through `onReorderItem`; a tap fires no drag callback.
///
/// ## Accessibility
///
/// - Reads as one button inside the item, named [semanticLabel] or the
///   built-in reorder label, enabled or disabled
/// - Enter or Space opens the menu; the menu lists only the moves the item
///   can take, named as the list's screen-reader actions, and Esc or a pick
///   returns focus to the handle
/// - Takes only its narrow box in the item, while its tap area grows past
///   the box to the platform's minimum tap target; the hover fill and the
///   focus ring hug the box
/// - Shows the grab cursor under a mouse, and the forbidden cursor while
///   disabled
/// - Shows its name as a tooltip on a pointer rest or keyboard focus; a
///   touch press-and-hold drags instead
/// - Reads disabled, opens no menu, and starts no drag while [disabled] or
///   while the list holds one item
class StratumReorderHandle extends StratumStatefulWidget {
  const new({
    super.key,
    this.semanticLabel,
    this.style = StratumButtonStyle.ghost,
    super.size,
    this.customSize,
    super.disabled,
    super.themeMode,
    this.customStyle,
    this.metrics,
  }) : assert(
         semanticLabel != '',
         'StratumReorderHandle.semanticLabel must not be empty; pass null '
         'for the built-in reorder label.',
       ),
       super(customWidth: customSize, customHeight: customSize);

  /// The handle's screen-reader name; null stands for the built-in reorder
  /// label. Must not be empty: a debug build asserts.
  final String? semanticLabel;

  /// The Figma look of the handle's icon button.
  final StratumButtonStyle style;

  /// The side in logical px of both axes, a square box; null draws the
  /// step's narrow box.
  final double? customSize;

  /// This handle's own size, radius, padding, and colors, over the theme's.
  final StratumIconButtonCustomStyle? customStyle;

  /// This handle's own side, glyph side, and padding, a square box; null
  /// draws the step's narrow box.
  final StratumIconButtonMetrics? metrics;

  /// Sits above every inner box, since each rejects a point past the
  /// handle's box; it sends a point in the tap area there to the button.
  @override
  Widget wrapOutside(Widget child) => CloseHitRedirect(child: child);

  @override
  State<StratumReorderHandle> createState() => _StratumReorderHandleState();
}

class _StratumReorderHandleState extends State<StratumReorderHandle> {
  /// The steps the handle draws, ascending.
  static const List<WidgetSize> _steps = [
    WidgetSize.tiny,
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
    WidgetSize.huge,
  ];

  final _menu = StratumOverlayController();

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  // The press outlives an item removed before the drag lifts it.
  void _closeMenuIfMounted() {
    if (mounted) _menu.close();
  }

  @override
  Widget build(BuildContext context) {
    final scope = ReorderItemScope.maybeOf(context);
    // An item leaving the list has no scope but keeps its root marker; the
    // handle then builds inert.
    assert(
      scope != null ||
          context.findAncestorWidgetOfExactType<ReorderItemRoot>() != null,
      'StratumReorderHandle must sit inside an item of a '
      'ReorderableListViewLayout.',
    );
    final label =
        widget.semanticLabel ?? builtInLabelsOf(context).reorderHandleLabel;
    final isDisabled = widget.disabled || scope == null || !scope.canMove;
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => _metricsOf(step).side,
      steps: _steps,
    );
    final custom = widget.customStyle;
    final metrics = widget.metrics ?? _metricsOf(fit.step);
    final side = IconButtonFrame.boxSide(metrics, custom, fit.height);
    // A custom side or metrics set a square box, as on the icon button.
    final isSquare =
        widget.metrics != null || fit.height != null || custom?.side != null;
    final width = isSquare
        ? null
        : _widthOf(fit.step, custom?.glyphSide ?? metrics.glyphSide);
    final minimum = TapTargetSize.currentMinimum;
    return Listener(
      onPointerDown: isDisabled
          ? null
          : (event) => scope.onStartDrag(event, onLift: _closeMenuIfMounted),
      child: StratumPopupMenu(
        controller: _menu,
        triggerLabel: label,
        disabled: isDisabled,
        themeMode: widget.themeMode,
        items: [
          if (scope != null)
            for (final move in ReorderMove.values)
              if (scope.moves.contains(move))
                StratumMenuItem.action(
                  label: _moveName(context, scope.axisDirection, move),
                  lead: StratumMenuItemLead.icon(
                    _moveGlyph(context, scope.axisDirection, move),
                  ),
                  onPressed: () => scope.onMove(move),
                ),
        ],
        child: NoLongPressTooltip(
          child: CloseTargetBox(
            footprint: Size(width ?? side, side),
            target: Size(
              math.max(width ?? side, minimum.width),
              math.max(side, minimum.height),
            ),
            // Loosens the target's tight size, so the box keeps its size and
            // only its tap padding fills the target.
            child: Center(
              child: StratumIconButton(
                icon: PhosphorIconsRegular.dotsSixVertical,
                semanticLabel: label,
                mouseCursor: SystemMouseCursors.grab,
                style: widget.style,
                size: widget.size,
                customSize: widget.customSize,
                disabled: isDisabled,
                themeMode: widget.themeMode,
                // The popup menu opens on the press; a handler keeps the
                // button enabled and in the focus order.
                onPressed: () {},
                customStyle: widget.customStyle,
                metrics: metrics,
                width: width,
                // The box above sizes the platform target the button's own
                // padding fills, at every size.
                tapTargetSize: TapTargetSize.platform,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The space in px between the glyph and the box's start and end edges at
  /// every step above tiny, as Figma draws the handle.
  static const double _sideInset = 2;

  /// The height and glyph of the handle's box at [step], as Figma draws it;
  /// the box centers the glyph, so it takes no padding.
  static StratumIconButtonMetrics _metricsOf(WidgetSize step) => switch (step) {
    WidgetSize.extraTiny || WidgetSize.tiny => _tiny,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge || WidgetSize.extraHuge => _huge,
  };

  static const _tiny = StratumIconButtonMetrics(
    side: 24,
    glyphSide: 16,
    padding: 0,
  );

  static const _small = StratumIconButtonMetrics(
    side: 32,
    glyphSide: 16,
    padding: 0,
  );

  static const _medium = StratumIconButtonMetrics(
    side: 40,
    glyphSide: 20,
    padding: 0,
  );

  static const _large = StratumIconButtonMetrics(
    side: 48,
    glyphSide: 24,
    padding: 0,
  );

  static const _huge = StratumIconButtonMetrics(
    side: 56,
    glyphSide: 28,
    padding: 0,
  );

  /// The width of the handle's box at [step] around a glyph of [glyphSide]:
  /// the glyph alone at tiny, else the glyph and [_sideInset] each side.
  static double _widthOf(WidgetSize step, double glyphSide) => switch (step) {
    WidgetSize.extraTiny || WidgetSize.tiny => glyphSide,
    _ => glyphSide + 2 * _sideInset,
  };

  /// The name of [move] as the list's screen-reader action reads it: the
  /// slot before the item lies toward the start of [axisDirection], so the
  /// one-slot moves name the screen direction.
  static String _moveName(
    BuildContext context,
    AxisDirection axisDirection,
    ReorderMove move,
  ) {
    final localizations = WidgetsLocalizations.of(context);
    final (before, after) = switch (axisDirection) {
      AxisDirection.down => (
        localizations.reorderItemUp,
        localizations.reorderItemDown,
      ),
      AxisDirection.up => (
        localizations.reorderItemDown,
        localizations.reorderItemUp,
      ),
      AxisDirection.right => (
        localizations.reorderItemLeft,
        localizations.reorderItemRight,
      ),
      AxisDirection.left => (
        localizations.reorderItemRight,
        localizations.reorderItemLeft,
      ),
    };
    return switch (move) {
      ReorderMove.toStart => localizations.reorderItemToStart,
      ReorderMove.previous => before,
      ReorderMove.next => after,
      ReorderMove.toEnd => localizations.reorderItemToEnd,
    };
  }

  /// The arrow of [move], pointing at the screen side the item moves toward:
  /// the slot before the item lies toward the start of [axisDirection]. A
  /// left or right arrow mirrors under right-to-left text, so there the
  /// opposite one is drawn to point at the same side.
  static IconData _moveGlyph(
    BuildContext context,
    AxisDirection axisDirection,
    ReorderMove move,
  ) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final left = isRtl
        ? PhosphorIconsRegular.arrowRight
        : PhosphorIconsRegular.arrowLeft;
    final right = isRtl
        ? PhosphorIconsRegular.arrowLeft
        : PhosphorIconsRegular.arrowRight;
    final lineLeft = isRtl
        ? PhosphorIconsRegular.arrowLineRight
        : PhosphorIconsRegular.arrowLineLeft;
    final lineRight = isRtl
        ? PhosphorIconsRegular.arrowLineLeft
        : PhosphorIconsRegular.arrowLineRight;
    final (before, beforeEnd, after, afterEnd) = switch (axisDirection) {
      AxisDirection.down => (
        PhosphorIconsRegular.arrowUp,
        PhosphorIconsRegular.arrowLineUp,
        PhosphorIconsRegular.arrowDown,
        PhosphorIconsRegular.arrowLineDown,
      ),
      AxisDirection.up => (
        PhosphorIconsRegular.arrowDown,
        PhosphorIconsRegular.arrowLineDown,
        PhosphorIconsRegular.arrowUp,
        PhosphorIconsRegular.arrowLineUp,
      ),
      AxisDirection.right => (left, lineLeft, right, lineRight),
      AxisDirection.left => (right, lineRight, left, lineLeft),
    };
    return switch (move) {
      ReorderMove.toStart => beforeEnd,
      ReorderMove.previous => before,
      ReorderMove.next => after,
      ReorderMove.toEnd => afterEnd,
    };
  }
}
