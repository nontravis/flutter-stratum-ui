import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_width.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';

/// The stroke width of the placeholder line, as the chart's own lines draw.
const double _lineWidth = 2;

/// The placeholder line's points: x across the plot and y down it, each from
/// 0 to 1.
const List<Offset> _linePoints = [
  Offset(0, 0.7),
  Offset(0.18, 0.5),
  Offset(0.36, 0.62),
  Offset(0.56, 0.28),
  Offset(0.78, 0.45),
  Offset(1, 0.18),
];

/// The placeholder rod heights as a share of the plot's height, first rod
/// first.
const List<double> _barHeights = [0.4, 0.65, 0.5, 0.8, 0.55, 0.7, 0.45];

/// The share of the sweep that a shimmer band takes at its darkest point,
/// from the band's start: the ramp the skeleton shimmer draws.
const double _bandPeak = 2 / 3;

/// The loading plot of a line chart: one placeholder line with round caps in
/// the skeleton colors, over the grid the frame keeps.
///
/// The skeleton shimmer sweeps along it at constant speed; it holds on the
/// plain first skeleton color while `context.reducesMotion` is true.
///
/// Internal: no barrel exports this file.
class ChartLoadingLine extends StatefulWidget {
  const new({super.key, this.themeMode});

  final ThemeMode? themeMode;

  @override
  State<ChartLoadingLine> createState() => _ChartLoadingLineState();
}

class _ChartLoadingLineState extends State<ChartLoadingLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final cycle = theme.component.skeleton.shimmerDuration;
    if (context.reducesMotion || cycle == Duration.zero) {
      _controller.stop();
      return;
    }
    if (_controller.duration != cycle || !_controller.isAnimating) {
      _controller.duration = cycle;
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: widget.themeMode);
    final control = theme.color.background.control;
    return ExcludeSemantics(
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _LinePainter(
            sweep: _controller.drive(CurveTween(curve: Curves.linear)),
            moving: _controller.isAnimating,
            base: control.skeletonLoading1,
            dark: control.skeletonLoading2,
            band: theme.component.skeleton.shimmerBand,
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  new({
    required this.sweep,
    required this.moving,
    required this.base,
    required this.dark,
    required this.band,
  }) : super(repaint: sweep);

  final Animation<double> sweep;
  final bool moving;
  final Color base;
  final Color dark;
  final double band;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _lineWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = base;
    if (moving) paint.shader = _shader(Offset.zero & size);
    canvas.drawPath(_path(size), paint);
  }

  /// The gradient with its band at the sweep's place: from one band before
  /// the start to one plot width on, as the skeleton shimmer runs.
  Shader _shader(Rect bounds) {
    final travel = lerpDouble(-band, 1, sweep.value)!;
    return LinearGradient(
      colors: [base, dark, base],
      stops: [0, band * _bandPeak, band],
      transform: GradientTranslation(bounds.width * travel),
    ).createShader(bounds, textDirection: TextDirection.ltr);
  }

  Path _path(Size size) {
    const inset = _lineWidth / 2;
    Offset at(Offset point) => Offset(
      point.dx * size.width,
      inset + point.dy * (size.height - _lineWidth),
    );
    final first = at(_linePoints.first);
    final path = Path()..moveTo(first.dx, first.dy);
    for (var index = 1; index < _linePoints.length; index++) {
      final from = at(_linePoints[index - 1]);
      final to = at(_linePoints[index]);
      final middle = (from.dx + to.dx) / 2;
      path.cubicTo(middle, from.dy, middle, to.dy, to.dx, to.dy);
    }
    return path;
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      moving != oldDelegate.moving ||
      base != oldDelegate.base ||
      dark != oldDelegate.dark ||
      band != oldDelegate.band;
}

/// Slides a gradient along x by [dx] logical px.
class GradientTranslation extends GradientTransform {
  const new(this.dx);

  final double dx;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(dx, 0, 0);
}

/// The loading plot of a bar chart: placeholder rods standing on the
/// bottom of the plot in the skeleton look, rounded at the top only like the
/// bar and as wide as a drawn bar in the same place, all on one shimmer.
///
/// The shimmer holds still while `context.reducesMotion` is true.
///
/// Internal: no barrel exports this file.
class ChartLoadingBars extends StatelessWidget {
  const new({
    super.key,
    required this.radius,
    required this.maxBarWidth,
    this.themeMode,
  });

  /// The corner radius of a rod.
  final double radius;

  /// The widest a rod draws, in logical px.
  final double maxBarWidth;

  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) => SkeletonZone(
    themeMode: themeMode,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final slot = constraints.maxWidth / _barHeights.length;
        final rod = chartBarWidth(slot, maxWidth: maxBarWidth);
        return ExcludeSemantics(
          child: SizedBox.expand(
            child: RowLayout(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final share in _barHeights)
                  _Rod(
                    radius: radius,
                    width: rod,
                    height: constraints.maxHeight * share,
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// A placeholder rod of [width] and [height], rounded at its top only: the
/// shape rounds every corner, so it draws one [radius] taller and the rod's
/// own bounds cut the rounded bottom off.
class _Rod extends StatelessWidget {
  const new({required this.radius, required this.width, required this.height});

  final double radius;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: 0,
        maxHeight: height + radius,
        child: SkeletonShape(
          radius: radius,
          width: width,
          height: height + radius,
        ),
      ),
    ),
  );
}
