import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/sideways_sample.dart';

import '../support/knob_probe.dart';

const _start = Key('start');

Future<void> _pump(WidgetTester tester) => tester.pumpWidget(
  probeApp(
    child: const Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 200,
        child: SidewaysSample(
          child: SizedBox(key: _start, width: 600, height: 80),
        ),
      ),
    ),
  ),
);

double _left(WidgetTester tester) => tester.getTopLeft(find.byKey(_start)).dx;

void main() {
  testWidgets('a sample wider than the window scrolls sideways under a mouse '
      'drag, a trackpad, and the arrow keys, with no scrollbar', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await _pump(tester);
    await tester.pumpAndSettle();
    final at = tester.getCenter(find.byType(SidewaysSample));

    expect(find.byType(RawScrollbar), findsNothing);
    expect(find.byType(StratumScrollbar), findsNothing);

    await tester.drag(
      find.byType(SidewaysSample),
      const Offset(-100, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final dragged = _left(tester);
    expect(dragged, lessThan(0));

    final trackpad = await tester.createGesture(
      kind: PointerDeviceKind.trackpad,
    );
    await trackpad.panZoomStart(at);
    await trackpad.panZoomUpdate(at, pan: const Offset(-50, 0));
    await trackpad.panZoomUpdate(at, pan: const Offset(-100, 0));
    await trackpad.panZoomEnd();
    await tester.pumpAndSettle();
    final panned = _left(tester);
    expect(panned, lessThan(dragged));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_left(tester), lessThan(panned));
    debugDefaultTargetPlatformOverride = null;
  });
}
