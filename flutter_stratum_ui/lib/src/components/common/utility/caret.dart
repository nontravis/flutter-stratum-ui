import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/caret/stratum_caret_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Which way a [StratumCaret] points.
///
/// [start] and [end] point to the leading and the trailing side of the
/// ambient [Directionality], so they mirror in a right-to-left app; [up]
/// and [down] never mirror. The Figma `Caret` set draws left to right, so
/// its `LEFT` variant is [start] and its `RIGHT` variant is [end].
enum StratumCaretDirection {
  /// Points up in either text direction.
  up,

  /// Points down in either text direction. The default.
  down,

  /// Points to the leading side of the text: left in a left-to-right app,
  /// right in a right-to-left app.
  start,

  /// Points to the trailing side of the text: right in a left-to-right
  /// app, left in a right-to-left app.
  end,
}

/// The glyph of a [StratumCaret], the Figma `🕶️ style` property, which
/// the caret's `style` parameter takes.
enum StratumCaretGlyph {
  /// A round-capped chevron line, 1.0 px wide at every size.
  light,

  /// The same chevron, 1.5 px wide at every size. The Figma and Dart
  /// default.
  regular,

  /// A solid filled triangle, 11 x 6 px at a 16 px side or more.
  fill,
}

/// Shows that a control opens a menu, dropdown, or disclosure when
/// activated, as in a select or an accordion trigger. To move to another
/// page or section, use an arrow icon instead. It stays out of the
/// semantics tree: the parent control announces expanded or collapsed.
class StratumCaret extends StratumStatefulWidget {
  const new({
    super.key,
    this.direction = StratumCaretDirection.down,
    this.customColor,
    this.style = StratumCaretGlyph.regular,
    super.color,
    super.size,
    this.customSize,
    super.disabled,
    super.themeMode,
    this.customStyle,
    this.metrics,
  }) : super(customWidth: customSize, customHeight: customSize);

  /// The side in logical px of both axes; null draws the step.
  final double? customSize;

  /// A [StratumCaretGlyph.light] or [StratumCaretGlyph.regular] chevron
  /// line, or a [StratumCaretGlyph.fill] triangle.
  final StratumCaretGlyph style;

  /// Which way the caret points; a change turns it the short way.
  final StratumCaretDirection direction;

  /// The glyph color, used as given; wins over `color`.
  final Color? customColor;

  /// The caret's own box style, which styles its square box, never the
  /// glyph; a type of its own, since the box shows only the fields it holds.
  final StratumCaretStyle? customStyle;

  /// Replaces the caret's own values for this instance; a custom size still
  /// wins over it.
  final StratumCaretMetrics? metrics;

  /// False: the caret is decorative and stays out of the semantics tree,
  /// so a disabled caret gets no disabled node.
  @override
  bool get contributesSemantics => false;

  @override
  State<StratumCaret> createState() => _StratumCaretState();
}

class _StratumCaretState extends State<StratumCaret> {
  /// The turn value: quarter turns clockwise from pointing down, summed
  /// over every turn, so a turn back unwinds the turn before it.
  int _quarterTurns = 0;

  /// The way of the last half turn: 1 clockwise, -1 counterclockwise, 0
  /// before the first one.
  int _halfTurnWay = 0;

  /// The direction of the last build; null before the first build.
  StratumCaretDirection? _direction;

  /// Whether the previous build read reduced motion on; null before the
  /// first build.
  bool? _wasReduced;

  /// Bumped on a false-to-true turn of reduced motion, used as
  /// `TweenAnimationBuilder`'s key: only that edge needs a fresh state
  /// that starts at the target angle with no animation. Turning reduced
  /// motion back off keeps the live state, whose `AnimatedWidgetBaseState`
  /// already restarts cleanly toward a new target, so a direction change
  /// in that same frame turns instead of jumping.
  int _reduceKey = 0;

  /// Moves the turn value to [direction] under [textDirection]; true when
  /// the glyph must show the new angle at once instead of turning to it.
  ///
  /// Runs in `build`, which sees a new `direction` and a new
  /// [Directionality] of one frame together. A new direction turns the
  /// shorter way, and a half turn the way opposite to the last half turn,
  /// the first one clockwise. With the direction unchanged, a
  /// text-direction flip moves a `start` or `end` glyph at once, and any
  /// other rebuild changes nothing.
  bool _follow(StratumCaretDirection direction, TextDirection textDirection) {
    final previous = _direction;
    _direction = direction;
    final difference =
        (_quarterTurnsOf(direction, textDirection) - _quarterTurns) % 4;
    if (difference == 0) return false;
    if (previous == null || previous == direction) {
      _quarterTurns += difference;
      return true;
    }
    switch (difference) {
      case 1:
        _quarterTurns += 1;
      case 3:
        _quarterTurns -= 1;
      case 2:
        _halfTurnWay = _halfTurnWay == 1 ? -1 : 1;
        _quarterTurns += 2 * _halfTurnWay;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final jump = _follow(widget.direction, textDirection);
    // Read on every build, so the MediaQuery dependency stays registered.
    final reduce = context.reducesMotion;
    final remount = reduce && _wasReduced == false;
    if (remount) _reduceKey++;
    _wasReduced = reduce;
    final theme = widget.resolveTheme(context);
    final motion = theme.animation.fast;
    // No bounds: the caret's instance style holds no min or max field, and
    // its width and height only grow the box past `side` below.
    final fit = widget.resolveBoxSize(
      context,
      boxOf: (step) => StratumCaretMetrics.of(step).side,
      steps: WidgetSize.values,
    );
    final side =
        fit.height ?? (widget.metrics ?? StratumCaretMetrics.of(fit.step)).side;
    final color = _color(context);
    // The caret reads no entry of the componentDefaults styles map; one
    // registered under StratumCaret is a mistake.
    assert(
      debugCheckNoComponentStyle(context, StratumCaret, StratumCaretStyle),
      'unreachable: debugCheckNoComponentStyle either returns true or throws',
    );
    // Its side x side default, then the app-wide box style under
    // StratumCaret in componentPartDefaults, then its own, field by field.
    final appWide = StratumComponentDefaults.partsOf<StratumCaretStyle>(
      context,
      StratumCaret,
    );
    final style = WidgetStyle(width: side, height: side)
        .merge(widget.withoutCustomSizeFields(appWide?.toWidgetStyle()))
        .merge(widget.customStyle?.toWidgetStyle());
    // A width or height grows the box past `side`, never below it; the
    // glyph keeps `side` and sits centered.
    final width = math.max(side, style.width ?? side);
    final height = math.max(side, style.height ?? side);
    final box = style.copyWith(width: width, height: height);
    // `customStyle`'s margin grows the box past `side`; resolved with the
    // ambient text direction so a directional margin (start/end) deflates
    // the right side under RTL.
    final margin = (style.margin ?? EdgeInsets.zero).resolve(textDirection);
    // A decorative glyph: the owning component announces expanded or collapsed.
    return ExcludeSemantics(
      // Declares the box's natural total size (the glyph plus its
      // margin), so a looser ambient parent neither shrinks nor grows it;
      // a tighter one still shrinks it by clamping this down.
      child: SizedBox(
        width: width + margin.horizontal,
        height: height + margin.vertical,
        // `Center` loosens whatever this got clamped to (including a
        // tighter ambient parent's clamp-up past a bigger one, the quirk
        // `BoxConstraints.enforce` has with two tight ranges) before it
        // reaches `ContainerLayout`'s own sizing below, so that sizing
        // answers from `side` and `margin` again instead of the clamped
        // value.
        child: Center(
          child: TweenAnimationBuilder<double>(
            // Keyed by `_reduceKey`, which only a false-to-true turn of
            // reduced motion bumps. Remounting under a new key builds a
            // fresh `TweenAnimationBuilder` state, which starts at its
            // tween's end value with no animation; turning reduced motion
            // back off leaves the key unchanged, so the live state survives
            // and a direction change in that same frame turns instead of
            // jumping.
            key: ValueKey(_reduceKey),
            tween: Tween<double>(end: _quarterTurns * math.pi / 2),
            // The theme's fast level on its standard curve; a level built
            // with no duration or curve takes none and easeInOutSine.
            // Reduced motion and a text-direction flip show the new angle
            // at once.
            duration: jump || reduce
                ? Duration.zero
                : motion.duration ?? Duration.zero,
            curve: motion.curve ?? Curves.easeInOutSine,
            // `ContainerLayout` turns the grown box and `customStyle`
            // into the final size. Passed as this builder's `child`
            // instead of being rebuilt inside it, so an animation frame
            // repaints only the glyph. Unlike the `LayoutBuilder` this
            // replaced, a `SizedBox` with a tight, bounded size answers
            // an intrinsic query directly, with no need to ask anything
            // below it (including this `CustomPaint` with a child), so
            // the caret lays out inside an `IntrinsicWidth` or
            // `IntrinsicHeight` ancestor.
            child: ContainerLayout(style: box),
            builder: (context, angle, child) => CustomPaint(
              // Foreground: painted after the box's own decoration, so a
              // `customStyle` background never hides the glyph. The
              // box's padding is applied deeper inside that decoration
              // and never reaches this canvas; `margin` is read above
              // instead, because it grows this canvas past `side` and the
              // painter must deflate it back out.
              foregroundPainter: CaretPainter(
                style: widget.style,
                color: color,
                angle: angle,
                margin: margin,
                side: side,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  /// `customColor`, else the base's named color in the icon group, else
  /// `icon.default.primary`.
  Color _color(BuildContext context) =>
      widget.customColor ??
      widget.resolveColor(
        context,
        (colors) => colors.icon.color,
        widget.resolveTheme(context).color.icon.defaults.primary,
      );
}

/// Quarter turns clockwise from pointing down that point [direction]
/// under [textDirection].
int _quarterTurnsOf(
  StratumCaretDirection direction,
  TextDirection textDirection,
) => switch (direction) {
  StratumCaretDirection.down => 0,
  StratumCaretDirection.up => 2,
  StratumCaretDirection.start => textDirection == TextDirection.ltr ? 1 : 3,
  StratumCaretDirection.end => textDirection == TextDirection.ltr ? 3 : 1,
};

/// Paints one caret glyph, turned [angle] radians clockwise from pointing
/// down, centered in the area it is given at the size it has in a 16 px
/// square at most, the glyph half a unit past the center.
///
/// Library-internal: `utility.dart` hides it; tests read its fields.
class CaretPainter extends CustomPainter {
  const new({
    required this.style,
    required this.color,
    required this.angle,
    this.margin = EdgeInsets.zero,
    this.side = double.infinity,
  });

  /// The glyph: a chevron line or a triangle.
  final StratumCaretGlyph style;

  /// The glyph color.
  final Color color;

  /// Radians clockwise from pointing down.
  final double angle;

  /// Deflates the canvas before the glyph's square is measured and
  /// centered, so a `customStyle` margin leaves the glyph inside it instead
  /// of under it; resolved with the ambient text direction.
  final EdgeInsets margin;

  /// The caret's side in logical pixels: a side past 16 grows only the box,
  /// and a smaller side or tighter canvas scales the glyph down.
  final double side;

  /// The Figma frame side the glyph is drawn in; the glyph never grows past it.
  static const double _glyphFrame = 16;

  /// The side of the small frame, whose chevron the design draws apart: 7 by
  /// 3.5 along the centerline, 1 px wide, flat-capped, centered in its frame.
  @visibleForTesting
  static const double smallFrame = 12;

  /// The `fill` triangle, down-pointing and centered on the origin: the
  /// 10 x 5 centerline triangle grown by a `0.5 * unit` round corner, so its
  /// bounds are 11 x 6 times [unit].
  @visibleForTesting
  static Path fillPath(double unit) {
    final radius = 0.5 * unit;
    final corners = [
      Offset(-5 * unit, -2.5 * unit),
      Offset(5 * unit, -2.5 * unit),
      Offset(0, 2.5 * unit),
    ];
    // The axis-aligned point of each corner's arc, in the corners' order
    // after the first: each corner is drawn as two arcs split there, so no
    // curve control point leaves the glyph's own bounds.
    const peaks = [Offset(1, 0), Offset(0, 1), Offset(-1, 0)];
    final path = Path();
    for (var i = 0; i < corners.length; i++) {
      final from = corners[i];
      final to = corners[(i + 1) % corners.length];
      final edge = to - from;
      final outward = Offset(edge.dy, -edge.dx) / edge.distance * radius;
      if (i == 0) {
        path.moveTo(from.dx + outward.dx, from.dy + outward.dy);
      }
      path.lineTo(to.dx + outward.dx, to.dy + outward.dy);
      final next = corners[(i + 2) % corners.length] - to;
      final nextOutward = Offset(next.dy, -next.dx) / next.distance * radius;
      path
        ..arcToPoint(to + peaks[i] * radius, radius: Radius.circular(radius))
        ..arcToPoint(to + nextOutward, radius: Radius.circular(radius));
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = margin.deflateRect(Offset.zero & size);
    // The Figma glyph in its 16 px frame, centered on the origin and
    // pointing down: a 10 x 5 chevron centerline or an 11 x 6 triangle with
    // rounded corners.
    // The glyph keeps its 16 px size in a larger box and scales down only
    // when the side or the laid-out canvas, which a tighter ancestor can
    // shrink, is under 16 px; the line width never scales.
    final unit =
        math.min(_glyphFrame, math.min(side, rect.shortestSide)) / _glyphFrame;
    final paint = Paint()..color = color;
    final path = Path();
    final isSmall = side <= smallFrame && style != StratumCaretGlyph.fill;
    switch (style) {
      case StratumCaretGlyph.fill:
        path.addPath(fillPath(unit), Offset.zero);
      case StratumCaretGlyph.light || StratumCaretGlyph.regular when isSmall:
        // The small chevron scales down only with a tighter canvas, and its
        // line width never scales.
        final small =
            math.min(smallFrame, math.min(side, rect.shortestSide)) /
            smallFrame;
        path
          ..moveTo(-3.5 * small, -1.75 * small)
          ..lineTo(0, 1.75 * small)
          ..lineTo(3.5 * small, -1.75 * small);
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.butt
          ..strokeJoin = StrokeJoin.miter;
      case StratumCaretGlyph.light || StratumCaretGlyph.regular:
        path
          ..moveTo(-5 * unit, -2.5 * unit)
          ..lineTo(0, 2.5 * unit)
          ..lineTo(5 * unit, -2.5 * unit);
        // Round caps and joins give the Figma outline boxes: 11 x 6 at
        // 1.0 px and 11.5 x 6.5 at 1.5 px.
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = style == StratumCaretGlyph.light ? 1.0 : 1.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    }
    // The Figma glyph sits half a unit off its square's center: down at
    // 0 and pi, right at the quarter turns. The offset follows the turn
    // angle in screen space, so it is physical in either text direction.
    final shift = isSmall ? 0.0 : unit / 2;
    canvas
      ..save()
      ..translate(
        rect.center.dx + shift * math.sin(angle).abs(),
        rect.center.dy + shift * math.cos(angle).abs(),
      )
      ..rotate(angle)
      ..drawPath(path, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(CaretPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.color != color ||
      oldDelegate.angle != angle ||
      oldDelegate.margin != margin ||
      oldDelegate.side != side;
}
