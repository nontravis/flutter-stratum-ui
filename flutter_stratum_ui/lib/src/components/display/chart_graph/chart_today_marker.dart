import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_text_height.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The thickness of the dashed today line.
const double _lineThickness = 1;

/// The length of each dash and of each gap between dashes.
const double _dashLength = 4;

/// The side of the square that holds the arrowhead at the line's end.
const double _arrowSize = 6;

/// The length from the line's end to a card on the line, arrowhead included.
const double _leadLength = 10;

/// The length of the joint from the line's end to a card below or above it.
const double _jointLength = 12;

/// How far the card's lines overlap when the day sits under the label.
const double _stackOverlap = 2;

/// The room a width may miss by through rounding and still count as fitting.
const double _fitTolerance = 0.01;

/// The opacity of the node's label over its text color.
const double _labelOpacity = 0.8;

TextStyle _labelStyle(BuildContext context, ThemeMode? themeMode) {
  final text = StratumTheme.of(context, themeMode: themeMode).color.text;
  return StratumTextStyle.body.s12.medium
      .color(text.defaults.primary.withValues(alpha: _labelOpacity))
      .build(context);
}

TextStyle _dayStyle(BuildContext context, ThemeMode? themeMode) {
  final text = StratumTheme.of(context, themeMode: themeMode).color.text;
  return StratumTextStyle.body.s10.regular
      .color(text.defaults.secondary)
      .build(context);
}

/// The space between the card's edge and its texts, its border inside it.
EdgeInsets _cardPadding(BuildContext context, ThemeMode? themeMode) {
  final space = StratumTheme.of(context, themeMode: themeMode).space;
  return EdgeInsets.symmetric(horizontal: space.xs2, vertical: space.xs4);
}

/// The height of the card's two texts in one row on a shared baseline, each
/// given as its [first] or [second] height and baseline.
double _rowHeight(_TextLine first, _TextLine second) =>
    math.max(first.baseline, second.baseline) +
    math.max(first.height - first.baseline, second.height - second.baseline);

/// The height of the card's second text under its first.
double _stackHeight(double first, double second) =>
    first - _stackOverlap + second;

/// One text's height and alphabetic baseline.
class _TextLine {
  const new({required this.height, required this.baseline});

  final double height;
  final double baseline;
}

/// Whether a card [rowWidth] wide fits after a line [reach] long in a plot
/// [plotWidth] wide.
bool _fitsOnLine(double reach, double rowWidth, double plotWidth) =>
    reach + _leadLength + rowWidth <= plotWidth + _fitTolerance;

/// The size of the today card in one row, and with its day under its label.
@internal
class ChartTodayCardSizes {
  const new({required this.row, required this.stacked});

  final Size row;
  final Size stacked;
}

/// The [box] of the today card, its x from the plot's start edge, and whether
/// it follows the line, else sits below or above it.
@internal
class ChartTodayCardPlace {
  const new({required this.box, required this.isOnLine});

  final Rect box;
  final bool isOnLine;
}

/// Where the today card stands in [plot], its x from the start edge.
///
/// [position] is today's place along the period and [baseline] the zero row's
/// down the plot, each from 0 to 1. A card on the line may reach [bottomRoom]
/// px under the plot, and one off it ends [joinInset] px past the line's end.
@internal
ChartTodayCardPlace chartTodayCardRect({
  required Size plot,
  required Size row,
  required Size stacked,
  required double position,
  required double baseline,
  required double bottomRoom,
  required double joinInset,
}) {
  final reach = position * plot.width;
  final y = baseline * plot.height;
  if (!_fitsOnLine(reach, row.width, plot.width)) {
    return ChartTodayCardPlace(
      box: _offLine(stacked, plot, reach, y, joinInset),
      isOnLine: false,
    );
  }
  final top = _inside(y - row.height / 2, row.height, plot.height + bottomRoom);
  return ChartTodayCardPlace(
    box: Offset(reach + _leadLength, top) & row,
    isOnLine: true,
  );
}

/// The card's place below the line, or above it with no room below, or, with
/// room on neither side, inside the plot on the roomier side.
Rect _offLine(Size card, Size plot, double reach, double y, double joinInset) {
  final below = y + _jointLength;
  final above = y - _jointLength - card.height;
  final fitsBelow = below + card.height <= plot.height + _fitTolerance;
  final top = fitsBelow || (above < -_fitTolerance && y < plot.height / 2)
      ? below
      : above;
  final lastLeft = math.max<double>(0, plot.width - card.width);
  final left = (reach + joinInset - card.width).clamp(0.0, lastLeft);
  return Offset(left, _inside(top, card.height, plot.height)) & card;
}

/// [top] moved so a box [height] tall stays inside [room]. A box taller than
/// that starts at the top.
double _inside(double top, double height, double room) =>
    top.clamp(0.0, math.max(0.0, room - height));

/// Where a chart marks today: the [date] inside the period from [from] to
/// [to], named by [label] or, when it is null, by the built-in today word.
///
/// Days count, not instants: the time of day of each date is ignored, so a
/// today with a time on the period's last day is still inside it. When
/// [slots] equals the number of days in the period, today sits at the center
/// of its day's slot, as a bar chart with one bar a day draws it; else it sits
/// at its date's place along the period. With a [drawnSpan], as the line chart
/// sets, today sits at the start of its day over that span instead.
///
/// Internal: no barrel exports this file.
class ChartToday {
  const new({
    required this.date,
    required this.from,
    required this.to,
    this.drawnSpan,
    this.label,
    this.slots,
    this.themeMode,
  });

  final DateTime date;
  final DateTime from;
  final DateTime to;

  /// The span a line chart draws, when it is not the days from [from] to [to].
  final LineChartSpan? drawnSpan;
  final String? label;
  final int? slots;
  final ThemeMode? themeMode;

  /// Whether [date] lies in the period, both ends included.
  bool get isInPeriod =>
      !_day(date).isBefore(_day(from)) && !_day(date).isAfter(_day(to));

  /// The word that names today: [label], else the built-in one.
  String wordOf(BuildContext context) =>
      label ?? builtInLabelsOf(context).chartToday;

  /// The weekday and day of [date] in [context]'s locale.
  String dayOf(BuildContext context) =>
      chartWeekdayDayLabel(date, builtInLocaleOf(context));

  /// The words the card shows, as one phrase, or null when [date] lies
  /// outside the period and no card is drawn.
  String? readingOf(BuildContext context) =>
      isInPeriod ? '${wordOf(context)} ${dayOf(context)}' : null;

  /// The least height of a plot [plotWidth] wide that keeps the card off the
  /// date rows, measured before it lays out; 0 when no card is drawn.
  ///
  /// A card on the line also has [bottomRoom] under the plot.
  double plotHeightFor(
    BuildContext context, {
    required double plotWidth,
    required double bottomRoom,
  }) {
    if (!isInPeriod) return 0;
    final sizes = cardSizesFor(context, plotWidth: plotWidth);
    return _fitsOnLine(position * plotWidth, sizes.row.width, plotWidth)
        ? sizes.row.height - bottomRoom
        : sizes.stacked.height;
  }

  /// Where the card stands in [plot], its x from the start edge, measured
  /// before it lays out; null when no card is drawn.
  Rect? cardRectFor(
    BuildContext context, {
    required Size plot,
    required double baseline,
    required double bottomRoom,
  }) {
    if (!isInPeriod) return null;
    final sizes = cardSizesFor(context, plotWidth: plot.width);
    return chartTodayCardRect(
      plot: plot,
      row: sizes.row,
      stacked: sizes.stacked,
      position: position,
      baseline: baseline,
      bottomRoom: bottomRoom,
      joinInset: StratumTheme.of(context, themeMode: themeMode).space.xs2,
    ).box;
  }

  /// The card's size in one row, and stacked in a plot [plotWidth] wide, as
  /// its texts measure before it lays out.
  ChartTodayCardSizes cardSizesFor(
    BuildContext context, {
    required double plotWidth,
  }) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final padding = _cardPadding(context, themeMode);
    TextPainter painterOf(String text, TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: chartDrawnStyle(context, style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      textHeightBehavior: DefaultTextHeightBehavior.maybeOf(context),
    )..layout();
    final label = painterOf(wordOf(context), _labelStyle(context, themeMode));
    final day = painterOf(dayOf(context), _dayStyle(context, themeMode));
    final [first, second] = [
      for (final painter in [label, day])
        _TextLine(
          height: painter.height,
          baseline: painter.computeDistanceToActualBaseline(
            TextBaseline.alphabetic,
          ),
        ),
    ];
    final row = Size(
      label.width + theme.space.xs4 + day.width,
      _rowHeight(first, second),
    );
    final textWidth = math.max<double>(0, plotWidth - padding.horizontal);
    label.layout(maxWidth: textWidth);
    day.layout(maxWidth: textWidth);
    final stacked = Size(
      math.max(label.width, day.width),
      _stackHeight(label.height, day.height),
    );
    label.dispose();
    day.dispose();
    return ChartTodayCardSizes(
      row: padding.inflateSize(row),
      stacked: padding.inflateSize(stacked),
    );
  }

  /// Where [date] sits from 0 at the start to 1 at the end of the period.
  double get position {
    final span = drawnSpan;
    if (span != null) return span.dayPosition(date);
    final days = _days(_day(from), _day(to)) + 1;
    if (slots == days) return (_days(_day(from), _day(date)) + 0.5) / days;
    return xOf(_day(date), _day(from), _day(to));
  }

  static DateTime _day(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  static int _days(DateTime from, DateTime to) => to.difference(from).inDays;
}

/// The today marker over a plot: a dashed line along the zero row from
/// [lineLead] before the plot's start edge to today's place in the period,
/// then a card naming today, or nothing when today lies outside the period.
///
/// The card follows an arrowhead on the line. With no room up to the plot's
/// end edge it sits below the line, or above it when the plot has no room
/// below, joined by a short vertical line, and ends a little past that line.
/// It stays inside the plot, except that a card on the line may reach
/// [bottomRoom] below it and a card taller than the plot runs past its bottom,
/// and one wider than the plot starts at the start edge.
///
/// [baseline] is the zero row's place from 0 at the top of the plot to 1 at
/// the bottom. Right-to-left text mirrors the whole marker.
///
/// Internal: no barrel exports this file.
class ChartTodayMarker extends StatelessWidget {
  const new({
    super.key,
    required this.today,
    required this.baseline,
    this.bottomRoom = 0,
    this.lineLead = 0,
  });

  final ChartToday today;
  final double baseline;

  /// The free height under the plot, down to the bottom date row.
  final double bottomRoom;

  /// How far before the plot's start edge the line starts.
  final double lineLead;

  @override
  Widget build(BuildContext context) {
    if (!today.isInPeriod) return const SizedBox.shrink();
    final theme = StratumTheme.of(context, themeMode: today.themeMode);
    return _TodayLayout(
      position: today.position,
      baseline: baseline,
      bottomRoom: bottomRoom,
      lineLead: lineLead,
      joinInset: theme.space.xs2,
      cornerRadius: theme.radius.sm,
      color: theme.color.border.muted.gray,
      textDirection: Directionality.of(context),
      children: [
        ChartTodayLine(themeMode: today.themeMode),
        ChartTodayNode(
          label: today.wordOf(context),
          description: today.dayOf(context),
          themeMode: today.themeMode,
        ),
      ],
    );
  }
}

/// Lays out the line and then the card of the today marker, and paints what
/// joins them.
class _TodayLayout extends MultiChildRenderObjectWidget {
  const new({
    required this.position,
    required this.baseline,
    required this.bottomRoom,
    required this.lineLead,
    required this.joinInset,
    required this.cornerRadius,
    required this.color,
    required this.textDirection,
    required super.children,
  });

  final double position;
  final double baseline;
  final double bottomRoom;
  final double lineLead;
  final double joinInset;

  /// The card's corner radius.
  final double cornerRadius;
  final Color color;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTodayLayout(this);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderTodayLayout renderObject,
  ) {
    renderObject.marker = this;
  }
}

class _SlotParentData extends ContainerBoxParentData<RenderBox>;

class _RenderTodayLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotParentData> {
  new(this._marker);

  _TodayLayout _marker;

  set marker(_TodayLayout value) {
    _marker = value;
    markNeedsLayout();
  }

  /// Whether the card follows the line, else sits below or above it.
  bool _isOnLine = true;

  Rect _card = Rect.zero;

  bool get _isRtl => _marker.textDirection == TextDirection.rtl;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SlotParentData) {
      child.parentData = _SlotParentData();
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final line = firstChild!;
    final card = lastChild!;
    final reach = _marker.position * size.width;
    final y = _marker.baseline * size.height;
    final length = math.max<double>(0, reach + _marker.lineLead);
    line.layout(BoxConstraints.tight(Size(length, _lineThickness)));
    _place(
      line,
      Rect.fromLTWH(-_marker.lineLead, y - _lineThickness / 2, length, 0),
    );

    final rowWidth = card.getMaxIntrinsicWidth(double.infinity);
    // The card lays its lines in one row only when given that width.
    card.layout(
      _fitsOnLine(reach, rowWidth, size.width)
          ? BoxConstraints(minWidth: rowWidth, maxWidth: rowWidth)
          : BoxConstraints(maxWidth: size.width),
      parentUsesSize: true,
    );
    final place = chartTodayCardRect(
      plot: size,
      row: Size(rowWidth, card.size.height),
      stacked: card.size,
      position: _marker.position,
      baseline: _marker.baseline,
      bottomRoom: _marker.bottomRoom,
      joinInset: _marker.joinInset,
    );
    _card = place.box;
    _isOnLine = place.isOnLine;
    _place(card, _card);
  }

  /// Places [child] at [rect], given from the start edge.
  void _place(RenderBox child, Rect rect) {
    final left = _isRtl ? size.width - rect.left - rect.width : rect.left;
    (child.parentData! as _SlotParentData).offset = Offset(left, rect.top);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final line = firstChild!;
    final card = lastChild!;
    context.paintChild(line, offset + _offsetOf(line));
    _paintJoin(context.canvas, offset);
    context.paintChild(card, offset + _offsetOf(card));
  }

  Offset _offsetOf(RenderBox child) =>
      (child.parentData! as _SlotParentData).offset;

  /// Paints the arrowhead and lead to a card on the line, else the joint to a
  /// card off it, when the card does not cover the line's end. A lead or
  /// joint that meets a rounded corner runs on behind the card, which paints
  /// over it, so no gap shows.
  void _paintJoin(Canvas canvas, Offset offset) {
    final reach = _marker.position * size.width;
    final y = _marker.baseline * size.height;
    Offset at(double fromStart, double top) =>
        offset + Offset(_isRtl ? size.width - fromStart : fromStart, top);
    final paint = Paint()
      ..color = _marker.color
      ..strokeWidth = _lineThickness;
    final radius = _marker.cornerRadius;
    double behind(double toEdge) => toEdge < radius ? radius : 0;
    if (_isOnLine) {
      final leadEnd =
          reach +
          _leadLength +
          behind(math.min(y - _card.top, _card.bottom - y));
      final head = [
        at(reach, y - _arrowSize / 2),
        at(reach + _arrowSize, y),
        at(reach, y + _arrowSize / 2),
      ];
      canvas
        ..drawPath(
          Path()..addPolygon(head, true),
          Paint()..color = _marker.color,
        )
        ..drawLine(at(reach + _arrowSize, y), at(leadEnd, y), paint);
      return;
    }
    final depth = behind(math.min(reach - _card.left, _card.right - reach));
    if (_card.top > y) {
      canvas.drawLine(at(reach, y), at(reach, _card.top + depth), paint);
    } else if (_card.bottom < y) {
      canvas.drawLine(at(reach, _card.bottom - depth), at(reach, y), paint);
    }
  }
}

/// The dashed line of the today marker, filling the width it is given, its
/// dashes running from the start edge.
///
/// Internal: no barrel exports this file.
class ChartTodayLine extends StatelessWidget {
  const new({super.key, this.themeMode});

  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    return CustomPaint(
      painter: _DashPainter(
        theme.color.border.muted.gray,
        Directionality.of(context),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const new(this.color, this.textDirection);

  final Color color;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _lineThickness;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += _dashLength * 2) {
      final end = x + _dashLength < size.width ? x + _dashLength : size.width;
      Offset at(double fromStart) => Offset(
        textDirection == TextDirection.rtl ? size.width - fromStart : fromStart,
        y,
      );
      canvas.drawLine(at(x), at(end), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.textDirection != textDirection;
}

/// The node of the today marker: a small card with the [label] and the
/// [description] of the day, in one row when its least width is that row's
/// width, else the description under the label.
///
/// Internal: no barrel exports this file.
class ChartTodayNode extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    required this.description,
    this.themeMode,
  });

  final String label;
  final String description;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    return ContainerLayout(
      style: WidgetStyle(
        padding: _cardPadding(context, themeMode),
        backgroundColor: theme.color.background.defaults.normal,
        border: Border.all(color: theme.color.border.muted.gray),
        borderRadius: BorderRadius.circular(theme.radius.sm),
        dropShadow: theme.shadow.level1,
      ),
      // The card's look is fixed: a host's line limit or wrapping never
      // reaches its texts, so the date rows are measured for what it draws.
      child: DefaultTextStyle(
        style: DefaultTextStyle.of(context).style,
        child: _CardTexts(
          gap: theme.space.xs4,
          textDirection: Directionality.of(context),
          children: [
            _text(label, _labelStyle(context, themeMode)),
            _text(description, _dayStyle(context, themeMode)),
          ],
        ),
      ),
    );
  }

  /// Its own overflow, since a host's text style can carry one.
  Widget _text(String text, TextStyle style) =>
      Text(text, style: style, softWrap: true, overflow: TextOverflow.clip);
}

/// Lays two texts in one row on a shared baseline, [gap] apart, when its
/// least width takes the row, else the second under the first, their ends
/// aligned.
class _CardTexts extends MultiChildRenderObjectWidget {
  const new({
    required this.gap,
    required this.textDirection,
    required super.children,
  });

  final double gap;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCardTexts(gap, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderCardTexts renderObject,
  ) {
    renderObject
      ..gap = gap
      ..textDirection = textDirection
      ..markNeedsLayout();
  }
}

class _RenderCardTexts extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotParentData> {
  new(this.gap, this.textDirection);

  double gap;
  TextDirection textDirection;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SlotParentData) {
      child.parentData = _SlotParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    firstChild!.getMinIntrinsicWidth(height),
    lastChild!.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height) +
      gap +
      lastChild!.getMaxIntrinsicWidth(height);

  @override
  void performLayout() {
    final first = firstChild!;
    final second = lastChild!;
    final isRow =
        constraints.minWidth >=
        computeMaxIntrinsicWidth(double.infinity) - _fitTolerance;
    final bounds = isRow
        ? const BoxConstraints()
        : BoxConstraints(maxWidth: constraints.maxWidth);
    first.layout(bounds, parentUsesSize: true);
    second.layout(bounds, parentUsesSize: true);
    size = constraints.constrain(
      isRow ? _row(first, second) : _stack(first, second),
    );
  }

  Size _row(RenderBox first, RenderBox second) {
    final width = first.size.width + gap + second.size.width;
    double baselineOf(RenderBox child) =>
        child.getDistanceToBaseline(TextBaseline.alphabetic)!;
    _TextLine lineOf(RenderBox child) =>
        _TextLine(height: child.size.height, baseline: baselineOf(child));
    final baseline = math.max(baselineOf(first), baselineOf(second));
    final isRtl = textDirection == TextDirection.rtl;
    for (final (child, start) in [
      (first, 0.0),
      (second, width - second.size.width),
    ]) {
      final top = baseline - baselineOf(child);
      _offsetOf(child, isRtl ? width - start - child.size.width : start, top);
    }
    return Size(width, _rowHeight(lineOf(first), lineOf(second)));
  }

  Size _stack(RenderBox first, RenderBox second) {
    final width = math.max(first.size.width, second.size.width);
    final isRtl = textDirection == TextDirection.rtl;
    double endAligned(RenderBox child) => isRtl ? 0 : width - child.size.width;
    final secondTop = first.size.height - _stackOverlap;
    _offsetOf(first, endAligned(first), 0);
    _offsetOf(second, endAligned(second), secondTop);
    return Size(width, _stackHeight(first.size.height, second.size.height));
  }

  void _offsetOf(RenderBox child, double left, double top) =>
      (child.parentData! as _SlotParentData).offset = Offset(left, top);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
