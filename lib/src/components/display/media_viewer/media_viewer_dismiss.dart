import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart'
    show
        DragEndDetails,
        DragStartDetails,
        DragUpdateDetails,
        PointerEvent,
        VerticalDragGestureRecognizer;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Draws a black ground, [child] above it, and [overlay] above both, and lets
/// a vertical drag pull [child] away.
///
/// The ground and the overlay fade as [child] leaves, so the screen under a
/// non-opaque route shows through. A release past a sixth of the height, or a
/// vertical fling, asks [onClose]; any other release settles [child] back by
/// the theme's motion, or at once when motion is reduced.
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
                  ..onStart = _onStart
                  ..onUpdate = _onUpdate
                  ..onEnd = _onEnd
                  ..onCancel = _settle;
              },
            ),
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          _height = constraints.maxHeight;
          return ValueListenableBuilder<double>(
            valueListenable: _offset,
            builder: (context, offset, _) {
              final ground = 1 - (offset.abs() / _height).clamp(0.0, 1.0);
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
                        opacity: ground,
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

  void _onStart(DragStartDetails details) => _ease.stop();

  void _onUpdate(DragUpdateDetails details) {
    _offset.value += details.primaryDelta ?? 0;
  }

  void _onEnd(DragEndDetails details) {
    final shouldClose = MediaViewerDismiss.shouldClose(
      offset: _offset.value,
      velocity: details.primaryVelocity ?? 0,
      height: _height,
    );
    if (shouldClose) {
      unawaited(_close());
    } else {
      _settle();
    }
  }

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

// Pure black in every mode: the theme's darkest surface is a gray, and the
// stage stays black in light mode too.
const Color _groundColor = Color(0xFF000000);
