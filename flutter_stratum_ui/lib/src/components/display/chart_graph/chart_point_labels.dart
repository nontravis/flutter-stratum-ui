import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_pin.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_pins.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The radius of a pinned dot, its ring not counted.
const double _dotRadius = 5;

/// The space from the middle of a dot to the box of its words.
const double _dotGap = 9;

final StratumTextStyle _wordsStyle = StratumTextStyle.body.s12.medium;

/// The dot of a pinned label and the size of its words, before they are placed.
@internal
class PointLabelBox {
  const new({required this.dot, required this.text});

  final Offset dot;
  final Size text;
}

/// One pinned label, placed. A null [text] is a label whose words hide.
@internal
class PlacedPointLabel {
  const new({required this.dot, required this.text, required this.isAbove});

  final Offset dot;
  final Rect? text;
  final bool isAbove;
}

/// Places [labels], whatever their order, clear of each other and of [taken];
/// returns them in the order given.
///
/// Every x runs from the plot's start edge. The words stand [gap] px above
/// their dot, or below it when they do not fit above or meet something there;
/// with no clear side they hide. The earliest label chooses first. Words that
/// meet a box of [avoided], or the dot of another label, [dotRadius] px with
/// its ring, take the other side when it is clear, and never hide for it.
@internal
List<PlacedPointLabel> placePointLabels(
  List<PointLabelBox> labels, {
  required Size plot,
  required double gap,
  required double dotRadius,
  List<Rect> taken = const [],
  List<Rect> avoided = const [],
}) {
  final byTime = [for (var i = 0; i < labels.length; i++) i]
    ..sort((a, b) {
      final order = labels[a].dot.dx.compareTo(labels[b].dot.dx);
      return order != 0 ? order : a.compareTo(b);
    });
  final placed = <int, PlacedPointLabel>{};
  for (final index in byTime) {
    placed[index] = _place(
      labels[index],
      plot: plot,
      gap: gap,
      taken: [...taken, for (final label in placed.values) ?label.text],
      avoided: [
        ...avoided,
        for (final (other, label) in labels.indexed)
          if (other != index)
            Rect.fromCircle(center: label.dot, radius: dotRadius),
      ],
    );
  }
  return [for (var i = 0; i < labels.length; i++) ?placed[i]];
}

PlacedPointLabel _place(
  PointLabelBox label, {
  required Size plot,
  required double gap,
  required List<Rect> taken,
  required List<Rect> avoided,
}) {
  Rect wordsAt(bool isAbove) =>
      _wordsRect(label.dot, label.text, plot, gap, isAbove: isAbove);
  final fitting = [
    for (final isAbove in [true, false])
      if (wordsAt(isAbove) case Rect(:final top, :final bottom)
          when top >= 0 && bottom <= plot.height)
        isAbove,
  ];
  final clear = [
    for (final isAbove in fitting)
      if (!taken.any(wordsAt(isAbove).overlaps)) isAbove,
  ];
  final side =
      clear
          .where((isAbove) => !avoided.any(wordsAt(isAbove).overlaps))
          .firstOrNull ??
      clear.firstOrNull;
  return PlacedPointLabel(
    dot: label.dot,
    text: side == null ? null : wordsAt(side),
    isAbove: side ?? fitting.firstOrNull ?? true,
  );
}

/// The box of words [size] in size by [dot], slid inside the sides of [plot].
Rect _wordsRect(
  Offset dot,
  Size size,
  Size plot,
  double gap, {
  required bool isAbove,
}) {
  final lastLeft = math.max<double>(0, plot.width - size.width);
  return Offset(
        (dot.dx - size.width / 2).clamp(0.0, lastLeft),
        isAbove ? dot.dy - gap - size.height : dot.dy + gap,
      ) &
      size;
}

/// Places the labels of [pins], its values at rest, in [plot], as
/// [placePointLabels] does.
@internal
List<PlacedPointLabel> placeChartPins(
  BuildContext context,
  ChartPins pins, {
  required Size plot,
  List<Rect> taken = const [],
  List<Rect> avoided = const [],
  ThemeMode? themeMode,
}) {
  final padding = _wordsPadding(context, themeMode);
  Size sizeOf(ChartPin pin) {
    final text = chartTextLayout(
      context,
      text: pin.label.text,
      style: _wordsStyle.build(context),
      maxWidth: math.max(0, plot.width - padding.horizontal),
      maxLines: 1,
    ).size;
    // Whole px, so rounding never cuts the last letter.
    final box = padding.inflateSize(
      Size(text.width.ceilToDouble(), text.height),
    );
    return Size(math.min(box.width, plot.width), box.height);
  }

  return placePointLabels(
    [
      for (final pin in pins.pins)
        PointLabelBox(dot: _dotOf(pins, pin, plot), text: sizeOf(pin)),
    ],
    plot: plot,
    gap: _dotGap,
    dotRadius: _ringRadius(context, themeMode),
    taken: taken,
    avoided: avoided,
  );
}

Offset _dotOf(ChartPins pins, ChartPin pin, Size plot) {
  final place = pins.placeOf(pin);
  return Offset(place.dx * plot.width, place.dy * plot.height);
}

/// The radius of a pinned dot with its ring.
double _ringRadius(BuildContext context, ThemeMode? themeMode) =>
    _dotRadius + StratumTheme.of(context, themeMode: themeMode).border.lg;

EdgeInsets _wordsPadding(BuildContext context, ThemeMode? themeMode) {
  final space = StratumTheme.of(context, themeMode: themeMode).space;
  return EdgeInsets.symmetric(horizontal: space.xs3, vertical: space.xs5);
}

/// The pinned labels of a chart over its plot, [plot] in size: a dot on each
/// point and its words above or below it.
///
/// The dots move with the lines when [pins] change. The words stay on the side
/// [placed] gives them, taken from the values at rest, so none jumps on the
/// way. Every dot lies over the words. Right-to-left text mirrors them all.
///
/// Internal: no barrel exports this file.
class ChartPointLabels extends StatelessWidget {
  const new({
    super.key,
    required this.pins,
    required this.placed,
    required this.plot,
    required this.duration,
    required this.curve,
    this.themeMode,
  });

  final ChartPins pins;

  /// The places of the labels of [pins] at rest, in the same order.
  final List<PlacedPointLabel> placed;
  final Size plot;
  final Duration duration;
  final Curve curve;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<ChartPins>(
    tween: _PinsTween(end: pins),
    duration: duration,
    curve: curve,
    builder: (context, moved, _) => StackLayout(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        for (final (index, pin) in pins.pins.indexed)
          if (placed[index] case PlacedPointLabel(:final text?, :final isAbove))
            _words(
              pin,
              _wordsRect(
                _dotOf(moved, pin, plot),
                text.size,
                plot,
                _dotGap,
                isAbove: isAbove,
              ),
            ),
        for (final pin in pins.pins)
          _dot(context, pin, _dotOf(moved, pin, plot)),
      ],
    ),
  );

  Widget _words(ChartPin pin, Rect box) => PositionedDirectional(
    start: box.left,
    top: box.top,
    width: box.width,
    height: box.height,
    child: ChartPointWords(
      text: pin.label.text,
      color: pin.label.color,
      themeMode: themeMode,
    ),
  );

  Widget _dot(BuildContext context, ChartPin pin, Offset center) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final border = theme.color.border.color;
    final radius = _ringRadius(context, themeMode);
    return PositionedDirectional(
      start: center.dx - radius,
      top: center.dy - radius,
      width: radius * 2,
      height: radius * 2,
      child: CustomPaint(
        painter: _DotPainter(
          color: switch (pin.label.color) {
            StratumTrendColor.positive => border.positive,
            StratumTrendColor.negative => border.negative,
            StratumTrendColor.neutral => border.gray,
          },
          ringColor: theme.color.background.defaults.normal,
        ),
      ),
    );
  }
}

/// The words of a pinned label in their box, on one line that ends in an
/// ellipsis when cut.
///
/// Internal: no barrel exports this file.
class ChartPointWords extends StatelessWidget {
  const new({
    super.key,
    required this.text,
    required this.color,
    this.themeMode,
  });

  final String text;
  final StratumTrendColor color;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final colors = theme.color;
    final background = colors.background.subtle;
    final border = colors.border.subtle;
    final (textColor, fill, stroke) = switch (color) {
      StratumTrendColor.positive => (
        colors.text.color.positive,
        background.positive,
        border.positive,
      ),
      StratumTrendColor.negative => (
        colors.text.color.negative,
        background.negative,
        border.negative,
      ),
      StratumTrendColor.neutral => (
        colors.text.defaults.primary,
        background.gray,
        border.gray,
      ),
    };
    return ContainerLayout(
      style: WidgetStyle(
        padding: _wordsPadding(context, themeMode),
        backgroundColor: fill,
        border: Border.all(color: stroke),
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _wordsStyle.color(textColor).build(context),
      ),
    );
  }
}

/// Moves [ChartPins] between two states.
class _PinsTween extends Tween<ChartPins> {
  new({required ChartPins super.end});

  @override
  ChartPins lerp(double t) => ChartPins.lerp(begin ?? end!, end!, t);

  /// Holds the points of [end] at 0 too, where a plain tween returns [begin],
  /// which can lack the point a new pin stands on.
  @override
  ChartPins transform(double t) => lerp(t);
}

/// Paints a dot inside a ring that fills the box.
class _DotPainter extends CustomPainter {
  const new({required this.color, required this.ringColor});

  final Color color;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas
      ..drawCircle(center, size.shortestSide / 2, Paint()..color = ringColor)
      ..drawCircle(center, _dotRadius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DotPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.ringColor != ringColor;
}
