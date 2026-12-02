import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart'
    show debugCheckNoComponentStyle;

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

  /// A solid filled triangle that scales with the size.
  fill,
}

/// Indicates that an element is **expandable** or that a **menu/dropdown
/// will appear** on interaction. The style variants control visual weight
/// to match the density of the surrounding UI.
///
/// Points [StratumCaretDirection.start] and [StratumCaretDirection.end] by
/// the ambient text direction, turns the short way when [direction]
/// changes, shows the new direction at once under reduced motion, and
/// stays out of the semantics tree: the owning component announces
/// expanded or collapsed.
///
/// ## Use when
///
/// - A control toggles open a dropdown, select menu, or disclosure
/// - An interactive element needs a directional affordance to signal
///   hidden content
///
/// ## Don't use when
///
/// - Navigation between pages or sections — use a dedicated arrow or
///   chevron icon instead
/// - Pagination or sequential movement — use directional arrows
/// - The element is purely decorative with no expand/collapse behavior
///
/// ## Related
///
/// - Use a chevron or arrow icon instead when indicating **navigation
///   direction** rather than expand/collapse
///
/// The base `color` picks the theme's `icon.color.<name>` token through
/// [resolveColor], else `icon.default.primary`; `red`, `green`, and `amber`
/// read `negative`, `positive`, and `warning`. The caret takes no
/// `state`, `feedbackState`, `loading`, or `windowSize`, since none of
/// them changes its look and no caret code reads a window size; its own
/// `customStyle` styles the square box, never the glyph.
class StratumCaret extends StratumStatefulWidget {
  const new({
    super.key,
    this.style = StratumCaretGlyph.regular,
    this.direction = StratumCaretDirection.down,
    super.size,
    this.customSize,
    super.color,
    this.customColor,
    super.themeMode,
    super.disabled,
    this.customStyle,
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
      boxOf: theme.component.caret.side,
      steps: WidgetSize.values,
    );
    final side = fit.height ?? theme.component.caret.side(fit.step);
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
/// down, scaled to and centered in the area it is given.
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

  /// Deflates the canvas before the glyph is measured and centered, so a
  /// `customStyle` margin leaves the glyph inside it instead of under it;
  /// resolved with the ambient text direction.
  final EdgeInsets margin;

  /// The glyph's own side in logical pixels: the glyph never grows past
  /// it in a larger box and scales down to a tighter canvas.
  final double side;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = margin.deflateRect(Offset.zero & size);
    // The Figma glyph in its 16 px frame, centered on the origin and
    // pointing down: a 10 x 5 chevron centerline or an 11 x 6 triangle with
    // rounded corners.
    // The points scale with the laid-out canvas, which a tighter ancestor
    // can shrink below the requested side; the line width never scales.
    final unit = math.min(side, rect.shortestSide) / 16;
    final paint = Paint()..color = color;
    final path = Path();
    switch (style) {
      case StratumCaretGlyph.fill:
        // Each corner is a 0.5 px arc between its two tangent points.
        const edge = 5.0;
        const topY = -2.5;
        const diagonalX = 5.354;
        const diagonalY = -1.646;
        const apexX = 0.354;
        const apexY = 3.354;
        final corner = Radius.circular(0.5 * unit);
        path
          ..moveTo(-edge * unit, topY * unit)
          ..lineTo(edge * unit, topY * unit)
          ..arcToPoint(
            Offset(diagonalX * unit, diagonalY * unit),
            radius: corner,
          )
          ..lineTo(apexX * unit, apexY * unit)
          ..arcToPoint(Offset(-apexX * unit, apexY * unit), radius: corner)
          ..lineTo(-diagonalX * unit, diagonalY * unit)
          ..arcToPoint(Offset(-edge * unit, topY * unit), radius: corner)
          ..close();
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
    canvas
      ..save()
      ..translate(rect.center.dx, rect.center.dy)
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
