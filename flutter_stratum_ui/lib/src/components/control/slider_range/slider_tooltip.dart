import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// One way a handle comes into use, and when it began.
class _Way {
  SliderHandle? handle;
  int begin = 0;

  void follow(SliderHandle? next, int Function() nextBegin) {
    if (next == handle) return;
    handle = next;
    if (next != null) begin = nextBegin();
  }
}

/// Which handle of a track shows its value: the one whose hover, focus, or
/// drag began last and still runs.
@internal
class SliderTooltipUse {
  // MARK: - Properties

  final Map<SliderHandle, StratumOverlayController> _controllers = {
    for (final handle in SliderHandle.values)
      handle: StratumOverlayController(),
  };
  final _Way _hover = _Way();
  final _Way _focus = _Way();
  final _Way _drag = _Way();
  int _begins = 0;

  /// The last begin that was closed by hand; only a later one opens.
  int _closedUpTo = 0;

  /// Whether a hover was running at the last close by hand and still is; its
  /// move to another handle is then no new begin.
  bool _isHoverHeld = false;

  /// The begin and the handle the controllers were last set for, so a tooltip
  /// that something else closed stays closed until the use changes.
  int _appliedBegin = 0;
  SliderHandle? _appliedOpen;

  // MARK: - Public Methods

  /// Whether a way in runs, or a tooltip was opened for one that ended.
  bool get isInUse => _appliedBegin != 0 || _latest() != null;

  StratumOverlayController controllerOf(SliderHandle handle) =>
      _controllers[handle]!;

  /// Takes the handle each way is on now, null for one that does not run, and
  /// opens or closes the tooltips to match. A handle in [blank] has no value
  /// text, so it opens none. Not for use during a build.
  void update({
    SliderHandle? hover,
    SliderHandle? focus,
    SliderHandle? drag,
    Set<SliderHandle> blank = const {},
  }) {
    _follow(hover, focus, drag);
    final latest = _latest();
    final begin = latest?.begin ?? 0;
    final handle = begin > _closedUpTo ? latest?.handle : null;
    final open = blank.contains(handle) ? null : handle;
    if (begin == _appliedBegin && open == _appliedOpen) return;
    _appliedBegin = begin;
    _appliedOpen = open;
    for (final MapEntry(key: handle, value: controller)
        in _controllers.entries) {
      if (handle != open) controller.close();
    }
    if (open != null) controllerOf(open).open();
  }

  /// Keeps the tooltip closed until a way in begins after the ones running
  /// now, which the arguments give as [update] takes them. A running hover
  /// begins anew only after it ended.
  void holdClosed({
    SliderHandle? hover,
    SliderHandle? focus,
    SliderHandle? drag,
  }) {
    _follow(hover, focus, drag);
    _isHoverHeld = hover != null;
    _closedUpTo = _begins;
    _appliedBegin = _latest()?.begin ?? 0;
    _appliedOpen = null;
  }

  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
  }

  // MARK: - Private Methods

  void _follow(SliderHandle? hover, SliderHandle? focus, SliderHandle? drag) {
    int next() => ++_begins;
    if (hover == null) _isHoverHeld = false;
    if (_isHoverHeld) {
      _hover.handle = hover;
    } else {
      _hover.follow(hover, next);
    }
    _focus.follow(focus, next);
    _drag.follow(drag, next);
  }

  _Way? _latest() {
    _Way? latest;
    for (final way in [_hover, _focus, _drag]) {
      if (way.handle != null && way.begin > (latest?.begin ?? 0)) latest = way;
    }
    return latest;
  }
}

/// The bubble with [text] above the handle [child], or below it without room,
/// while [controller] is open. A press passes through it, and it adds no
/// screen reader node, since the handle already reads its value.
///
/// A mouse on it, or between it and the handle, is told to [onHover].
@internal
class SliderHandleTooltip extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.text,
    required this.onEscape,
    required this.onHover,
    required this.themeMode,
    required this.child,
  });

  // MARK: - Properties

  final StratumOverlayController controller;
  final String text;

  /// Called after Escape closed the tooltip.
  final VoidCallback onEscape;

  /// Called with true as the mouse comes onto the tooltip, and false as it
  /// leaves.
  final ValueChanged<bool> onHover;

  final ThemeMode? themeMode;
  final Widget child;

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final gap = context.theme.space.xs2 - simpleTooltipTailHeight;
    // The room to the handle is part of the hovered region, so the mouse
    // crosses it on its way to the bubble.
    final bridge = math.max(gap, 0.0);
    return AnchoredOverlay(
      controller: controller,
      side: StratumOverlaySide.top,
      gap: gap - bridge,
      onEscape: onEscape,
      overlayBuilder: (context, side, arrowOffset) => MouseRegion(
        // Not opaque, so what lies below still takes the press.
        opaque: false,
        // Its own box is hovered, since its child takes no hit.
        hitTestBehavior: HitTestBehavior.opaque,
        onEnter: (_) => onHover(true),
        onExit: (_) => onHover(false),
        child: IgnorePointer(
          child: ContainerLayout(
            style: WidgetStyle(
              padding: side == StratumOverlaySide.top
                  ? EdgeInsets.only(bottom: bridge)
                  : EdgeInsets.only(top: bridge),
            ),
            child: ExcludeSemantics(
              child: StratumSimpleTooltip(
                text: text,
                tailSide: tailSideToward(side),
                tailOffset: arrowOffset,
                themeMode: themeMode,
              ),
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}
