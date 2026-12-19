import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// How many labelled rows the fixture's body holds.
const pageLayoutBottomFixtureRows = 30;

/// How tall each body row is, in logical pixels.
const _rowHeight = 56.0;

/// How tall the `bottom` bar is, in logical pixels.
const _barHeight = 72.0;

/// Fixture for the `bottom` bar a `PageLayout` floats over its body.
///
/// A phone page whose body lists [pageLayoutBottomFixtureRows] rows, text
/// `Row <n>` from 1, each 56 px tall, and whose `bottom` is a 72 px bar with
/// text `Bottom bar`. A screen reader that moves focus down the rows reaches
/// rows the bar covers, so a test reads each row's and the bar's place from
/// the OS tree by its label.
class PageLayoutBottomFixture extends StatelessWidget {
  const PageLayoutBottomFixture({super.key});

  @override
  Widget build(BuildContext context) {
    return PageLayout(
      body: ListViewLayout.builder(
        itemCount: pageLayoutBottomFixtureRows,
        itemExtent: _rowHeight,
        itemBuilder: (context, index) => ContainerLayout(
          style: const WidgetStyle(
            padding: EdgeInsetsDirectional.symmetric(horizontal: 16),
            alignment: AlignmentDirectional.centerStart,
          ),
          child: Text('Row ${index + 1}'),
        ),
      ),
      bottom: const ContainerLayout(
        style: WidgetStyle(height: _barHeight, alignment: Alignment.center),
        child: Text('Bottom bar'),
      ),
    );
  }
}
