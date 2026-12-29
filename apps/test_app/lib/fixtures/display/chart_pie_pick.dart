import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// Fixture for picking a slice of a pie: one ring of 25 and 75, and two rings,
/// each 240 px wide and each with a line `Picked: <label or none>` above it.
///
/// The labels of the slices are apart on the whole page.
class ChartPiePickFixture extends StatelessWidget {
  const ChartPiePickFixture({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Wrap(
      spacing: 24,
      runSpacing: 24,
      children: [
        _PickedPie(
          name: 'one_ring',
          slices: [
            StratumPieSlice(label: 'Quarter', value: 25, color: ColorEnum.red),
            StratumPieSlice(label: 'Rest', value: 75, color: ColorEnum.blue),
          ],
        ),
        _PickedPie(
          name: 'two_rings',
          slices: [
            StratumPieSlice(
              label: 'Food',
              value: 50,
              color: ColorEnum.blue,
              parts: [
                StratumChartPart(label: 'Groceries', value: 25),
                StratumChartPart(label: 'Eating out', value: 17),
                StratumChartPart(label: 'Coffee', value: 8),
              ],
            ),
            StratumPieSlice(
              label: 'Travel',
              value: 30,
              color: ColorEnum.teal,
              parts: [
                StratumChartPart(label: 'Fuel', value: 18),
                StratumChartPart(label: 'Train', value: 12),
              ],
            ),
            StratumPieSlice(label: 'Bills', value: 20, color: ColorEnum.violet),
          ],
        ),
      ],
    ),
  );
}

class _PickedPie extends StatefulWidget {
  const _PickedPie({required this.name, required this.slices});

  final String name;
  final List<StratumPieSlice> slices;

  @override
  State<_PickedPie> createState() => _PickedPieState();
}

class _PickedPieState extends State<_PickedPie> {
  static const double _side = 240;

  String _picked = 'none';

  @override
  Widget build(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: 8,
    children: [
      Semantics(
        container: true,
        identifier: 'display.chart_pie_pick.${widget.name}.picked',
        child: Text('Picked: $_picked'),
      ),
      Semantics(
        container: true,
        explicitChildNodes: true,
        identifier: 'display.chart_pie_pick.${widget.name}.pie',
        child: StratumPieChart(
          slices: widget.slices,
          customSize: _side,
          onSelectionChanged: (hit) =>
              setState(() => _picked = hit?.label ?? 'none'),
        ),
      ),
    ],
  );
}
