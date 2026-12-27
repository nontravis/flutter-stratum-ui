import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_end.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_plate_ink.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/backdrop_root.dart';
import 'package:flutter_stratum_ui/src/components/common/style/bent_radius.dart';
import 'package:flutter_stratum_ui/src/components/common/style/inner_shadow_split.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';

/// Wraps the styled box of an [AnimatedStyledBox] with the style of the
/// current animation frame; see [AnimatedStyledBox.boxBuilder].
typedef StyledBoxBuilder = Widget Function(WidgetStyle style, Widget box);

/// Puts the padded content of an [AnimatedStyledBox] into a scroll view;
/// see [AnimatedStyledBox.scrollBuilder].
typedef StyledScrollBuilder = Widget Function(Widget content);

/// Paints a [WidgetStyle] around [child] and animates between styles.
///
/// A style that still carries `.at()` window-size overrides is resolved
/// for the nearest window size scope before it is tweened; a style with
/// none reads no window size.
///
/// Duration and curve come from the target style's
/// [WidgetStyle.animationStyle]; a null value applies the new style in the
/// same frame. A null curve uses the theme's `standard` curve, else the
/// package default's [Curves.easeInOutSine].
/// `AnimationStyle.reverseDuration` and `reverseCurve` are not used.
///
/// When `context.reducesMotion` is true, size, spacing, and alignment jump
/// to the new style while colors, gradients, images, borders, radius,
/// shadows, blur, and opacity still fade over the full duration. The fade
/// keeps its duration on every platform, because the controller uses
/// [AnimationBehavior.preserve].
///
/// A box whose target style has an opaque fill ends the media ground around
/// it for its [child].
///
/// Inside a modal layout, a box with no [transform] bends the corners of
/// its fill, border, shadows, blur clip, and own clip near a modal corner
/// at paint time; its hit test keeps its own radius.
class AnimatedStyledBox extends StatefulWidget {
  const new({
    super.key,
    this.ratio,
    this.transform,
    this.transformAlignment,
    this.boxBuilder,
    this.scrollBuilder,
    this.alignContent = true,
    this.child,
    this.style,
    this.onEnd,
  });

  final WidgetStyle? style;

  /// Width divided by height. Shapes the child, or, with a
  /// [scrollBuilder], the viewport: the visible frame takes the ratio and
  /// the content scrolls inside it.
  final double? ratio;
  final Matrix4? transform;
  final AlignmentGeometry? transformAlignment;

  /// Called when a style animation completes. A zero-duration change
  /// completes synchronously inside `didUpdateWidget`, so a `setState`
  /// inside [onEnd] during an instant change throws.
  final VoidCallback? onEnd;

  /// Wraps the box after its size constraints and before its margin,
  /// transform, and opacity.
  ///
  /// Receives the style of the current animation frame. The result keeps
  /// its State when wrappers above it come and go.
  final StyledBoxBuilder? boxBuilder;

  /// Wraps the padded content in a scroll view inside the box.
  ///
  /// Fill, border, radius, shadow, and blur stay in place while the padding
  /// and the child scroll. With a border radius and no `clipBehavior` in the
  /// style, the box clips the viewport to its corners with
  /// [Clip.antiAlias].
  final StyledScrollBuilder? scrollBuilder;

  /// Whether [WidgetStyle.alignment] builds an [Align] around the child.
  ///
  /// False leaves the alignment to the child, which then receives the
  /// padded area's constraints unchanged: `ContainerLayout.fit` hands it
  /// to a [FittedBox].
  final bool alignContent;
  final Widget? child;

  @override
  State<AnimatedStyledBox> createState() => _AnimatedStyledBoxState();
}

class _AnimatedStyledBoxState extends State<AnimatedStyledBox>
    with SingleTickerProviderStateMixin {
  final GlobalKey _childKey = GlobalKey(debugLabel: 'AnimatedStyledBox.child');
  final GlobalKey _boxKey = GlobalKey(debugLabel: 'AnimatedStyledBox.box');
  late final GlobalKey _scrollKey = GlobalKey(
    debugLabel: 'AnimatedStyledBox.scroll',
  );

  late final AnimationController _controller = AnimationController(
    // Set before every forward; a resolved duration needs context.
    duration: Duration.zero,
    animationBehavior: AnimationBehavior.preserve,
    vsync: this,
  );
  late CurvedAnimation _animation = CurvedAnimation(
    parent: _controller,
    curve: _curve,
  );
  late final _WidgetStyleTween _style = _WidgetStyleTween(
    begin: _target,
    end: _target,
  );

  /// The widget's style resolved for the nearest window size scope when
  /// it still carries `.at()` overrides, so the tween only ever sees a
  /// resolved style; a style with none reads no window size.
  WidgetStyle get _target =>
      widget.style?.resolvedIn(context) ?? const WidgetStyle();

  /// Duration and curve come from the resolved target style, so a
  /// retarget that crosses into a size override also picks up that
  /// override's [WidgetStyle.animationStyle].
  Duration get _duration => _target.animationStyle?.duration ?? Duration.zero;

  Curve get _curve => _target.animationStyle?.curve ?? _themeCurve;

  /// The `standard` curve of the theme above, read in
  /// [didChangeDependencies]; every level of a theme uses it.
  Curve _themeCurve = _packageCurve;

  /// The nearest modal layout's shape, read in [didChangeDependencies];
  /// null outside a modal layout.
  ModalShapeScope? _modalShape;

  static final Curve _packageCurve =
      StratumAnimation.packageDefault.defaultStyle.curve!;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_handleTick)
      ..addStatusListener(_handleStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _themeCurve =
        StratumThemeApplication.maybeOf(context)
            ?.animation
            .defaultStyle
            .curve ??
        _packageCurve;
    _modalShape = ModalShapeScope.maybeOf(context);
    _syncCurve();
    // The window size scope above notifies with no new widget when the
    // window crosses a breakpoint, so a style with overrides retargets here.
    _retarget();
  }

  @override
  void didUpdateWidget(AnimatedStyledBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncCurve();
    _controller.duration = _duration;
    _retarget();
  }

  /// Animates from the current frame to [_target] when the target moved,
  /// with size, spacing, and alignment jumping under reduced motion.
  void _retarget() {
    final target = _target;
    if (target == _style.end) return;
    var begin = _style.evaluate(_animation);
    if (context.reducesMotion) begin = _jumpGeometry(begin, to: target);
    _style
      ..begin = begin
      ..end = target;
    _syncCurve();
    _controller.duration = _duration;
    _controller.forward(from: 0);
  }

  /// Replaces the curved animation when [_curve] changed.
  void _syncCurve() {
    if (_animation.curve == _curve) return;
    _animation.dispose();
    _animation = CurvedAnimation(parent: _controller, curve: _curve);
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleTick() => setState(() {});

  void _handleStatus(AnimationStatus status) {
    if (status.isCompleted) widget.onEnd?.call();
  }

  /// [from] with the size, spacing, and alignment of [to], so those fields
  /// stay at their target while the rest of the style fades.
  static WidgetStyle _jumpGeometry(
    WidgetStyle from, {
    required WidgetStyle to,
  }) {
    return from.copyWith(
      width: to.width,
      height: to.height,
      minWidth: to.minWidth,
      maxWidth: to.maxWidth,
      minHeight: to.minHeight,
      maxHeight: to.maxHeight,
      padding: to.padding,
      margin: to.margin,
      alignment: to.alignment,
    );
  }

  @override
  Widget build(BuildContext context) => _buildBox(_style.evaluate(_animation));

  Widget _buildBox(WidgetStyle style) {
    final child = widget.child;
    final modalShape = widget.transform == null ? _modalShape : null;
    final bends = modalShape != null;
    final blur = style.backgroundBlur;
    // Wrappers above the child come and go with the style. The GlobalKey
    // makes Flutter move the child's element instead of rebuilding it, so
    // the child keeps its State.
    Widget current = KeyedSubtree(
      key: _childKey,
      child: child ?? const SizedBox.shrink(),
    );
    if (_endsGround()) current = MediaGroundEnd(child: current);

    final ratio = widget.ratio;
    final scrollBuilder = widget.scrollBuilder;
    // Without a scroll view the ratio shapes the content; with one it
    // shapes the viewport, below.
    if (ratio != null && scrollBuilder == null) {
      current = AspectRatio(aspectRatio: ratio, child: current);
    }
    final alignment = style.alignment;
    if (alignment != null && widget.alignContent) {
      current = Align(alignment: alignment, child: current);
    }
    final padding = style.padding;
    if (padding != null) {
      current = Padding(padding: padding, child: current);
    }
    if (scrollBuilder != null) {
      current = KeyedSubtree(key: _scrollKey, child: scrollBuilder(current));
    }
    final foregroundBlur = style.foregroundBlur;
    if (foregroundBlur != null && child != null) {
      current = ImageFiltered(imageFilter: foregroundBlur.blur, child: current);
    }
    if (blur != null) {
      final marked = insideLayers(style.dropShadow);
      final inner = marked.isEmpty
          ? style.innerShadow
          : [...?style.innerShadow, ...marked];
      current = _decorated(
        StyleDecoration(
          color: style.backgroundColor,
          gradient: style.backgroundGradient,
          image: style.backgroundImage,
          borderRadius: style.borderRadius,
          innerShadow: inner,
        ),
        bends: bends,
        child: current,
      );
      current = BackdropReader(
        child: BackdropFilter.grouped(filter: blur.blur, child: current),
      );
    }
    current = _clip(
      style,
      hasBlur: blur != null,
      scrolls: scrollBuilder != null,
      bends: bends,
      child: current,
    );
    if (blur != null) {
      final outside = outsideLayers(style.dropShadow);
      if (outside.isNotEmpty) {
        current = _decorated(
          StyleDecoration(
            borderRadius: style.borderRadius,
            dropShadow: outside,
          ),
          bends: bends,
          child: current,
        );
      }
    } else if (_hasBackground(style)) {
      current = _decorated(
        StyleDecoration(
          color: style.backgroundColor,
          gradient: style.backgroundGradient,
          image: style.backgroundImage,
          borderRadius: style.borderRadius,
          dropShadow: style.dropShadow,
          innerShadow: style.innerShadow,
        ),
        bends: bends,
        child: current,
      );
    }
    if (_hasForeground(style)) {
      current = _decorated(
        BoxDecoration(
          color: style.foregroundColor,
          gradient: style.foregroundGradient,
          image: style.foregroundImage,
          border: style.border,
          borderRadius: style.borderRadius,
        ),
        position: DecorationPosition.foreground,
        bends: bends,
        child: current,
      );
    }
    if (ratio != null && scrollBuilder != null) {
      current = AspectRatio(aspectRatio: ratio, child: current);
    }
    final constraints = _constraints(style);
    if (constraints != null) {
      current = ConstrainedBox(constraints: constraints, child: current);
    }
    final boxBuilder = widget.boxBuilder;
    if (boxBuilder != null) {
      current = KeyedSubtree(key: _boxKey, child: boxBuilder(style, current));
    }
    // Inside the margin, so its size is the painted box, and above the
    // box builder, so every painter below it shares its one radius.
    if (modalShape != null) {
      current = BentRadius(scope: modalShape, child: current);
    }
    final margin = style.margin;
    if (margin != null) {
      current = Padding(padding: margin, child: current);
    }
    final transform = widget.transform;
    if (transform != null) {
      current = Transform(
        transform: transform,
        alignment: widget.transformAlignment,
        child: current,
      );
    }
    final opacity = style.opacity;
    if (opacity != null && opacity < 1) {
      current = Opacity(opacity: opacity, child: current);
    }
    return current;
  }

  /// Asked of the target style, never of a frame between two styles.
  bool _endsGround() =>
      endsMediaGround(_style.end!) &&
      // A route opened from a plate carries its color, and no ground.
      (mediaGroundOf(context) != null ||
          MediaPlateInk.maybeOf(context) != null);

  static bool _hasBackground(WidgetStyle style) =>
      style.backgroundColor != null ||
      style.backgroundGradient != null ||
      style.backgroundImage != null ||
      (style.dropShadow?.isNotEmpty ?? false) ||
      (style.innerShadow?.isNotEmpty ?? false);

  static bool _hasForeground(WidgetStyle style) =>
      style.foregroundColor != null ||
      style.foregroundGradient != null ||
      style.foregroundImage != null ||
      style.border != null;

  /// A [DecoratedBox] of [decoration], bending at paint time when [bends].
  static Widget _decorated(
    Decoration decoration, {
    DecorationPosition position = DecorationPosition.background,
    required bool bends,
    required Widget child,
  }) {
    if (bends) {
      return BentDecoratedBox(
        decoration: decoration,
        position: position,
        child: child,
      );
    }
    return DecoratedBox(
      decoration: decoration,
      position: position,
      child: child,
    );
  }

  /// The one clip of the box: when a blur is set, when
  /// [WidgetStyle.clipBehavior] asks for it, or when a rounded box scrolls.
  ///
  /// A blur is always clipped, because an unclipped `BackdropFilter` blurs
  /// everything up to the nearest ancestor clip. A rounded scrolling box
  /// clips with [Clip.antiAlias], which adds no save layer; the scroll view
  /// keeps its own rectangular clip inside it. When [bends], a square box's
  /// corner can round, so its default clip is anti-aliased too.
  static Widget _clip(
    WidgetStyle style, {
    required bool hasBlur,
    required bool scrolls,
    required bool bends,
    required Widget child,
  }) {
    final radius = style.borderRadius;
    final requested =
        style.clipBehavior ??
        (scrolls && radius != null ? Clip.antiAlias : Clip.none);
    if (!hasBlur && requested == Clip.none) return child;
    final behavior = requested != Clip.none
        ? requested
        : (radius == null && !bends ? Clip.hardEdge : Clip.antiAlias);
    if (bends) {
      return BentClipRRect(
        borderRadius: radius ?? BorderRadius.zero,
        clipBehavior: behavior,
        child: child,
      );
    }
    if (radius == null) {
      return ClipRect(clipBehavior: behavior, child: child);
    }
    return ClipRRect(
      borderRadius: radius,
      clipBehavior: behavior,
      child: child,
    );
  }

  /// Same rules as `Container`: min and max win over width and height.
  ///
  /// The range is normalized first, because min and max animate on their
  /// own and can cross mid-animation.
  static BoxConstraints? _constraints(WidgetStyle style) {
    final hasRange =
        style.minWidth != null ||
        style.maxWidth != null ||
        style.minHeight != null ||
        style.maxHeight != null;
    var constraints = hasRange
        ? BoxConstraints(
            minWidth: style.minWidth ?? 0,
            maxWidth: style.maxWidth ?? double.infinity,
            minHeight: style.minHeight ?? 0,
            maxHeight: style.maxHeight ?? double.infinity,
          ).normalize()
        : null;
    if (style.width != null || style.height != null) {
      constraints =
          constraints?.tighten(width: style.width, height: style.height) ??
          BoxConstraints.tightFor(width: style.width, height: style.height);
    }
    return constraints;
  }
}

class _WidgetStyleTween extends Tween<WidgetStyle> {
  new({super.begin, super.end});

  @override
  WidgetStyle lerp(double t) => WidgetStyle.lerp(begin, end, t)!;
}
