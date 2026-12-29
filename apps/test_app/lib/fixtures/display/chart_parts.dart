import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The words before what the bar reads.
const chartPartsFixtureReadPrefix = 'Read:';

/// What the line shows while the bar reads nothing.
const chartPartsFixtureNothingRead = 'none';

/// The first share of the bar, at its start side.
const chartPartsFixtureShare = 'Rent';

/// The first slice of the pie, and the first part of that slice.
const chartPartsFixtureSlice = 'Food';
const chartPartsFixtureSlicePart = 'Groceries';

/// Fixture for the parts of a chart: a pie of two rings, over a share bar 8 px
/// high.
///
/// The line `Read: <label or none>` between them says what the bar reads, and
/// is its own semantics node. The [HitOnlyRegion] hands the bar a touch beside
/// its box, as the app root from Stratum does.
class ChartPartsFixture extends StatefulWidget {
  const ChartPartsFixture({super.key});

  @override
  State<ChartPartsFixture> createState() => _ChartPartsFixtureState();
}

class _ChartPartsFixtureState extends State<ChartPartsFixture> {
  static const double _pieSide = 240;
  static const double _barWidth = 320;

  String _read = chartPartsFixtureNothingRead;

  @override
  Widget build(BuildContext context) => Center(
    child: HitOnlyRegion(
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        gap: 32,
        children: [
          const StratumPieChart(
            slices: [
              StratumPieSlice(
                label: chartPartsFixtureSlice,
                value: 60,
                color: ColorEnum.blue,
                parts: [
                  StratumChartPart(
                    label: chartPartsFixtureSlicePart,
                    value: 35,
                  ),
                  StratumChartPart(label: 'Eating out', value: 25),
                ],
              ),
              StratumPieSlice(
                label: 'Travel',
                value: 40,
                color: ColorEnum.teal,
              ),
            ],
            customSize: _pieSide,
          ),
          Semantics(
            container: true,
            identifier: 'display.chart_parts.read',
            child: Text('$chartPartsFixtureReadPrefix $_read'),
          ),
          StratumShareBar(
            shares: const [
              StratumShare(
                label: chartPartsFixtureShare,
                value: 60,
                color: ColorEnum.violet,
              ),
              StratumShare(label: 'Savings', value: 40, color: ColorEnum.red),
            ],
            size: WidgetSize.small,
            customWidth: _barWidth,
            onHighlightChanged: (hit) => setState(
              () => _read = hit?.label ?? chartPartsFixtureNothingRead,
            ),
          ),
        ],
      ),
    ),
  );
}
