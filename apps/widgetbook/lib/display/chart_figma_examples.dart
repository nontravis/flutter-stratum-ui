import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/chart_compare.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_hit.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_part.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_bar.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_place.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_point_label.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_threshold.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_point.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_curve.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_line_series.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_detail.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_pie_slice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_share.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/bar_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_arrow_diff.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_bar_item.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_controller.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_date_labels.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_legend.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_semantics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/line_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/pie_chart.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/share_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/sparkline.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/trend_text.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/example_gallery.dart';
import '../kit/sample_text.dart';

// MARK: - Examples

/// The Figma examples of the line charts, in Figma order.
final List<GalleryExample> lineChartExamples = [
  (caption: _revenueCaption, build: (context) => const _TiedRevenue()),
  (
    caption: 'Visits this month, up to today',
    build: (context) => SizedBox(width: _fullWidth, child: _visitsChart()),
  ),
  (
    caption: 'Balance with auto top-up',
    build: (context) =>
        SizedBox(width: _fullWidth, child: _balanceChart(context)),
  ),
  _read(
    'Revenue on one day',
    StratumChartPlace.date(DateTime(2026, 3, 21)),
    _revenueDayChart,
  ),
  _read(
    'A day with its own detail',
    StratumChartPlace.date(DateTime(2026, 3, 13)),
    (context, controller) => _DayChart(controller: controller),
  ),
  _read(
    'Reading with a finger',
    StratumChartPlace.date(DateTime(2026, 3, 22)),
    _fingerChart,
  ),
  _read(
    'Balance on one day',
    StratumChartPlace.date(DateTime(2026, 3, 18)),
    (context, controller) => _balanceChart(
      context,
      controller: controller,
      label: _balance.of(context),
      tooltip: const StratumChartTooltip(showChange: false),
    ),
  ),
];

/// The Figma examples of the bar charts, in Figma order.
final List<GalleryExample> barChartExamples = [
  (
    caption: 'Visits by day',
    build: (context) =>
        SizedBox(width: _fullWidth, child: _dailyVisits(context)),
  ),
  (
    caption: 'Profit and loss by month',
    build: (context) =>
        SizedBox(width: _fullWidth, child: _profitAndLoss(context)),
  ),
  _read('Visits on one day', const StratumChartPlace.bar(3), _visitsDayChart),
  (
    caption: 'The best month',
    build: (context) => const SizedBox(width: _fullWidth, child: _BestMonth()),
  ),
  _read(
    'Income and expense',
    const StratumChartPlace.bar(4),
    _incomeAndExpense,
  ),
];

/// The Figma examples of the pie charts, in Figma order.
final List<GalleryExample> pieChartExamples = [
  (
    caption: _trafficCaption,
    build: (context) => _charted(
      context,
      width: _fullWidth,
      chart: StratumPieChart(slices: _slices(context, _sources)),
      legend: _trafficLegend,
    ),
  ),
  (
    caption: _spendingCaption,
    build: (context) => _charted(
      context,
      width: _fullWidth,
      chart: StratumPieChart(slices: _slices(context, _spending)),
      legend: _spendingLegend,
    ),
  ),
  _read(
    'Spending on one category',
    const StratumChartPlace.slice(0),
    (context, controller) => _charted(
      context,
      width: _fullWidth,
      chart: StratumPieChart(
        slices: spendingPieSlices(context),
        controller: controller,
      ),
      legend: (context) => _shareLegend(
        context,
        _spending,
        gap: _wideEntryGap,
        controller: controller,
      ),
    ),
  ),
  _read(
    'Traffic from one source',
    const StratumChartPlace.slice(3),
    (context, controller) => _charted(
      context,
      width: _fullWidth,
      // The room above the ring is where Figma draws the card of the slice
      // read.
      chart: Padding(
        padding: const EdgeInsets.only(top: _cardRoom),
        child: StratumPieChart(
          slices: _slices(context, _sources, perPercent: _visitsPerPercent),
          periodLabel: _march2026.of(context),
          controller: controller,
          detail: StratumPieDetail.tooltip,
        ),
      ),
      legend: (context) => _shareLegend(
        context,
        _sources,
        gap: _narrowEntryGap,
        controller: controller,
      ),
    ),
  ),
  _nested(
    'Spending by category, in three levels',
    const StratumChartPlace.slice(0),
    depth: 3,
  ),
  _nested(
    'Spending by category and detail',
    const StratumChartPlace.slice(0, part: 1),
    depth: 2,
  ),
];

/// The Figma examples of the share bar, in Figma order.
final List<GalleryExample> shareBarExamples = [
  _read(
    'Spending this month',
    null,
    (context, controller) =>
        _monthBar(context, controller, size: WidgetSize.medium),
  ),
  // The room above the bar is where Figma draws the card of the part read.
  _read(
    'Spending on one category, as a bar',
    const StratumChartPlace.slice(2),
    (context, controller) => Padding(
      padding: const EdgeInsets.only(top: _cardRoom),
      child: _monthBar(context, controller, size: WidgetSize.large),
    ),
  ),
  _read(
    'Spending by category and detail, as a bar',
    const StratumChartPlace.slice(0, part: 1),
    (context, controller) => Padding(
      padding: const EdgeInsets.only(top: _cardRoom),
      child: _spendingBar(
        context,
        controller,
        shares: nestedShares(context, depth: 2),
        entries: _spending,
        size: WidgetSize.medium,
      ),
    ),
  ),
];

/// The Figma examples of the chart bar item, in Figma order.
final List<GalleryExample> chartBarItemExamples = [
  (caption: 'Steps against a daily goal', build: _stepBars),
];

/// The Figma examples of the chart arrow diff, in Figma order.
final List<GalleryExample> chartArrowDiffExamples = [
  _change('Sales, up on last month', _sales, 8.31),
  _change('Returns, down on last month', _returns, -3.2),
];

/// The legends the chart examples carry, in Figma order.
final List<GalleryExample> chartLegendExamples = [
  _legendAlone(_revenueCaption, _compactWidth, _revenueLegend),
  _legendAlone(_trafficCaption, _fullWidth, _trafficLegend),
  _legendAlone(_spendingCaption, _fullWidth, _spendingLegend),
];

/// The Figma examples of the trend text, in Figma order.
final List<GalleryExample> trendTextExamples = [
  (
    caption: 'Revenue this month',
    build: (context) => _figure(
      context,
      label: _revenue,
      amount: 128400,
      change: 12,
      color: StratumTrendColor.positive,
    ),
  ),
  (
    caption: 'Costs went up',
    build: (context) => _figure(
      context,
      label: _costs,
      amount: 48250,
      change: 8,
      color: StratumTrendColor.negative,
    ),
  ),
  (caption: 'Sales by product', build: _productTable),
];

// MARK: - Texts

const _revenueCaption = 'Revenue over a month';
const _trafficCaption = 'Traffic by source';
const _spendingCaption = 'Spending by category';

const _revenue = SampleText(th: 'รายได้', en: 'Revenue');
const _sales = SampleText(th: 'ยอดขาย', en: 'Sales');
const _returns = SampleText(th: 'การคืนสินค้า', en: 'Returns');
const _income = SampleText(th: 'รายรับ', en: 'Income');
const _expense = SampleText(th: 'รายจ่าย', en: 'Expense');
const _visits = SampleText(th: 'การเข้าชม', en: 'Visits');
const _balance = SampleText(th: 'ยอดคงเหลือ', en: 'Balance');
const _costs = SampleText(th: 'ค่าใช้จ่าย', en: 'Costs');
const _daySales = SampleText(th: 'ยอดขาย', en: 'Sales');
const _highestIncome = SampleText(th: 'รายรับสูงสุด:', en: 'Highest income:');
const _latte = SampleText(th: 'ลาเต้', en: 'Latte');
const _croissant = SampleText(th: 'ครัวซองต์', en: 'Croissant');
const _baht = SampleText(th: 'บาท', en: 'baht');
const _year2026 = SampleText(th: '2569', en: '2026');
const _topUpWords = SampleText(
  th: r'+$1,000 เติมเงินอัตโนมัติ',
  en: r'+$1,000 auto top-up',
);
const _topUpLimit = SampleText(
  th: r'เติมเงินอัตโนมัติเมื่อเหลือ $250',
  en: r'Auto top-up at $250',
);

/// The note of a trend that compares two months.
const vsLastMonth = SampleText(th: 'เทียบกับเดือนก่อน', en: 'vs last month');

const _sources = [
  (SampleText(th: 'ทางตรง', en: 'Direct'), 40, ColorEnum.green),
  (SampleText(th: 'ออร์แกนิก', en: 'Organic'), 25, ColorEnum.amber),
  (SampleText(th: 'โซเชียล', en: 'Social'), 20, ColorEnum.red),
  (SampleText(th: 'อีเมล', en: 'Email'), 15, ColorEnum.blue),
];

const _spending = [
  (SampleText(th: 'อาหาร', en: 'Food'), 50, ColorEnum.blue),
  (SampleText(th: 'เดินทาง', en: 'Travel'), 30, ColorEnum.teal),
  (SampleText(th: 'บิล', en: 'Bills'), 20, ColorEnum.violet),
];

const _monthSpending = [
  (SampleText(th: 'ค่าเช่า', en: 'Rent'), 35, ColorEnum.violet),
  (SampleText(th: 'ครอบครัว', en: 'Family'), 30, ColorEnum.orange),
  (SampleText(th: 'อาหาร', en: 'Food'), 20, ColorEnum.blue),
  (SampleText(th: 'เดินทาง', en: 'Travel'), 15, ColorEnum.teal),
];

/// The parts of each category of [_spending], in its order, each with its
/// own parts, in percent of the whole.
const _spendingParts = [
  [
    (
      SampleText(th: 'ของใช้ในบ้าน', en: 'Groceries'),
      [
        (SampleText(th: 'ของสด', en: 'Fresh food'), 15),
        (SampleText(th: 'ของแห้ง', en: 'Dry goods'), 10),
      ],
    ),
    (
      SampleText(th: 'กินนอกบ้าน', en: 'Eating out'),
      [
        (SampleText(th: 'ร้านอาหาร', en: 'Restaurants'), 10),
        (SampleText(th: 'เดลิเวอรี', en: 'Delivery'), 7),
      ],
    ),
    (
      SampleText(th: 'กาแฟ', en: 'Coffee'),
      [(SampleText(th: 'ร้านกาแฟ', en: 'Cafés'), 8)],
    ),
  ],
  [
    (
      SampleText(th: 'น้ำมัน', en: 'Fuel'),
      [
        (SampleText(th: 'รถยนต์', en: 'Car'), 11),
        (SampleText(th: 'มอเตอร์ไซค์', en: 'Motorbike'), 7),
      ],
    ),
    (
      SampleText(th: 'รถไฟ', en: 'Train'),
      [(SampleText(th: 'ไปทำงาน', en: 'Commute'), 12)],
    ),
  ],
  [
    (
      SampleText(th: 'ค่าเช่า', en: 'Rent'),
      [(SampleText(th: 'ห้องพัก', en: 'Flat'), 12)],
    ),
    (
      SampleText(th: 'โทรศัพท์', en: 'Phone'),
      [(SampleText(th: 'มือถือ', en: 'Mobile'), 8)],
    ),
  ],
];

/// The side of the nested rings in Figma, in px.
const _nestedSize = 300.0;

/// What one percent of the month's spending is in baht.
const _bahtPerPercent = 240;

/// What one percent of the spending by category is in baht.
const _categoryBahtPerPercent = 248;

/// What one percent of the traffic by source is in visits.
const _visitsPerPercent = 124;

const _march2026 = SampleText(th: 'มีนาคม 2569', en: 'March 2026');

/// Monday to Sunday.
const _weekdays = [
  SampleText(th: 'วันจันทร์', en: 'Monday'),
  SampleText(th: 'วันอังคาร', en: 'Tuesday'),
  SampleText(th: 'วันพุธ', en: 'Wednesday'),
  SampleText(th: 'วันพฤหัสบดี', en: 'Thursday'),
  SampleText(th: 'วันศุกร์', en: 'Friday'),
  SampleText(th: 'วันเสาร์', en: 'Saturday'),
  SampleText(th: 'วันอาทิตย์', en: 'Sunday'),
];

const _months = [
  SampleText(th: 'มกราคม', en: 'January'),
  SampleText(th: 'กุมภาพันธ์', en: 'February'),
  SampleText(th: 'มีนาคม', en: 'March'),
  SampleText(th: 'เมษายน', en: 'April'),
  SampleText(th: 'พฤษภาคม', en: 'May'),
  SampleText(th: 'มิถุนายน', en: 'June'),
  SampleText(th: 'กรกฎาคม', en: 'July'),
  SampleText(th: 'สิงหาคม', en: 'August'),
  SampleText(th: 'กันยายน', en: 'September'),
  SampleText(th: 'ตุลาคม', en: 'October'),
  SampleText(th: 'พฤศจิกายน', en: 'November'),
  SampleText(th: 'ธันวาคม', en: 'December'),
];

// MARK: - Data

/// Sample values that end higher than they start.
const risingValues = <num>[44, 35, 32, 44, 39, 50, 41, 50, 47, 56, 56];

/// Sample values that end lower than they start.
const fallingValues = <num>[46, 53, 56, 45, 51, 40, 49, 52, 32];

/// Sample values that end where they start.
const steadyValues = <num>[45, 47, 43, 46, 42, 46, 44, 47, 44, 45];

/// The sales of each product; a product with none yet has no line.
const _products = [
  _Product(
    name: SampleText(th: 'ลาเต้', en: 'Latte'),
    amount: 42600,
    values: risingValues,
    color: StratumTrendColor.positive,
    move: SampleText(th: 'ยอดขายเพิ่มขึ้น', en: 'Sales rising'),
  ),
  _Product(
    name: SampleText(th: 'ครัวซองต์', en: 'Croissant'),
    amount: 18240,
    values: steadyValues,
    color: StratumTrendColor.neutral,
    move: SampleText(th: 'ยอดขายทรงตัว', en: 'Sales steady'),
  ),
  _Product(
    name: SampleText(th: 'ชาเย็น', en: 'Iced tea'),
    amount: 9875,
    values: fallingValues,
    color: StratumTrendColor.negative,
    move: SampleText(th: 'ยอดขายลดลง', en: 'Sales falling'),
  ),
  _Product(
    name: SampleText(th: 'คุกกี้ข้าวโอ๊ต', en: 'Oat cookie'),
  ),
];

/// The revenue of March 2025, by day of the month.
const _revenueByDay = <int, num>{
  1: 3.3,
  2: 5,
  3: 3.1,
  5: 4.2,
  6: 1.4,
  8: 2.2,
  9: 1.4,
  10: 2.2,
  11: 5.8,
  12: 5.8,
  13: 5.8,
  15: 3,
  16: 3.9,
  17: 2.2,
  18: 5.8,
  20: 3.9,
  21: 4.4,
  23: 4.4,
  24: 4.5,
  25: 2.2,
  27: 5.7,
  29: 3.5,
  31: 8.4,
};

/// The revenue with the value the reading with a finger stands on, a day the
/// month's own data skips.
const _revenueUnderFinger = <int, num>{..._revenueByDay, 22: 4.5};

/// The revenue as a day with its own detail draws it, a touch higher on the
/// day it reads.
final _salesByDay = <int, num>{..._revenueByDay}..[13] = _detailSales;

/// The cups and pieces sold on the day Figma reads, when its sales were
/// [_detailSales]; another day's counts follow its own sales.
const _detailSales = 5.9;
const _detailCups = 38;
const _detailPieces = 21;

/// The visits of 1 to 16 March 2026, one value a day: the revenue's line in
/// half the days.
const _visitsByDay = <num>[
  3.3,
  5,
  3.1,
  4.2,
  1.4,
  2.2,
  5.8,
  3,
  3.9,
  2.2,
  5.8,
  3.9,
  4.4,
  5.7,
  3.5,
  8.4,
];

/// The visits of each day from Monday 9 March 2026.
const _visitsByWeekday = <num>[4, 6.5, 5, 8, 6, 9, 7.5];

/// The profit of each month of 2026; below zero is a loss.
const _profitByMonth = <num>[4, -2.5, 5.5, 7, 6, -4, 5, 7.5, -2, 6.5, 8, 9.5];

/// The income of each month of 2026; August is the best one.
const _incomeByMonth = <num>[
  ...[16500, 16500, 14000, 11000, 11000, 14000],
  ...[16500, 50000, 14000, 16500, 14000, 19500],
];

/// The percent of the daily step goal, Monday to Sunday.
const _stepsByWeekday = [80, 65, 100, 45, 90, 75, 60];

/// The balance after each change of March 2026, by day of the month.
const _balanceByDay = <int, num>{
  1: 1200,
  4: 920,
  12: 600,
  18: 500,
  22: 220,
  25: 1220,
  29: 920,
};

/// The day of March the balance is topped up.
const _topUpDay = 25;

/// The balance that starts a top-up.
const _topUpAt = 250;

/// The income and the expense of each month of 2026.
const _cashByMonth = <(num, num)>[
  (9500, 3000),
  (9500, 4500),
  (8000, 2500),
  (7000, 5000),
  (7000, 4000),
  (5000, 6000),
  (5500, 3500),
  (4500, 5500),
  (4500, 4500),
  (4000, 6500),
  (3000, 5000),
  (2500, 7000),
];

// MARK: - Drawings

/// The width of a full chart in Figma, in px.
const _fullWidth = 376.0;

/// The width of the compact chart in Figma, in px.
const _compactWidth = 300.0;

/// The gap between a chart and its legend, in px.
const _legendTop = 16.0;

/// The gap between the entries of the spending legend, in px.
const _wideEntryGap = 16.0;

/// The gap between the entries of the traffic legend, and between the lines of
/// a wrapped legend, in px.
const _narrowEntryGap = 8.0;

/// The height of the card Figma draws above a bar or a ring, with its gap, in
/// px.
const _cardRoom = 65.0;

/// The gap between two step bars, in px.
const _barGap = 16.0;

/// The gap between a change and its label, in px.
const _changeGap = 24.0;

/// The width of the product table in Figma, in px.
const _tableWidth = 320.0;

/// The width of the column of lines, in px.
const _trendWidth = 64.0;

/// The width of the column of amounts, in px.
const _amountWidth = 88.0;

/// One row of the product table.
class _Product {
  const _Product({
    required this.name,
    this.amount,
    this.values = const [],
    this.color = StratumTrendColor.neutral,
    this.move,
  });

  final SampleText name;
  final num? amount;
  final List<num> values;
  final StratumTrendColor color;

  /// What a screen reader reads for the line.
  final SampleText? move;
}

/// [amount] under its [label], with how far it moved under it.
Widget _figure(
  BuildContext context, {
  required SampleText label,
  required num amount,
  required num change,
  required StratumTrendColor color,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.xs4,
  children: [
    Text(
      label.of(context),
      style: StratumTextStyle.body.s14.colorSecondary.build(context),
    ),
    StratumNumberText(
      amount,
      fontSize: FontSize.s36,
      prefix: '฿',
      unitLabel: _baht.of(context),
    ),
    StratumTrendText(
      number: StratumNumberText(change, decimals: 0, suffix: '%'),
      values: risingValues,
      note: vsLastMonth.of(context),
      trendColor: color,
    ),
  ],
);

Widget _productTable(BuildContext context) => SizedBox(
  width: _tableWidth,
  child: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: context.theme.space.sm,
    children: [
      for (final product in _products)
        RowLayout(
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: context.theme.space.sm,
          children: [
            Expanded(
              child: Text(
                product.name.of(context),
                style: StratumTextStyle.body.s14.build(context),
              ),
            ),
            SizedBox(
              width: _trendWidth,
              child: product.values.isEmpty
                  ? null
                  : StratumSparkline(
                      values: product.values,
                      semanticsLabel: product.move?.of(context),
                      trendColor: product.color,
                      customWidth: _trendWidth,
                    ),
            ),
            SizedBox(
              width: _amountWidth,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: StratumNumberText(
                  product.amount,
                  fontSize: FontSize.s14,
                  prefix: '฿',
                  unitLabel: _baht.of(context),
                ),
              ),
            ),
          ],
        ),
    ],
  ),
);

/// [chart] with [legend] centered under it.
Widget _charted(
  BuildContext context, {
  required double width,
  required Widget chart,
  required WidgetBuilder legend,
}) => SizedBox(
  width: width,
  child: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    gap: _legendTop,
    children: [chart, legend(context)],
  ),
);

GalleryExample _legendAlone(
  String caption,
  double width,
  WidgetBuilder legend,
) => (
  caption: caption,
  build: (context) => SizedBox(width: width, child: legend(context)),
);

/// The entries wrap, so large text never overflows the chart's width.
Widget _legend(List<StratumChartLegend> entries, {double? gap}) => WrapLayout(
  alignment: WrapAlignment.center,
  gap: gap,
  runGap: _narrowEntryGap,
  children: entries,
);

/// The revenue chart with its legend tied to it by one controller.
class _TiedRevenue extends StatefulWidget {
  const _TiedRevenue();

  @override
  State<_TiedRevenue> createState() => _TiedRevenueState();
}

class _TiedRevenueState extends State<_TiedRevenue> {
  final StratumChartController _controller = StratumChartController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _charted(
    context,
    width: _compactWidth,
    chart: _revenueChart(_controller),
    legend: (context) => _revenueLegend(context, _controller),
  );
}

/// Its value is the change the revenue chart marks, read from the same data;
/// with a [controller] the entry is tied to the chart's line.
Widget _revenueLegend(
  BuildContext context, [
  StratumChartController? controller,
]) => _legend([
  StratumChartLegend(
    controller: controller,
    place: controller == null ? null : const StratumChartPlace.series(0),
    color: ColorEnum.blue,
    label: _revenue.of(context),
    value: chartDiffText(
      ChartCompare.percentChange(
        _revenueByDay.values.first,
        _revenueByDay.values.last,
      )!,
      Localizations.localeOf(context),
    ),
  ),
]);

Widget _shareLegend(
  BuildContext context,
  List<(SampleText, int, ColorEnum)> shares, {
  required double gap,
  StratumChartController? controller,
  WidgetSize? size,
}) => _legend(gap: gap, [
  for (final (index, (label, share, color)) in shares.indexed)
    StratumChartLegend(
      color: color,
      label: label.of(context),
      value: '$share%',
      size: size,
      controller: controller,
      place: controller == null ? null : StratumChartPlace.slice(index),
    ),
]);

/// The month's spending in a bar of [size], with its legend tied to it.
Widget _monthBar(
  BuildContext context,
  StratumChartController controller, {
  required WidgetSize size,
}) => _spendingBar(
  context,
  controller,
  shares: [
    for (final (label, share, color) in _monthSpending)
      StratumShare(
        label: label.of(context),
        value: share * _bahtPerPercent,
        color: color,
      ),
  ],
  entries: _monthSpending,
  size: size,
);

/// The [shares] of March in a bar of [size], with a legend of [entries] tied
/// to it.
Widget _spendingBar(
  BuildContext context,
  StratumChartController controller, {
  required List<StratumShare> shares,
  required List<(SampleText, int, ColorEnum)> entries,
  required WidgetSize size,
}) => _charted(
  context,
  width: _fullWidth,
  chart: StratumShareBar(
    shares: shares,
    periodLabel: _march2026.of(context),
    size: size,
    controller: controller,
  ),
  legend: (context) => _shareLegend(
    context,
    entries,
    gap: _wideEntryGap,
    controller: controller,
    size: WidgetSize.small,
  ),
);

Widget _trafficLegend(BuildContext context) =>
    _shareLegend(context, _sources, gap: _narrowEntryGap);

Widget _spendingLegend(BuildContext context) =>
    _shareLegend(context, _spending, gap: _wideEntryGap);

List<StratumPieSlice> _slices(
  BuildContext context,
  List<(SampleText, int, ColorEnum)> shares, {
  int perPercent = 1,
}) => [
  for (final (label, share, color) in shares)
    StratumPieSlice(
      label: label.of(context),
      value: share * perPercent,
      color: color,
    ),
];

/// The spending of one month in baht, by category and what each is made of,
/// down to [depth] levels from 1 to 3; the nested charts share it.
List<StratumPieSlice> nestedSpending(BuildContext context, {int depth = 3}) => [
  for (final (index, (label, share, color)) in _spending.indexed)
    StratumPieSlice(
      label: label.of(context),
      value: share * _bahtPerPercent,
      color: color,
      parts: [
        if (depth > 1)
          for (final (name, inner) in _spendingParts[index])
            StratumChartPart(
              label: name.of(context),
              value: _bahtOf(inner),
              parts: [
                if (depth > 2)
                  for (final (leaf, percent) in inner)
                    StratumChartPart(
                      label: leaf.of(context),
                      value: percent * _bahtPerPercent,
                    ),
              ],
            ),
      ],
    ),
];

/// [nestedSpending] as the shares of a bar, a row for each level.
List<StratumShare> nestedShares(BuildContext context, {int depth = 3}) => [
  for (final slice in nestedSpending(context, depth: depth))
    StratumShare(
      label: slice.label,
      value: slice.value,
      color: slice.color,
      parts: slice.parts,
    ),
];

int _bahtOf(List<(SampleText, int)> parts) =>
    parts.fold(0, (sum, part) => sum + part.$2) * _bahtPerPercent;

/// An example of [depth] rings with the item at [place] read, over the legend
/// of its categories.
GalleryExample _nested(
  String caption,
  StratumChartPlace place, {
  required int depth,
}) => _read(
  caption,
  place,
  (context, controller) => _charted(
    context,
    width: _fullWidth,
    chart: StratumPieChart(
      slices: nestedSpending(context, depth: depth),
      controller: controller,
      customSize: _nestedSize,
    ),
    legend: (context) => _shareLegend(
      context,
      _spending,
      gap: _wideEntryGap,
      controller: controller,
    ),
  ),
);

/// The spending by category in baht, its food with the icon Figma gives it.
List<StratumPieSlice> spendingPieSlices(BuildContext context) {
  final [food, ...others] = _slices(
    context,
    _spending,
    perPercent: _categoryBahtPerPercent,
  );
  return [
    food.copyWith(icon: const Icon(PhosphorIconsRegular.forkKnife)),
    ...others,
  ];
}

/// The chart takes a selection, so a tap on its legend entry picks the line.
Widget _revenueChart(StratumChartController controller) => StratumLineChart(
  controller: controller,
  onSelectionChanged: (_) {},
  layout: StratumChartLayout.compact,
  series: [
    StratumLineSeries(
      color: ColorEnum.blue,
      showArea: true,
      points: [
        for (final MapEntry(key: day, :value) in _revenueByDay.entries)
          StratumLinePoint(date: DateTime(2025, 3, day), value: value),
      ],
    ),
  ],
  from: DateTime(2025, 3),
  to: DateTime(2025, 3, 31),
  showDiff: true,
);

Widget _visitsChart() => StratumLineChart(
  series: [
    StratumLineSeries(
      color: ColorEnum.brand,
      showArea: true,
      points: [
        for (var day = 0; day < _visitsByDay.length; day++)
          StratumLinePoint(
            date: DateTime(2026, 3, 1 + day),
            value: _visitsByDay[day],
          ),
      ],
    ),
  ],
  from: DateTime(2026, 3),
  to: DateTime(2026, 3, 31),
  today: DateTime(2026, 3, 16),
  showDiff: true,
);

/// An example whose chart starts with the item at [place] read, or with none
/// for null, as Figma draws it, set by a controller; a mouse over it still
/// reads.
GalleryExample _read(
  String caption,
  StratumChartPlace? place,
  Widget Function(BuildContext context, StratumChartController controller)
  chart,
) => (
  caption: caption,
  build: (context) => SizedBox(
    width: _fullWidth,
    child: _ReadChart(place: place, builder: chart),
  ),
);

/// Holds the controller of one example, and disposes of it.
class _ReadChart extends StatefulWidget {
  const _ReadChart({required this.place, required this.builder});

  final StratumChartPlace? place;
  final Widget Function(BuildContext context, StratumChartController controller)
  builder;

  @override
  State<_ReadChart> createState() => _ReadChartState();
}

class _ReadChartState extends State<_ReadChart> {
  late final StratumChartController _controller = StratumChartController()
    ..highlighted = widget.place;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// A mouse takes the reading over and clears it on leaving, so the Figma
  /// place is set again.
  @override
  Widget build(BuildContext context) => MouseRegion(
    onExit: (_) => _controller.highlighted = widget.place,
    child: widget.builder(context, _controller),
  );
}

/// The line of March 2026 by the day of [revenue], named [label], as the
/// readings of one day draw it.
List<StratumLineSeries> _revenueLines(
  BuildContext context, {
  Map<int, num> revenue = _revenueByDay,
  SampleText label = _revenue,
}) => [
  StratumLineSeries(
    label: label.of(context),
    color: ColorEnum.blue,
    showArea: true,
    points: [
      for (var day = 1; day <= 31; day++)
        if (revenue[day] case final value?)
          StratumLinePoint(date: DateTime(2026, 3, day), value: value),
    ],
  ),
];

Widget _revenueDayChart(
  BuildContext context,
  StratumChartController controller,
) => StratumLineChart(
  series: _revenueLines(context),
  from: DateTime(2026, 3),
  to: DateTime(2026, 3, 31),
  controller: controller,
);

/// A day's sales, whose card holds the app's own detail; a picked day shows
/// the same detail under the chart.
class _DayChart extends StatefulWidget {
  const _DayChart({required this.controller});

  final StratumChartController controller;

  @override
  State<_DayChart> createState() => _DayChartState();
}

class _DayChartState extends State<_DayChart> {
  StratumChartHit? _picked;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: context.theme.space.sm,
    children: [
      StratumLineChart(
        series: _revenueLines(context, revenue: _salesByDay, label: _daySales),
        from: DateTime(2026, 3),
        to: DateTime(2026, 3, 31),
        controller: widget.controller,
        tooltip: StratumChartTooltip(
          showChange: false,
          slotBuilder: (context, hit) =>
              _soldInCard(context, hit.values.single.value),
        ),
        onSelectionChanged: (hit) => setState(() => _picked = hit),
      ),
      if (_picked case StratumChartHit(:final date?, :final values))
        ColumnLayout(
          key: const ValueKey('day-detail'),
          mainAxisSize: MainAxisSize.min,
          gap: context.theme.space.xs4,
          children: [
            Text(
              chartDateLabel(date, Localizations.localeOf(context)),
              style: StratumTextStyle.body.s14.colorSecondary.build(context),
            ),
            _soldOn(context, values.single.value),
          ],
        ),
    ],
  );
}

/// [_soldOn] under a divider, its rows as wide as the card.
Widget _soldInCard(BuildContext context, num sales) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.xs,
  children: [
    Padding(
      padding: EdgeInsets.only(top: context.theme.space.xs4),
      child: const StratumDivider(),
    ),
    Padding(
      padding: EdgeInsets.symmetric(horizontal: context.theme.space.xs4),
      child: _soldOn(context, sales, fillsWidth: true),
    ),
  ],
);

/// What was sold on a day whose sales are [sales]; with [fillsWidth] each name
/// stands at the start and its count at the end.
Widget _soldOn(BuildContext context, num sales, {bool fillsWidth = false}) {
  String count(int onDetailDay) =>
      '${(sales * onDetailDay / _detailSales).round()}';
  return ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: fillsWidth
        ? CrossAxisAlignment.stretch
        : CrossAxisAlignment.center,
    gap: context.theme.space.xs4,
    children: [
      for (final (name, amount) in [
        (
          _latte,
          SampleText(
            th: '${count(_detailCups)} แก้ว',
            en: '${count(_detailCups)} cups',
          ),
        ),
        (
          _croissant,
          SampleText(
            th: '${count(_detailPieces)} ชิ้น',
            en: '${count(_detailPieces)} pcs',
          ),
        ),
      ])
        RowLayout(
          mainAxisSize: fillsWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          gap: context.theme.space.sm,
          children: [
            Text(
              name.of(context),
              style: StratumTextStyle.body.s12.colorSecondary.build(context),
            ),
            Text(
              amount.of(context),
              style: StratumTextStyle.body.s12.build(context),
            ),
          ],
        ),
    ],
  );
}

/// A compact chart puts its card above the plot, where a finger does not cover
/// it.
Widget _fingerChart(BuildContext context, StratumChartController controller) =>
    StratumLineChart(
      series: _revenueLines(context, revenue: _revenueUnderFinger),
      from: DateTime(2026, 3),
      to: DateTime(2026, 3, 31),
      layout: StratumChartLayout.compact,
      showTopDates: false,
      controller: controller,
      tooltip: const StratumChartTooltip(showChange: false),
    );

/// The year's income with its best month picked, as Figma draws it, and that
/// month's amount under the chart; a tap picks another bar, or clears.
class _BestMonth extends StatefulWidget {
  const _BestMonth();

  @override
  State<_BestMonth> createState() => _BestMonthState();
}

class _BestMonthState extends State<_BestMonth> {
  late final StratumChartController _controller = StratumChartController(
    selected: StratumChartPlace.bar(_incomeByMonth.indexOf(_best)),
  );

  static final num _best = _incomeByMonth.reduce(math.max);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    gap: context.theme.space.xs,
    children: [
      StratumBarChart(
        color: ColorEnum.green,
        seriesLabel: _income.of(context),
        bars: [
          for (final (month, income) in _incomeByMonth.indexed)
            StratumBar(
              label: '${_months[month].of(context)} ${_year2026.of(context)}',
              value: income,
            ),
        ],
        from: DateTime(2026),
        to: DateTime(2026, 12, 31),
        layout: StratumChartLayout.compact,
        showNumbers: false,
        // Figma draws no card here; the line under the chart names the amount.
        tooltip: null,
        controller: _controller,
        onSelectionChanged: (_) {},
      ),
      // Wraps, so large text never overflows the chart's width.
      WrapLayout(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        gap: context.theme.space.xs4,
        children: [
          Text(
            _highestIncome.of(context),
            style: StratumTextStyle.body.s14.build(context),
          ),
          StratumNumberText(
            _best,
            fontSize: FontSize.s14,
            prefix: '฿',
            unitLabel: _baht.of(context),
          ),
        ],
      ),
    ],
  );
}

/// Each bar's label is its day, which heads its card.
Widget _visitsDayChart(
  BuildContext context,
  StratumChartController controller,
) {
  final dates = MaterialLocalizations.of(context);
  return StratumBarChart(
    seriesLabel: _visits.of(context),
    bars: [
      for (var day = 0; day < _visitsByWeekday.length; day++)
        StratumBar(
          label: _dayWithYear(
            dates.formatMediumDate(DateTime(2026, 3, 9 + day)),
          ).of(context),
          value: _visitsByWeekday[day],
        ),
    ],
    from: DateTime(2026, 3, 9),
    to: DateTime(2026, 3, 15),
    controller: controller,
  );
}

/// [day] with the year 2026, which the medium date leaves out.
SampleText _dayWithYear(String day) =>
    SampleText(th: '$day 2569', en: '$day, 2026');

Widget _balanceChart(
  BuildContext context, {
  StratumChartController? controller,
  String? label,
  StratumChartTooltip tooltip = const StratumChartTooltip(),
}) {
  final numbers = MaterialLocalizations.of(context);
  return StratumLineChart(
    curve: StratumLineCurve.step,
    showDots: true,
    controller: controller,
    tooltip: tooltip,
    series: [
      StratumLineSeries(
        label: label,
        color: ColorEnum.blue,
        showArea: true,
        points: [
          for (final MapEntry(key: day, :value) in _balanceByDay.entries)
            StratumLinePoint(
              date: DateTime(2026, 3, day),
              value: value,
              pinnedLabel: day == _topUpDay
                  ? StratumChartPointLabel(
                      text: _topUpWords.of(context),
                      color: StratumTrendColor.positive,
                    )
                  : null,
            ),
        ],
      ),
    ],
    from: DateTime(2026, 3),
    to: DateTime(2026, 3, 31),
    threshold: StratumChartThreshold(
      value: _topUpAt,
      label: _topUpLimit.of(context),
    ),
    formatValue: (value) => '\$${numbers.formatDecimal(value.round())}',
  );
}

Widget _incomeAndExpense(
  BuildContext context,
  StratumChartController controller,
) => StratumBarChart(
  controller: controller,
  color: ColorEnum.green,
  seriesLabel: _income.of(context),
  downSeriesLabel: _expense.of(context),
  bars: [
    for (final (month, (income, expense)) in _cashByMonth.indexed)
      StratumBar(
        label: '${_months[month].of(context)} ${_year2026.of(context)}',
        value: income,
        downValue: expense,
      ),
  ],
  from: DateTime(2026),
  to: DateTime(2026, 12, 31),
);

Widget _dailyVisits(BuildContext context) => StratumBarChart(
  bars: [
    for (var day = 0; day < _weekdays.length; day++)
      StratumBar(
        label: _weekdays[day].of(context),
        value: _visitsByWeekday[day],
      ),
  ],
  from: DateTime(2026, 3, 9),
  to: DateTime(2026, 3, 15),
);

Widget _profitAndLoss(BuildContext context) => StratumBarChart(
  bars: [
    for (var month = 0; month < _months.length; month++)
      StratumBar(
        label: _months[month].of(context),
        value: _profitByMonth[month],
        color: _profitByMonth[month] < 0 ? ColorEnum.red : ColorEnum.green,
      ),
  ],
  from: DateTime(2026),
  to: DateTime(2026, 12, 31),
);

/// The bars draw no text, so each reads its day along with its percent.
Widget _stepBars(BuildContext context) => RowLayout(
  mainAxisSize: MainAxisSize.min,
  gap: _barGap,
  children: [
    for (var day = 0; day < _weekdays.length; day++)
      MergeSemantics(
        child: Semantics(
          label: _weekdays[day].of(context),
          child: StratumChartBarItem(
            percent: _stepsByWeekday[day],
            selected: day == _weekdays.length - 1,
          ),
        ),
      ),
  ],
);

GalleryExample _change(String caption, SampleText label, double percent) => (
  caption: caption,
  build: (context) => RowLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.center,
    gap: _changeGap,
    children: [
      Text(label.of(context), style: StratumTextStyle.body.s14.build(context)),
      StratumChartArrowDiff(percent: percent),
    ],
  ),
);
