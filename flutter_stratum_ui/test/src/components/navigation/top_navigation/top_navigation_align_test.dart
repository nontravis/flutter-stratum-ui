import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _width = 380.0;
const _rowInset = 8.0;
const _tolerance = 0.01;

Widget _box(String name, double width) =>
    SizedBox(key: Key(name), width: width, height: 40);

StratumTopNavigation _base({
  StratumTopNavigationAlign align = StratumTopNavigationAlign.center,
  double left = 40,
  double center = 100,
  double right = 120,
  bool fullWidth = true,
}) => StratumTopNavigation(
  windowSize: WindowSize.mobile,
  fullWidth: fullWidth,
  align: align,
  left: _box('left', left),
  center: _box('center', center),
  right: _box('right', right),
);

Future<void> _pump(
  WidgetTester tester,
  Widget bar, {
  double width = _width,
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: themedHost(bar, textDirection: textDirection),
    ),
  );
}

Rect _rect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(Key(key)));

void main() {
  group('StratumTopNavigation align center, base type', () {
    testWidgets('the center sits in the middle of the bar at its own width, '
        'whatever the two sides hold', (tester) async {
      for (final fullWidth in [true, false]) {
        await _pump(tester, _base(fullWidth: fullWidth));

        expect(
          _rect(tester, 'center').center.dx,
          closeTo(_width / 2, _tolerance),
        );
        expect(_rect(tester, 'center').width, 100);
        expect(_rect(tester, 'left').left, _rowInset);
        expect(_rect(tester, 'right').right, _width - _rowInset);
      }
    });

    testWidgets('a center the wider side reaches into moves off just enough '
        'to clear it', (tester) async {
      await _pump(tester, _base(right: 200));

      expect(_rect(tester, 'center').width, 100);
      expect(_rect(tester, 'center').right, _rect(tester, 'right').left);

      await _pump(tester, _base(left: 200, right: 40));

      expect(_rect(tester, 'center').left, _rect(tester, 'left').right);
    });

    testWidgets('with no place left the parts give up room as they do at the '
        'start align', (tester) async {
      for (final (left, center, right) in [
        (100.0, 200.0, 120.0),
        (200.0, 100.0, 220.0),
        (300.0, 100.0, 220.0),
      ]) {
        final widths = <List<double>>[];
        for (final align in StratumTopNavigationAlign.values) {
          await _pump(
            tester,
            _base(align: align, left: left, center: center, right: right),
          );
          widths.add([
            for (final key in ['left', 'right']) _rect(tester, key).width,
          ]);
        }

        expect(widths.last, widths.first, reason: '$left $center $right');
      }
    });
  });
}

class _Counter extends StatefulWidget {
  const new();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 40);
}
