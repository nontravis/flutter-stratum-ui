import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// How long an overlay takes to fade in.
const Duration overlayFadeInDuration = Duration(milliseconds: 150);

/// How long an overlay takes to fade out.
const Duration overlayFadeOutDuration = Duration(milliseconds: 75);

/// The size a menu starts at when it fades in, as a fraction of its full size.
const double menuFadeFromScale = 0.95;

/// Fades its child in while [isOpen] holds and out when it stops, then tells
/// its owner it is gone; with motion reduced it jumps.
///
/// Opening again during the fade-out reverses from the current opacity. A
/// [OverlayKind.menu] fade runs both ways on the theme's fast level, and a
/// [fromScale] below 1 grows the child from [scaleAlignment] alongside it.
class OverlayFade extends StatefulWidget {
  const new({
    super.key,
    required this.isOpen,
    required this.child,
    this.kind = OverlayKind.tooltip,
    this.fromScale = 1,
    this.scaleAlignment = Alignment.center,
    required this.onGone,
  });

  final ValueListenable<bool> isOpen;

  /// The kind of overlay, which decides the fade's timing.
  final OverlayKind kind;

  /// The size the child has while fully faded out, as a fraction of its size.
  final double fromScale;

  /// The point of the child that stays put while it scales.
  final Alignment scaleAlignment;
  final Widget child;

  /// Called after a frame once the fade-out is over, or at once when motion
  /// is reduced, while [isOpen] is still false.
  final VoidCallback onGone;

  @override
  State<OverlayFade> createState() => _OverlayFadeState();
}

class _OverlayFadeState extends State<OverlayFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: overlayFadeInDuration,
    reverseDuration: overlayFadeOutDuration,
  );
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOutSine,
  );
  bool _reducesMotion = false;
  bool _isFirstBuild = true;
  bool _isGoneQueued = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
    widget.isOpen.addListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducesMotion = context.reducesMotion;
    _applyDurations();
    if (_isFirstBuild) {
      _isFirstBuild = false;
      _follow();
    }
  }

  @override
  void didUpdateWidget(OverlayFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind) _applyDurations();
    if (oldWidget.isOpen != widget.isOpen) {
      oldWidget.isOpen.removeListener(_follow);
      widget.isOpen.addListener(_follow);
      _follow();
    }
  }

  void _applyDurations() {
    if (widget.kind == OverlayKind.menu) {
      final fast = StratumTheme.of(context).animation.fast.duration;
      _controller
        ..duration = fast ?? overlayFadeInDuration
        ..reverseDuration = fast ?? overlayFadeOutDuration;
    } else {
      _controller
        ..duration = overlayFadeInDuration
        ..reverseDuration = overlayFadeOutDuration;
    }
  }

  @override
  void dispose() {
    widget.isOpen.removeListener(_follow);
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _follow() {
    final isOpen = widget.isOpen.value;
    if (isOpen) _isGoneQueued = false;
    if (_reducesMotion) {
      _controller.value = isOpen ? 1 : 0;
      if (!isOpen) _tellGone();
    } else if (isOpen) {
      _controller.forward();
    } else if (_controller.isDismissed) {
      _tellGone();
    } else {
      _controller.reverse();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) _tellGone();
  }

  void _tellGone() {
    if (_isGoneQueued) return;
    _isGoneQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isGoneQueued || widget.isOpen.value) return;
      _isGoneQueued = false;
      widget.onGone();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.isOpen,
      builder: (context, isOpen, child) => !isOpen && _reducesMotion
          ? const SizedBox.shrink()
          : IgnorePointer(
              ignoring: !isOpen,
              child: ExcludeSemantics(
                excluding: !isOpen,
                child: FadeTransition(
                  opacity: _opacity,
                  alwaysIncludeSemantics: true,
                  child: widget.fromScale == 1
                      ? child
                      : ScaleTransition(
                          scale: Tween<double>(
                            begin: widget.fromScale,
                            end: 1,
                          ).animate(_opacity),
                          alignment: widget.scaleAlignment,
                          child: child,
                        ),
                ),
              ),
            ),
      child: widget.child,
    );
  }
}
