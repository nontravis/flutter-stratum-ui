import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_period.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The thickness of the dashed today line.
const double _lineThickness = 1;

/// The length of each dash and of each gap between dashes.
const double _dashLength = 4;

/// The length of the pointer from the node down to the zero row.
const double _pointerLength = 12;

/// The opacity of the node's label over its text color.
const double _labelOpacity = 0.8;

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

/// The today marker over a plot: a dashed line along the zero row from the
/// start edge to a node at today's place in the period, or nothing when
/// today lies outside it.
///
/// [baseline] is the zero row's place from 0 at the top of the plot to 1 at
/// the bottom. The start edge and the node follow the text direction, so
/// right-to-left text mirrors both.
///
/// Internal: no barrel exports this file.
class ChartTodayMarker extends StatelessWidget {
  const new({super.key, required this.today, required this.baseline});

  final ChartToday today;
  final double baseline;

  @override
  Widget build(BuildContext context) {
    if (!today.isInPeriod) return const SizedBox.shrink();
    final locale = builtInLocaleOf(context);
    final label = today.label ?? builtInLabelsOf(context).chartToday;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final reach = today.position * constraints.maxWidth;
        final top = baseline * constraints.maxHeight;
        final theme = StratumTheme.of(context, themeMode: today.themeMode);
        return StackLayout(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: 0,
              top: top - _lineThickness / 2,
              width: reach,
              height: _lineThickness,
              child: ChartTodayLine(themeMode: today.themeMode),
            ),
            PositionedDirectional(
              start: reach - _lineThickness / 2,
              top: top - _pointerLength,
              width: _lineThickness,
              height: _pointerLength,
              child: ContainerLayout(
                style: WidgetStyle(
                  backgroundColor: theme.color.border.muted.gray,
                ),
              ),
            ),
            CustomSingleChildLayout(
              delegate: _NodeDelegate(
                anchor: Offset(
                  isRtl ? constraints.maxWidth - reach : reach,
                  top,
                ),
              ),
              child: ChartTodayNode(
                label: label,
                description: chartWeekdayDayLabel(today.date, locale),
                themeMode: today.themeMode,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The left edge of a box [width] wide centered on [anchorX] and kept inside
/// a plot [plotWidth] wide; a box wider than the plot sits at 0.
///
/// Internal: no barrel exports this file.
double centeredLeft(double anchorX, double width, double plotWidth) {
  final room = plotWidth - width;
  return (anchorX - width / 2).clamp(0.0, room < 0 ? 0.0 : room);
}

/// Places the node above its [anchor] on the zero row, centered on it and
/// kept inside the plot, so the node never passes an edge while the pointer
/// stays at the anchor; with no room above the anchor, the node sits at the
/// top of the plot, over the pointer.
class _NodeDelegate extends SingleChildLayoutDelegate {
  const new({required this.anchor});

  /// The anchor in the plot's own coordinates, from its left edge.
  final Offset anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final room = size.height - childSize.height;
    return Offset(
      centeredLeft(anchor.dx, childSize.width, size.width),
      (anchor.dy - _pointerLength - childSize.height).clamp(
        0.0,
        room < 0 ? 0.0 : room,
      ),
    );
  }

  @override
  bool shouldRelayout(_NodeDelegate oldDelegate) =>
      oldDelegate.anchor != anchor;
}

/// The dashed line of the today marker, filling the width it is given.
///
/// Internal: no barrel exports this file.
class ChartTodayLine extends StatelessWidget {
  const new({super.key, this.themeMode});

  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    return CustomPaint(painter: _DashPainter(theme.color.border.muted.gray));
  }
}

class _DashPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _lineThickness;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += _dashLength * 2) {
      final end = x + _dashLength < size.width ? x + _dashLength : size.width;
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.color != color;
}

/// The node of the today marker: a small card with the [label] and, under
/// it, the [description] of the day.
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
    final text = theme.color.text.defaults;
    return ContainerLayout(
      style: WidgetStyle(
        padding: EdgeInsets.symmetric(
          horizontal: theme.space.xs2,
          vertical: theme.space.xs3,
        ),
        backgroundColor: theme.color.background.defaults.normal,
        border: Border.all(color: theme.color.border.muted.gray),
        borderRadius: BorderRadius.circular(theme.radius.sm),
        dropShadow: theme.shadow.level1,
      ),
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: StratumTextStyle.body.s12.medium
                .color(text.primary.withValues(alpha: _labelOpacity))
                .build(context),
          ),
          Text(
            description,
            style: StratumTextStyle.body.s10.regular
                .color(text.secondary)
                .build(context),
          ),
        ],
      ),
    );
  }
}
