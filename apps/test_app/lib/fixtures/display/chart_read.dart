import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The words before what each status line shows.
const chartReadFixtureReadPrefix = 'Read:';
const chartReadFixturePickedPrefix = 'Picked:';
const chartReadFixturePagePrefix = 'Page:';
const chartReadFixtureCardTapsPrefix = 'Card taps:';
const chartReadFixtureScrolledPrefix = 'Scrolled:';

/// What the read and the picked line show while there is nothing to name.
const chartReadFixtureNothingRead = 'none';

/// The text of the page under the chart's page.
const chartReadFixtureFirstPage = 'First page';

/// The name of the line, which its legend entry shows too.
const chartReadFixtureLine = 'Revenue';

/// The item that the legend entry of a day stands for, and the entry's label.
const chartReadFixtureEntryDay = 1;
const chartReadFixtureDayEntry = 'Mar 2';

/// The values of Mar 1 to Mar 10, 2026.
const chartReadFixtureValues = [4, 6, 5, 8, 7, 9, 12, 10, 11, 15];

/// The words of the item at [index], which open what a screen reader hears.
String chartReadFixtureWords(int index) =>
    'Mar ${index + 1}, 2026, ${chartReadFixtureValues[index]}';

/// Fixture for reading a chart: a line chart of ten dated points inside a card
/// with its own tap, in a swipe page, in a vertical list, on a page pushed over
/// the text `First page`.
///
/// The chart runs from edge to edge, so the system's back swipe starts over
/// it. A click on it picks a day. Two legend entries under it are tied to it:
/// `Mar 2` to that day, and `Revenue` to the whole line. The lines
/// `Read: <words or none>`, `Picked: <words or none>`, `Page: <n>`,
/// `Card taps: <n>`, and `Scrolled: yes|no` stay above the list; each is its own
/// semantics node.
class ChartReadFixture extends StatefulWidget {
  const ChartReadFixture({super.key});

  @override
  State<ChartReadFixture> createState() => _ChartReadFixtureState();
}

class _ChartReadFixtureState extends State<ChartReadFixture> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) =>
              const Scaffold(body: SafeArea(child: _ChartPage())),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Center(
    child: _line('display.chart_read.first_page', chartReadFixtureFirstPage),
  );
}

class _ChartPage extends StatefulWidget {
  const _ChartPage();

  @override
  State<_ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<_ChartPage> {
  static const double _chartHeight = 240;
  static const double _rowHeight = 64;
  static const _rowCount = 20;

  final StratumChartController _controller = StratumChartController();
  String _read = chartReadFixtureNothingRead;
  String _picked = chartReadFixtureNothingRead;
  int _page = 1;
  int _cardTaps = 0;
  bool _isScrolled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColumnLayout(
    gap: 4,
    children: [
      _line('display.chart_read.read', '$chartReadFixtureReadPrefix $_read'),
      _line(
        'display.chart_read.picked',
        '$chartReadFixturePickedPrefix $_picked',
      ),
      _line('display.chart_read.page', '$chartReadFixturePagePrefix $_page'),
      _line(
        'display.chart_read.card_taps',
        '$chartReadFixtureCardTapsPrefix $_cardTaps',
      ),
      _line(
        'display.chart_read.scrolled',
        '$chartReadFixtureScrolledPrefix ${_isScrolled ? 'yes' : 'no'}',
      ),
      Expanded(
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: _handleScroll,
          child: ListView(
            children: [
              SizedBox(
                height: _chartHeight,
                child: PageView(
                  onPageChanged: (index) => setState(() => _page = index + 1),
                  children: [
                    _card(),
                    const Center(child: Text('Other page')),
                  ],
                ),
              ),
              RowLayout(
                gap: 8,
                children: [
                  StratumChartLegend(
                    label: chartReadFixtureDayEntry,
                    controller: _controller,
                    place: StratumChartPlace.date(
                      _dayAt(chartReadFixtureEntryDay),
                    ),
                  ),
                  StratumChartLegend(
                    label: chartReadFixtureLine,
                    controller: _controller,
                    place: const StratumChartPlace.series(0),
                  ),
                ],
              ),
              for (var i = 1; i <= _rowCount; i++)
                SizedBox(height: _rowHeight, child: Text('Row $i')),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _card() => GestureDetector(
    onTap: () => setState(() => _cardTaps++),
    child: StratumLineChart(
      series: [
        StratumLineSeries(
          points: [
            for (final (index, value) in chartReadFixtureValues.indexed)
              StratumLinePoint(date: _dayAt(index), value: value),
          ],
          color: ColorEnum.brand,
          label: chartReadFixtureLine,
        ),
      ],
      from: _dayAt(0),
      to: _dayAt(chartReadFixtureValues.length - 1),
      showNumbers: false,
      controller: _controller,
      customHeight: _chartHeight,
      onHighlightChanged: (hit) => setState(() => _read = _wordsOf(hit)),
      onSelectionChanged: (hit) => setState(() => _picked = _wordsOf(hit)),
    ),
  );

  /// Takes the list's own scroll, not the swipe page's inside it.
  bool _handleScroll(ScrollUpdateNotification notification) {
    if (notification.metrics.axis == Axis.vertical && !_isScrolled) {
      setState(() => _isScrolled = true);
    }
    return false;
  }

  static DateTime _dayAt(int index) => DateTime(2026, 3, 1 + index);

  static String _wordsOf(StratumChartHit? hit) => switch (hit?.date) {
    final date? => chartReadFixtureWords(date.day - 1),
    null => hit?.label ?? chartReadFixtureNothingRead,
  };
}

Widget _line(String identifier, String text) =>
    Semantics(container: true, identifier: identifier, child: Text(text));
