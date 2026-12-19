import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart'
    show PointerEvent, VerticalDragGestureRecognizer;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws a black ground, [child] above it, and [overlay] above both, and lets
/// a vertical drag pull [child] away.
///
/// The ground and the overlay fade as [child] leaves. With the route the
/// ground fades over the whole open and close and the overlay over the second
/// half of the open and the first half of the close, so the screen under a
/// non-opaque route shows through. A
/// release past a sixth of the height, or a vertical fling, asks [onClose];
/// any other release settles [child] back by the theme's motion, or at once
/// when motion is reduced.
///
/// A drag that the item's own gesture wins, as a mouse drag or a touch drag
/// with a long first move, reaches the state through
/// [MediaViewerDismissState.dragBy].
class MediaViewerDismiss extends StatefulWidget {
  const new({
    super.key,
    required this.isEnabled,
    required this.child,
    this.overlay,
    required this.onClose,
  });

  /// The share of the height a drag must pass to close.
  static const double closeFraction = 1 / 6;

  /// The fling speed, in logical px per second, above which a fling closes.
  static const double flingVelocity = 650;

  /// Whether a drag may start now; false while the item is zoomed.
  final ValueGetter<bool> isEnabled;

  /// Closes the viewer; completes once the close was asked for.
  final Future<void> Function() onClose;

  /// The item the drag moves.
  final Widget child;

  /// The controls above [child]; they stay in place and fade.
  final Widget? overlay;

  /// Whether a release at [offset] and [velocity] closes, in a window
  /// [height] tall; a fling against the drag's own way does not.
  static bool shouldClose({
    required double offset,
    required double velocity,
    required double height,
  }) {
    if (offset.abs() > height * closeFraction) return true;
    return velocity.abs() > flingVelocity && velocity * offset >= 0;
  }

  @override
  State<MediaViewerDismiss> createState() => MediaViewerDismissState();
}

/// The state of [MediaViewerDismiss]: the drag's offset and its settle.
class MediaViewerDismissState extends State<MediaViewerDismiss>
    with SingleTickerProviderStateMixin {
  final _offset = ValueNotifier<double>(0);
  late final _ease = AnimationController(vsync: this)..addListener(_onEase);

  Duration _duration = Duration.zero;
  Curve _curve = Curves.easeInOutSine;
  double _settleFrom = 0;
  double _height = 1;

  /// How far [MediaViewerDismiss.child] sits from its place; positive is down.
  ValueListenable<double> get offset => _offset;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final level = StratumTheme.of(context).animation.normal;
    _duration = context.reducesMotion ? Duration.zero : durationOf(level);
    _curve = curveOf(level);
  }

  @override
  void dispose() {
    _ease.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        _EnabledVerticalDrag:
            GestureRecognizerFactoryWithHandlers<_EnabledVerticalDrag>(
              () => _EnabledVerticalDrag(widget.isEnabled),
              (recognizer) {
                recognizer
                  ..isEnabled = widget.isEnabled
                  ..onStart = (_) {
                    grab();
                  }
                  ..onUpdate = (details) {
                    dragBy(details.primaryDelta ?? 0);
                  }
                  ..onEnd = (details) {
                    release(details.primaryVelocity ?? 0);
                  }
                  ..onCancel = cancel;
              },
            ),
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          _height = constraints.maxHeight;
          final fade = MediaViewerRoute.fadeOf(context);
          return ListenableBuilder(
            listenable: Listenable.merge([_offset, fade]),
            builder: (context, _) {
              final offset = _offset.value;
              final drag = 1 - (offset.abs() / _height).clamp(0.0, 1.0);
              final ground = drag * fade.value;
              final chrome = drag * _chromeFade.transform(fade.value);
              return ContainerLayout(
                style: WidgetStyle(
                  backgroundColor: _groundColor.withValues(alpha: ground),
                ),
                child: StackLayout(
                  fit: StackFit.expand,
                  children: [
                    Transform.translate(
                      offset: Offset(0, offset),
                      child: widget.child,
                    ),
                    // The boundary keeps the controls' raster, so a drag
                    // frame changes only its alpha.
                    if (widget.overlay case final overlay?)
                      Opacity(
                        opacity: chrome,
                        child: RepaintBoundary(child: overlay),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Takes hold of the item for a drag the item's own gesture handed over;
  /// false while [MediaViewerDismiss.isEnabled] says no.
  bool grab() {
    if (!widget.isEnabled()) return false;
    _ease.stop();
    return true;
  }

  /// Moves the item by [dy], the drag's vertical distance on the screen.
  void dragBy(double dy) => _offset.value += dy;

  /// Closes or settles the item as the drag ends at [velocityY] logical px
  /// per second.
  void release(double velocityY) {
    final shouldClose = MediaViewerDismiss.shouldClose(
      offset: _offset.value,
      velocity: velocityY,
      height: _height,
    );
    if (shouldClose) {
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

  void _settle() {
    _settleFrom = _offset.value;
    if (_settleFrom == 0) return;
    if (_duration == Duration.zero) {
      _offset.value = 0;
      return;
    }
    _ease
      ..duration = _duration
      ..forward(from: 0);
  }

  void _onEase() {
    _offset.value = _settleFrom * (1 - _curve.transform(_ease.value));
  }
}

/// A vertical drag that joins the arena only while [isEnabled] says so.
class _EnabledVerticalDrag extends VerticalDragGestureRecognizer {
  new(this.isEnabled);

  ValueGetter<bool> isEnabled;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      isEnabled() && super.isPointerAllowed(event);
}

// The overlay's bands are 75% black: fading with the ground they would stack
// on a half-faded ground and read darker than it, so the overlay trails.
const double _chromeFadeStart = 0.5;

const Interval _chromeFade = Interval(
  _chromeFadeStart,
  1,
  curve: Curves.easeInOutSine,
);

// Pure black in every mode: the theme's darkest surface is a gray, and the
// stage stays black in light mode too.
const Color _groundColor = Color(0xFF000000);
