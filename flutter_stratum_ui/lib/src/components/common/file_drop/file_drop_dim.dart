import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_scope.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:meta/meta.dart';

/// The dim a [FileDropScope] lays over its page while a file drag is over it,
/// cut out at each enabled drop target.
///
/// It draws the theme's modal scrim color at the scrim opacity, with no blur,
/// fading in and out over the theme's fast duration on `easeInOutSine`, or at
/// once under reduced motion. It reads each target's area on every frame of the
/// drag and the fade, so a scroll moves the cutouts with their targets. With no
/// theme above, it draws nothing.
@internal
class FileDropDim extends StatefulWidget {
  const new({super.key, required this.scope});

  final FileDropScopeState scope;

  @override
  State<FileDropDim> createState() => _FileDropDimState();
}

class _FileDropDimState extends State<FileDropDim>
    with TickerProviderStateMixin {
  final ValueNotifier<int> _frames = ValueNotifier(0);
  late final Ticker _ticker = createTicker(_trackTargets);
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: Duration.zero,
  );
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _fade,
    curve: Curves.easeInOutSine,
  );
  List<RRect> _shapes = const [];
  bool _isThemed = false;
  bool _isShown = false;

  /// Repaints only when a target moved or resized since the last frame, so a
  /// drag that hovers still costs no paint.
  void _trackTargets(Duration elapsed) {
    final shapes = widget.scope.targetShapes.toList();
    if (listEquals(shapes, _shapes)) return;
    _shapes = shapes;
    _frames.value++;
  }

  void _syncSession() {
    if (!_isThemed) return;
    if (widget.scope.dragging.value) {
      if (!_ticker.isActive) _ticker.start();
      _fade.forward();
    } else {
      _fade.reverse();
    }
  }

  void _syncShown(AnimationStatus status) {
    final isShown = status != AnimationStatus.dismissed;
    if (!isShown) _ticker.stop();
    if (isShown == _isShown) return;
    setState(() => _isShown = isShown);
  }

  @override
  void initState() {
    super.initState();
    widget.scope.dragging.addListener(_syncSession);
    _fade.addStatusListener(_syncShown);
  }

  @override
  void dispose() {
    widget.scope.dragging.removeListener(_syncSession);
    _opacity.dispose();
    _fade
      ..removeStatusListener(_syncShown)
      ..dispose();
    _ticker.dispose();
    _frames.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.maybeOf(context);
    _isThemed = theme != null;
    if (theme == null) return const SizedBox.shrink();
    _fade.duration = context.reducesMotion
        ? Duration.zero
        : theme.animation.fast.duration;
    if (!_isShown) return const SizedBox.shrink();
    final base = theme.color.background.defaults.normalInverse;
    final color = base.withValues(alpha: base.a * theme.data.opacity.scrim);
    return RepaintBoundary(
      child: CustomPaint(
        painter: FileDropDimPainter(
          scope: widget.scope,
          color: color,
          opacity: _opacity,
          frames: _frames,
        ),
      ),
    );
  }
}

/// Fills the scope's rect minus the area of each of its enabled targets.
@internal
class FileDropDimPainter extends CustomPainter {
  new({
    required this.scope,
    required this.color,
    required this.opacity,
    required Listenable frames,
  }) : super(repaint: Listenable.merge([frames, opacity]));

  final FileDropScopeState scope;

  /// The dim at full fade.
  final Color color;

  /// The fade, from 0 to 1.
  final Animation<double> opacity;

  /// The alpha of the fill at this frame of the fade.
  @visibleForTesting
  double get fillAlpha => color.a * opacity.value;

  /// The area to dim: [size] minus the area of each enabled target.
  @visibleForTesting
  Path dimPath(Size size) {
    final cutouts = Path();
    scope.targetShapes.forEach(cutouts.addRRect);
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      cutouts,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity.value == 0) return;
    canvas.drawPath(
      dimPath(size),
      Paint()..color = color.withValues(alpha: fillAlpha),
    );
  }

  @override
  bool shouldRepaint(FileDropDimPainter oldDelegate) =>
      oldDelegate.scope != scope ||
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity;
}
