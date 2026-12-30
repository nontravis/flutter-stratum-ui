import 'package:flutter/foundation.dart' show internal;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_color.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_percent.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The side and the corner radius of a row's mark, those of a small legend
/// entry.
const double _swatchSide = 8;
const double _swatchRadius = 3;

/// The narrowest a chart's card draws.
@internal
double chartCardMinWidth(BuildContext context, ThemeMode? themeMode) =>
    StratumTheme.of(context, themeMode: themeMode).space.xl10;

/// The card that names one item of a chart: its [head], a row for each value of
/// [hit], the change, the app's own widget, and the [pinnedWords] of the item
/// the chart does not show.
///
/// It hugs its widest line and wraps at its parent's width.
///
/// Internal: no barrel exports this file.
@internal
class ChartCard extends StatelessWidget {
  const new({
    super.key,
    required this.hit,
    required this.tooltip,
    required this.wordValue,
    this.markColor,
    this.head,
    this.pinnedWords = const [],
    this.themeMode,
  });

  final StratumChartHit hit;
  final StratumChartTooltip tooltip;
  final String Function(num value) wordValue;

  /// The color of the mark of each row, or null for the value's own.
  final Color? markColor;

  /// The first line for an item with no date, or one
  /// [StratumChartTooltip.formatDate] does not word; null or empty for none.
  final String? head;
  final List<String> pinnedWords;
  final ThemeMode? themeMode;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final texts = theme.color.text.defaults;
    final regular = StratumTextStyle.body.s12.regular;
    final head = tooltip.showDate ? _head : null;
    final change = tooltip.showChange ? _change : null;
    final slot = tooltip.slotBuilder?.call(context, hit);
    return IntrinsicWidth(
      child: ColumnLayout(
        style: WidgetStyle(
          minWidth: chartCardMinWidth(context, themeMode),
          padding: EdgeInsets.symmetric(
            horizontal: theme.space.xs2,
            vertical: theme.space.xs,
          ),
          backgroundColor: theme.color.background.control.popover,
          border: Border.all(
            color: theme.color.border.defaults.normal,
            width: theme.border.sm,
          ),
          borderRadius: BorderRadius.circular(theme.radius.lg),
          dropShadow: theme.shadow.level3,
        ),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        gap: theme.space.xs4,
        children: [
          if (head != null && head.isNotEmpty)
            _line(
              theme,
              Text(head, style: regular.color(texts.secondary).build(context)),
            ),
          for (final value in hit.values) _line(theme, _row(context, value)),
          if (change != null) _line(theme, _changeText(context, change)),
          if (slot != null) ClipRect(child: slot),
          for (final words in pinnedWords)
            _line(
              theme,
              Text(words, style: regular.color(texts.primary).build(context)),
            ),
        ],
      ),
    );
  }

  String? get _head => switch ((hit.date, tooltip.formatDate)) {
    (final date?, final format?) => format(date),
    _ => head,
  };

  /// The change of the one value that has any: a chart of several series gives
  /// none.
  double? get _change =>
      hit.values.map((value) => value.change).nonNulls.firstOrNull;

  Widget _line(StratumTheme theme, Widget child) => Padding(
    padding: EdgeInsets.symmetric(horizontal: theme.space.xs4),
    child: child,
  );

  /// The mark, the name, and the value at the end; a value with no room beside
  /// its name goes under it.
  Widget _row(BuildContext context, StratumChartHitValue value) {
    final theme = StratumTheme.of(context, themeMode: themeMode);
    final color = theme.color.text.defaults.primary;
    final style = StratumTextStyle.body.s12;
    final name = value.seriesLabel;
    final gap = theme.space.xs4;
    return RowLayout(
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: gap,
      children: [
        ContainerLayout(
          key: const ValueKey('chart-card-swatch'),
          style: WidgetStyle(
            width: _swatchSide,
            height: _swatchSide,
            backgroundColor: markColor ?? chartColorOf(context, value.color),
            borderRadius: BorderRadius.circular(_swatchRadius),
          ),
        ),
        Expanded(
          child: WrapLayout(
            alignment: WrapAlignment.spaceBetween,
            children: [
              if (name != null)
                // The gap is part of the name, as a wrap leaves its own gaps
                // out of the width it asks for.
                Padding(
                  padding: SpaceDirectional.insetOnly(end: gap),
                  child: Text(
                    name,
                    style: style.regular.color(color).build(context),
                  ),
                ),
              Text(
                wordValue(value.value),
                style: style.medium.color(color).build(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _changeText(BuildContext context, double change) {
    final colors = StratumTheme.of(context, themeMode: themeMode).color.text;
    final color = roundedChartPercent(change) == 0
        ? colors.defaults.primary
        : change > 0
        ? colors.color.positive
        : colors.color.negative;
    return Text(
      tooltip.formatChange?.call(change) ??
          chartDiffText(change, builtInLocaleOf(context)),
      textAlign: TextAlign.end,
      style: StratumTextStyle.body.s12.medium.color(color).build(context),
    );
  }
}
