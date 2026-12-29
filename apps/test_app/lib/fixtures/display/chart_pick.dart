import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The words before what the picked line shows.
const chartPickFixturePickedPrefix = 'Picked:';

/// What the picked line shows while nothing is picked.
const chartPickFixtureNothingPicked = 'none';

/// The name of the line, which its legend entry shows too.
const chartPickFixtureLine = 'Revenue';

/// The item that the legend entry of a day stands for, and the entry's label.
const chartPickFixtureEntryDay = 1;
const chartPickFixtureDayEntry = 'Mar 2';

/// The values of Mar 1 to Mar 5, 2026.
const chartPickFixtureValues = [4, 6, 5, 8, 7];

/// What the picked line shows for the day at [index].
String chartPickFixtureWords(int index) =>
    'Mar ${index + 1}, 2026, ${chartPickFixtureValues[index]}';

/// Fixture for picking on a chart: a line chart of five dated points that takes
/// a pick, over two legend entries tied to it: `Mar 2` to that day, and
/// `Revenue` to the whole line.
///
/// The line `Picked: <words or none>` under them is its own semantics node.
class ChartPickFixture extends StatefulWidget {
  const ChartPickFixture({super.key});

  @override
  State<ChartPickFixture> createState() => _ChartPickFixtureState();
}

class _ChartPickFixtureState extends State<ChartPickFixture> {
  static const double _chartHeight = 240;

  final StratumChartController _controller = StratumChartController();
  String _picked = chartPickFixtureNothingPicked;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColumnLayout(
    gap: 8,
    children: [
      StratumLineChart(
        series: [
          StratumLineSeries(
            points: [
              for (final (index, value) in chartPickFixtureValues.indexed)
                StratumLinePoint(date: _dayAt(index), value: value),
            ],
            color: ColorEnum.brand,
            label: chartPickFixtureLine,
          ),
        ],
        from: _dayAt(0),
        to: _dayAt(chartPickFixtureValues.length - 1),
        controller: _controller,
        customHeight: _chartHeight,
        onSelectionChanged: (hit) => setState(() => _picked = _wordsOf(hit)),
      ),
      RowLayout(
        gap: 8,
        children: [
          StratumChartLegend(
            label: chartPickFixtureDayEntry,
            controller: _controller,
            place: StratumChartPlace.date(_dayAt(chartPickFixtureEntryDay)),
          ),
          StratumChartLegend(
            label: chartPickFixtureLine,
            controller: _controller,
            place: const StratumChartPlace.series(0),
          ),
        ],
      ),
      Semantics(
        container: true,
        identifier: 'display.chart_pick.picked',
        child: Text('$chartPickFixturePickedPrefix $_picked'),
      ),
    ],
  );

  static DateTime _dayAt(int index) => DateTime(2026, 3, 1 + index);

  static String _wordsOf(StratumChartHit? hit) => switch (hit?.date) {
    final date? => chartPickFixtureWords(date.day - 1),
    null => hit?.label ?? chartPickFixtureNothingPicked,
  };
}
