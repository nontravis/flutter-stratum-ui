import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_chart_metrics.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/chart_frame.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _plateKey = Key('plate');
const _plate = SizedBox.expand(key: _plateKey);

Future<void> _pumpIn(
  WidgetTester tester, {
  double? customHeight,
  double parentWidth = 400,
}) => tester.pumpWidget(
  themedHost(
    SizedBox(
      width: parentWidth,
      child: ChartFrame(customHeight: customHeight, plot: _plate),
    ),
  ),
);

void main() {
  group('ChartFrame', () {
    testWidgets('frame fills the width at its default or custom height', (
      tester,
    ) async {
      await _pumpIn(tester);
      expect(tester.getSize(find.byType(ChartFrame)), const Size(400, 268));
      expect(const StratumChartMetrics().defaultHeight, 268);
      expect(tester.getSize(find.byKey(_plateKey)), const Size(400, 268));

      await _pumpIn(tester, customHeight: 320, parentWidth: 250);
      expect(tester.getSize(find.byType(ChartFrame)), const Size(250, 320));
      expect(tester.getSize(find.byKey(_plateKey)), const Size(250, 320));
    });

    testWidgets('a custom height that is not a length asserts and falls back', (
      tester,
    ) async {
      for (final bad in [double.nan, 0.0, -10.0, double.infinity]) {
        await _pumpIn(tester, customHeight: bad);
        expect(tester.takeException(), isA<AssertionError>(), reason: '$bad');
        expect(
          ChartFrame.heightFor(bad),
          const StratumChartMetrics().defaultHeight,
          reason: '$bad',
        );
      }
      expect(ChartFrame.heightFor(null), 268);
      expect(ChartFrame.heightFor(120), 120);
    });

    testWidgets('the frame sizes under an intrinsic parent', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 400,
            child: IntrinsicHeight(child: ChartFrame(plot: _plate)),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(ChartFrame)), const Size(400, 268));
    });

    testWidgets('a parent with no width bound fails a clear assert', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ChartFrame(plot: _plate),
          ),
        ),
      );
      final error = tester.takeException();
      expect(error, isA<AssertionError>());
      expect(error.toString(), contains('bounded width'));
    });
  });
}
