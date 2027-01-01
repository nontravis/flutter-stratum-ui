import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_key_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/enclosing_routes.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_fade.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_host_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_safe_area.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_host_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_surface.dart';
import 'package:flutter_stratum_ui/src/themes/own_text_lines.dart';

/// Builds the content of an overlay once its [side] of the trigger and the
/// [arrowOffset] of its pointer along the edge facing the trigger are known.
///
/// The offset is a fraction from 0 to 1, as in [OverlayPlacement.arrowOffset].
/// Layout calls it, and may call it more than once per layout pass, first
/// with a provisional side and offset; keep it free of side effects. It runs
/// again only when the side or the offset changes or the host rebuilds;
/// layout positions and limits the overlay itself, so the content takes its
/// size limits from the constraints it is laid out under.
@internal
typedef OverlayChildBuilder = Widget Function(
  BuildContext context,
  StratumOverlaySide side,
  double arrowOffset,
);

/// Shows an overlay beside [child] while [controller] is open.
///
/// The overlay lives in the nearest [Overlay], fades in and out, sits on
/// [side] of [child] or the opposite side without room, and follows [child]
/// through scrolling, resizing, and rotation. A [OverlayKind.menu] scales in
/// from the edge facing [child], and closes once a route is pushed over it. A
/// [OverlayKind.tooltip] closes once [child] leaves the screen. Escape closes
/// the topmost open overlay.
@internal
class AnchoredOverlay extends StatefulWidget {
  const new({
    super.key,
    required this.child,
    required this.overlayBuilder,
    required this.side,
    required this.controller,
    this.kind = OverlayKind.tooltip,
    this.gap = 0,
    this.matchTriggerWidth = false,
    this.anchorPoint,
    @internal this.isShownElsewhere,
    @internal this.keepsTriggerTooltip = false,
    this.staysOpenUnderRoute = false,
    this.onEscape,
  });

  /// Whether a tooltip of [child] stays open as this overlay opens.
  final bool keepsTriggerTooltip;

  /// The control the overlay points at.
  final Widget child;

  /// Builds the overlay content for the side and pointer offset it gets.
  final OverlayChildBuilder overlayBuilder;

  /// The preferred side of [child].
  final StratumOverlaySide side;

  /// Opens and closes the overlay.
  final StratumOverlayController controller;

  final OverlayKind kind;

  /// The distance between the box [child] draws and the overlay; a tap target
  /// grown past that box adds nothing.
  final double gap;

  /// Whether the overlay is as wide as the box [child] draws, still inside the
  /// window edge; it applies on the [StratumOverlaySide.top] and
  /// [StratumOverlaySide.bottom] sides.
  final bool matchTriggerWidth;

  /// Whether an overlay opened above a route covering this one leaves it open.
  final bool staysOpenUnderRoute;

  /// Called after Escape closed this overlay.
  final VoidCallback? onEscape;

  /// The window point, in global coordinates, the overlay points at in place
  /// of [child]'s box; null points at [child].
  final Offset? anchorPoint;

  /// Whether [controller]'s opening is shown somewhere else, such as in a
  /// sheet; while it returns true the overlay shows nothing, joins no registry,
  /// and a route pushed over it closes nothing. Read at call time.
  final ValueGetter<bool>? isShownElsewhere;

  @override
  State<AnchoredOverlay> createState() => _AnchoredOverlayState();
}

class _AnchoredOverlayState extends State<AnchoredOverlay>
    implements OverlayParticipant {
  final OverlayPortalController _portal = OverlayPortalController();
  final ValueNotifier<bool> _isOpen = ValueNotifier<bool>(false);
  bool _isCloseQueued = false;

  /// Whether the control shows, and so may its overlay.
  bool _isHostShown = true;
  List<ModalRoute<Object?>> _routes = const [];

  /// Counts this host's builds, so the content builds again with the host
  /// while a frame that only moves the trigger builds nothing.
  int _revision = 0;

  @override
  OverlayKind get kind => widget.kind;

  @override
  bool get keepsTriggerTooltip => widget.keepsTriggerTooltip;

  @override
  StratumOverlayController get controller => widget.controller;

  @override
  List<ModalRoute<Object?>> get routes => _routes;

  @override
  bool get isOnCurrentRoute => areAllCurrent(_routes);

  @override
  bool get staysOpenUnderRoute => widget.staysOpenUnderRoute;

  @override
  void initState() {
    super.initState();
    widget.controller
      ..addListener(_sync)
      ..attachHost();
    if (widget.controller.isOpen) _syncAfterFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Read here so Escape never looks up the tree.
    _routes = enclosingRoutesOf(context);
    final isHostShown = OverlayHostVisibility.of(context);
    if (isHostShown != _isHostShown) {
      _isHostShown = isHostShown;
      _syncAfterFrame();
    }
    if (widget.kind == OverlayKind.menu &&
        widget.controller.isOpen &&
        !_isShownElsewhere &&
        !isOnCurrentRoute) {
      _closeAfterFrame();
    }
  }

  @override
  void didUpdateWidget(AnchoredOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _release(oldWidget.controller);
      widget.controller
        ..addListener(_sync)
        ..attachHost();
      _syncAfterFrame();
    }
  }

  @override
  void dispose() {
    _release(widget.controller);
    OverlayRegistry.instance.closed(this);
    _isOpen.dispose();
    super.dispose();
  }

  void _release(StratumOverlayController controller) {
    controller
      ..removeListener(_sync)
      ..detachHost();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => controller.closeIfUnhosted(),
    );
  }

  @override
  void dismiss() => widget.controller.close();

  @override
  void dismissByEscape() {
    widget.controller.close();
    widget.onEscape?.call();
  }

  void _syncAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
  }

  bool get _isShownElsewhere => widget.isShownElsewhere?.call() ?? false;

  void _sync() {
    final registry = OverlayRegistry.instance;
    final isHidden = widget.controller.isOpen && !_isHostShown;
    final isOpen = widget.controller.isOpen && _isHostShown;
    // Also where nothing shows yet, as one that closes while it is hidden.
    if (!isOpen) isHidden ? registry.hid(this) : registry.closed(this);
    if (isOpen == _isOpen.value || (isOpen && _isShownElsewhere)) return;
    _isOpen.value = isOpen;
    if (!isOpen) return;
    if (!_portal.isShowing) _portal.show();
    registry.opened(this);
  }

  void _hideWhenGone() {
    if (!_isOpen.value && _portal.isShowing) _portal.hide();
  }

  void _closeAfterFrame() {
    if (_isCloseQueued) return;
    _isCloseQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isCloseQueued = false;
      if (mounted) widget.controller.close();
    });
  }

  Widget _buildOverlay(BuildContext context, OverlayChildLayoutInfo info) {
    if (info.childPaintTransform.determinant() == 0.0) {
      return const SizedBox.shrink();
    }
    final screen = Offset.zero & info.overlaySize;
    // The overlay points at the box the trigger draws, never at the tap
    // target it grows for touch.
    final box = this.context.findRenderObject()! as RenderBox;
    final point = widget.anchorPoint;
    final trigger = point == null
        ? MatrixUtils.transformRect(info.childPaintTransform, drawnRectOf(box))
        : _pointRect(info.childPaintTransform, box, point);
    if (widget.kind == OverlayKind.tooltip && !trigger.overlaps(screen)) {
      _closeAfterFrame();
    }
    // The overlay is built in the trigger's context, so a cut label in it
    // would otherwise open on the focus of a control around the trigger, and a
    // number in it would leave its presses to that control.
    return OwnTextLines(
      child: ScrollKeyLayer(
        child: TooltipHostBoundary(
          child: PressSurface.boundary(
            child: OverlayWindowSizeScope(
              child: OverlaySafeArea(
                overlaySize: info.overlaySize,
                builder: (context, safeArea) => _PlacedLayout(
                  anchor: _Anchor(
                    trigger: trigger,
                    safeArea: safeArea,
                    side: widget.side,
                    direction: Directionality.of(context),
                    gap: widget.gap,
                    matchTriggerWidth: widget.matchTriggerWidth,
                    alignStart: point != null,
                  ),
                  kind: widget.kind,
                  content: widget.overlayBuilder,
                  revision: _revision,
                  isOpen: _isOpen,
                  onGone: _hideWhenGone,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _revision++;
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _portal,
      overlayChildBuilder: _buildOverlay,
      child: widget.child,
    );
  }
}

/// The empty box at the global [point], in the overlay's space.
Rect _pointRect(Matrix4 childPaintTransform, RenderBox box, Offset point) {
  final inOverlay = MatrixUtils.transformPoint(
    childPaintTransform,
    box.globalToLocal(point),
  );
  return inOverlay & Size.zero;
}

/// Where the trigger is and the room around it, in the overlay's space.
@immutable
class _Anchor {
  const new({
    required this.trigger,
    required this.safeArea,
    required this.side,
    required this.direction,
    required this.gap,
    required this.matchTriggerWidth,
    required this.alignStart,
  });

  final Rect trigger;
  final Rect safeArea;
  final StratumOverlaySide side;
  final TextDirection direction;
  final double gap;
  final bool matchTriggerWidth;

  /// Whether the overlay starts at the trigger's start edge, as a menu at a
  /// point does, rather than centering on it.
  final bool alignStart;

  OverlayPlacement get provisional => OverlayPlacement(
    side: side,
    origin: safeArea.topLeft,
    arrowOffset: 0.5,
    constraints: const BoxConstraints(),
  );

  OverlayPlacement placeFor(Size content, {StratumOverlaySide? preferred}) {
    final placement = placeOverlay(
      trigger: trigger,
      content: content,
      safeArea: safeArea,
      preferred: preferred ?? side,
      direction: direction,
      gap: gap,
      alignStart: alignStart,
    );
    final isVertical =
        placement.side == StratumOverlaySide.top ||
        placement.side == StratumOverlaySide.bottom;
    if (!matchTriggerWidth || !isVertical) return placement;
    final width = math.min(trigger.width, placement.constraints.maxWidth);
    return OverlayPlacement(
      side: placement.side,
      origin: placement.origin,
      arrowOffset: placement.arrowOffset,
      constraints: placement.constraints.tighten(width: width),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _Anchor &&
      other.trigger == trigger &&
      other.safeArea == safeArea &&
      other.side == side &&
      other.direction == direction &&
      other.gap == gap &&
      other.matchTriggerWidth == matchTriggerWidth &&
      other.alignStart == alignStart;

  @override
  int get hashCode => Object.hash(
    trigger,
    safeArea,
    side,
    direction,
    gap,
    matchTriggerWidth,
    alignStart,
  );
}

/// The side and pointer offset a child was built with.
///
/// Two infos are equal when both match, so a move of the origin or a change
/// of the room, which layout applies itself, builds nothing.
@immutable
class _PlacementInfo {
  const new(this.side, this.arrowOffset);

  new of(OverlayPlacement placement)
    : side = placement.side,
      arrowOffset = placement.arrowOffset;

  final StratumOverlaySide side;
  final double arrowOffset;

  @override
  bool operator ==(Object other) =>
      other is _PlacementInfo &&
      other.side == side &&
      other.arrowOffset == arrowOffset;

  @override
  int get hashCode => Object.hash(side, arrowOffset);
}

/// Builds its child with the placement the child's own size results in.
///
/// The placement needs the laid-out size and the child needs the placement,
/// so layout measures the child once, places it, and builds it again only
/// when the side or pointer offset differs from the one it was built with,
/// or the host built again.
class _PlacedLayout extends AbstractLayoutBuilder<_PlacementInfo> {
  const new({
    required this.anchor,
    required this.kind,
    required this.content,
    required this.revision,
    required this.isOpen,
    required this.onGone,
  });

  final _Anchor anchor;
  final OverlayKind kind;
  final OverlayChildBuilder content;

  /// The host build this content belongs to; [content] is often a State's
  /// method, equal across builds, so only this tells a new build apart.
  final int revision;
  final ValueListenable<bool> isOpen;
  final VoidCallback onGone;

  @override
  Widget Function(BuildContext context, _PlacementInfo info) get builder =>
      (context, info) => OverlayFade(
        isOpen: isOpen,
        kind: kind,
        fromScale: kind == OverlayKind.menu ? menuFadeFromScale : 1,
        scaleAlignment: _facingEdge(info),
        onGone: onGone,
        child: content(context, info.side, info.arrowOffset),
      );

  /// The point of the edge facing the trigger the fade scales from.
  Alignment _facingEdge(_PlacementInfo info) {
    final along = info.arrowOffset * 2 - 1;
    final isRtl = anchor.direction == TextDirection.rtl;
    return switch (info.side) {
      StratumOverlaySide.top => Alignment(along, 1),
      StratumOverlaySide.bottom => Alignment(along, -1),
      StratumOverlaySide.start => Alignment(isRtl ? -1 : 1, along),
      StratumOverlaySide.end => Alignment(isRtl ? 1 : -1, along),
    };
  }

  @override
  bool updateShouldRebuild(covariant _PlacedLayout oldWidget) =>
      oldWidget.kind != kind ||
      oldWidget.content != content ||
      oldWidget.revision != revision ||
      oldWidget.isOpen != isOpen ||
      oldWidget.onGone != onGone;

  @override
  RenderAbstractLayoutBuilderMixin<_PlacementInfo, RenderObject>
  createRenderObject(BuildContext context) => _RenderPlacedLayout(anchor);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPlacedLayout renderObject,
  ) => renderObject.anchor = anchor;
}

class _RenderPlacedLayout extends RenderShiftedBox
    with
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<_PlacementInfo, RenderBox> {
  new(this._anchor)
    : _info = _PlacementInfo.of(_anchor.provisional),
      super(null);

  _Anchor _anchor;
  _PlacementInfo _info;

  set anchor(_Anchor value) {
    if (_anchor == value) return;
    _anchor = value;
    markNeedsLayout();
  }

  @override
  @protected
  _PlacementInfo get layoutInfo => _info;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performResize() => size = constraints.biggest;

  /// The size the placement rules read: a child that fills the room on the
  /// open axis of [side] may need more, so it reads as unbounded there and a
  /// flip to the side with more room can happen.
  static Size _sizeToPlace(
    Size size,
    BoxConstraints constraints,
    StratumOverlaySide side,
  ) {
    final isVertical =
        side == StratumOverlaySide.top || side == StratumOverlaySide.bottom;
    if (isVertical) {
      return size.height >= constraints.maxHeight
          ? Size(size.width, double.infinity)
          : size;
    }
    return size.width >= constraints.maxWidth
        ? Size(double.infinity, size.height)
        : size;
  }

  @override
  void performLayout() {
    runLayoutCallback();
    // The child is laid out once under the constraints of the preferred side,
    // the ones the final pass uses, so a scroll range never shrinks between
    // passes and a scrolled child keeps its offset. It lays out again only
    // when placement flips the side.
    final preferred = _anchor.placeFor(Size.zero);
    child!.layout(preferred.constraints, parentUsesSize: true);
    var placement = _anchor.placeFor(
      _sizeToPlace(child!.size, preferred.constraints, preferred.side),
      preferred: preferred.side,
    );
    if (placement.side != preferred.side) {
      child!.layout(placement.constraints, parentUsesSize: true);
      placement = _anchor.placeFor(child!.size, preferred: placement.side);
    }
    final info = _PlacementInfo.of(placement);
    if (info != _info) {
      _info = info;
      runLayoutCallback();
      child!.layout(placement.constraints, parentUsesSize: true);
    }
    (child!.parentData! as BoxParentData).offset = placement.origin;
  }
}
