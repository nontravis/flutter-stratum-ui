import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/animations/shared_element/drag_to_close.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws a black ground, [child] above it, and [overlay] above both, and lets
/// a vertical drag pull [child] away, in either direction, on [DragToClose].
///
/// The ground and the overlay fade as [child] leaves. With the route the
/// ground fades over the whole open and close and the overlay over the second
/// half of the open and the first half of the close, so the screen under a
/// non-opaque route shows through. [DragToClose] decides the release: past its
/// limit it pops the route, and [child] keeps its place for the close flight to
/// leave from; any other release settles [child] back.
///
/// A drag that the item's own gesture wins, as a mouse drag or a touch drag
/// with a long first move, reaches the state through
/// [MediaViewerDismissState.dragBy], and ends by the same rule.
class MediaViewerDismiss extends StatefulWidget {
  const new({
    super.key,
    required this.isEnabled,
    required this.child,
    this.overlay,
    this.stageBuilder,
    this.onMouseTaken,
    required this.onClose,
  });

  /// Whether a drag may start now; false while the item is zoomed.
  final ValueGetter<bool> isEnabled;

  /// Closes the viewer; completes once the close was asked for.
  final Future<void> Function() onClose;

  /// The item the drag moves.
  final Widget child;

  /// The controls above [child]; they stay in place and fade.
  final Widget? overlay;

  /// Wraps [child] and [overlay] together below the drag, for a gesture that
  /// covers both and wins a sideways drag before this one.
  final Widget Function(Widget stage)? stageBuilder;

  /// Runs as the drag takes the mouse press of a pointer.
  final ValueChanged<int>? onMouseTaken;

  @override
  State<MediaViewerDismiss> createState() => MediaViewerDismissState();
}

/// The state of [MediaViewerDismiss]: the drag's offset and its settle.
class MediaViewerDismissState extends State<MediaViewerDismiss> {
  final _pose = _ViewerPose();

  Duration _duration = Duration.zero;
  Curve _curve = Curves.easeInOutSine;
  double _height = 1;

  /// How far [MediaViewerDismiss.child] sits from its place; positive is down.
  ValueListenable<double> get offset => _pose;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final level = StratumTheme.of(context).animation.normal;
    _duration = context.reducesMotion ? Duration.zero : durationOf(level);
    _curve = curveOf(level);
  }

  @override
  void dispose() {
    _pose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _height = constraints.maxHeight;
        final fade = MediaViewerRoute.fadeOf(context);
        final wrap = widget.stageBuilder ?? (stage) => stage;
        return ListenableBuilder(
          listenable: Listenable.merge([_pose, fade]),
          builder: (context, _) {
            final drag = _pose.ground;
            final ground = drag * fade.value;
            final chrome = drag * _chromeFade.transform(fade.value);
            final groundColor = _groundColor.withValues(alpha: ground);
            return SystemBarFill(
              color: groundColor,
              child: ContainerLayout(
                style: WidgetStyle(backgroundColor: groundColor),
                // The drag covers the controls too, so a drag that starts on
                // them closes as well; they sit still against it.
                child: DragToCloseScope(
                  pose: _pose,
                  onMouseTaken: widget.onMouseTaken,
                  child: DragToClose(
                    direction: DragToCloseDirection.both,
                    isEnabled: widget.isEnabled,
                    child: wrap(
                      StackLayout(
                        fit: StackFit.expand,
                        children: [
                          widget.child,
                          // The boundary keeps the controls' raster, so a drag
                          // frame changes only its alpha.
                          if (widget.overlay case final overlay?)
                            Transform.translate(
                              offset: Offset(0, -_pose.offset),
                              child: MediaViewerBandOpacity(
                                opacity: chrome,
                                child: Opacity(
                                  opacity: chrome,
                                  child: RepaintBoundary(child: overlay),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Takes hold of the item for a drag the item's own gesture handed over;
  /// false while [MediaViewerDismiss.isEnabled] says no or the route opens or
  /// closes, as for a drag [DragToClose] takes.
  bool grab() {
    final isAtRest = ModalRoute.of(context)?.animation?.isCompleted ?? true;
    if (!isAtRest || !widget.isEnabled()) return false;
    _pose.stopSettle();
    return true;
  }

  /// Moves the item by [dy], the drag's vertical distance on the screen.
  void dragBy(double dy) => _moveTo(_pose.offset + dy);

  /// Closes or settles the item as the drag ends at [velocityY] logical px
  /// per second.
  void release(double velocityY) {
    final shouldClose = DragToClose.shouldClose(
      offset: _pose.offset,
      velocity: velocityY,
      height: _height,
    );
    if (shouldClose && widget.isEnabled()) {
      unawaited(_close());
    } else {
      _settle();
    }
  }

  /// Settles the item back, as a drag that is no longer a close.
  void cancel() => _settle();

  /// Asks to close; the item keeps its place for the hero to leave from, and
  /// settles back only when the route stays, as a `PopScope` may keep it.
  Future<void> _close() async {
    await widget.onClose();
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) _settle();
  }

  void _settle() =>
      _pose.settle(duration: _duration, curve: _curve, moveTo: _moveTo);

  void _moveTo(double offset) {
    _pose.hold(
      offset: offset,
      scale: 1,
      ground: 1 - dragShareOf(offset, _height),
    );
  }
}

/// The pose the viewer's drag holds: the item only moves, never shrinks, and
/// [value] is how far it sits from its place.
class _ViewerPose extends DragToClosePose implements ValueListenable<double> {
  @override
  double get value => offset;

  @override
  void hold({
    required double offset,
    required double scale,
    required double ground,
  }) => super.hold(offset: offset, scale: 1, ground: ground);
}

// The overlay's bands are translucent black: fading with the ground they would
// stack on a half-faded ground and read darker than it, so the overlay trails.
const double _chromeFadeStart = 0.5;

const Interval _chromeFade = Interval(
  _chromeFadeStart,
  1,
  curve: Curves.easeInOutSine,
);

// Pure black in every mode: the theme's darkest surface is a gray, and the
// stage stays black in light mode too.
const Color _groundColor = Color(0xFF000000);
